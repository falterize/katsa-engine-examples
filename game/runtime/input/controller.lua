local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local Actions = require('./actions')
local Picking = require('source.engine.world.simulation.picking')
local Routing = require('source.engine.input.pointers.pointerRouting')

local hasWorldCamera, visualPanelAt = Routing.hasWorldCamera, Routing.visualPanelAt

-- The example runtime's input scheme, installed on a scene's `Input` as its `controller`: an
-- on-screen joystick and a look region for touch, WASD and Space/F keys, the gamepad sticks, and the
-- legacy named actions (`input.actions`: Move, Look, Jump, Interact and the scene's own). The state
-- the scenes read (`input.actions`, `axisX/axisY`, `joystickId`, `cameraId`, `up`, `down`) lives on
-- the input. The engine only calls these hooks (see source/engine/input/input.lua).
local Controller = {}
Controller.__index = Controller

local DEADZONE = 0.2 -- stick travel ignored around the centre (radial, rescaled outside)
local LOOK_SPEED = 600 -- look pixels per second at full right-stick deflection

-- Radial deadzone: the stick vector below the zone reads zero, above it rescales to 0..1.
function Controller.stick(x, y)
    local length = math.sqrt(x * x + y * y)
    if length <= DEADZONE then
        return 0, 0
    end
    local scale = (length - DEADZONE) / (1 - DEADZONE) / length
    return x * scale, y * scale
end

-- `layout` is the scene's `controls` table (joystick circle, look region, speeds).
function Controller.install(input, layout)
    input.layout = layout
    input.actions = Actions.new()
    input.axisX, input.axisY, input.up, input.down = 0, 0, 0, 0
    input.controller = setmetatable({}, Controller)
    return input.controller
end

local function ui(input)
    return input.scene.root:find('World3D/World2D')
end

-- Joystick region in the 2D layer's reference coordinates.
local function inJoystick(input, x, y, ignoreBlocked)
    local layer, j = ui(input), input.layout.joystick
    local lx, ly = (x - layer.offsetX) / layer.scale, (y - layer.offsetY) / layer.scale
    return (ignoreBlocked or not j.blocked) and (lx - j.x) ^ 2 + (ly - j.y) ^ 2 <= j.radius ^ 2,
        lx,
        ly
end

local function takeJoystick(input, id, x, y)
    if not input.joystickId then
        input.joystickId = id
        input.captures[id] = { kind = 'joystick' }
        input:move(id, x, y, 0, 0)
    end
end

-- The joystick owns its region before any world UI panel behind it.
function Controller:claimPress(input, id, x, y)
    if inJoystick(input, x, y) then
        takeJoystick(input, id, x, y)
        return true
    end
    return false
end

-- A press on the bare world: the joystick again (when it was blocked by relocation it still wins
-- here), the look region, or a plain click.
function Controller:pressWorld(input, id, x, y, pending)
    local inside, lx, ly = inJoystick(input, x, y, true)
    if inside then
        takeJoystick(input, id, x, y)
        return
    end
    local c = input.layout.camera
    if
        lx >= c.x
        and ly >= c.y
        and lx < c.x + c.width
        and ly < c.y + c.height
        and not input.cameraId
    then
        input.cameraId = id
        input.captures[id] = { kind = 'camera', pendingClick = pending }
        if pending then
            Picking.each(pending.detectors, 'press', id)
        end
    elseif pending and not input.cameraId then
        input.captures[id] = { kind = 'click', pendingClick = pending }
        Picking.each(pending.detectors, 'press', id)
    end
end

function Controller:move(input, capture, _, x, y, dx, dy)
    if capture.kind == 'joystick' then
        local layer, j = ui(input), input.layout.joystick
        local ax = ((x - layer.offsetX) / layer.scale - j.x) / j.radius
        local ay = (j.y - (y - layer.offsetY) / layer.scale) / j.radius
        local n = math.sqrt(ax * ax + ay * ay)
        input.axisX, input.axisY = ax / math.max(1, n), ay / math.max(1, n)
        if n < 0.08 then
            input.axisX, input.axisY = 0, 0
        end
    elseif capture.kind == 'camera' then
        input.actions:look(dx / ui(input).scale, dy / ui(input).scale)
    end
end

function Controller:release(input, capture)
    if capture.kind == 'joystick' then
        input.axisX, input.axisY = 0, 0
        input.joystickId = nil
    elseif capture.kind == 'camera' then
        input.cameraId = nil
    end
end

function Controller:cancel(input, id)
    if input.joystickId == id then
        input.joystickId = nil
        input.axisX, input.axisY = 0, 0
    end
    if input.cameraId == id then
        input.cameraId = nil
        input.actions.pendingLook[1], input.actions.pendingLook[2] = 0, 0
    end
end

function Controller:reset(input)
    input.actions:reset()
    input.axisX, input.axisY, input.up, input.down = 0, 0, 0, 0
    input.joystickId = nil
    input.cameraId = nil
end

-- Typing starts: held keys must not keep walking.
function Controller:typing(input)
    input.actions:reset()
end

-- Text focus or a blocking panel: the character stands still.
function Controller:blocked(input)
    if input.scene.character then
        input.scene.character:setMove(0, 0)
    end
end

function Controller:keypressed(input, key)
    input.actions:keypressed(key)
end

function Controller:keyreleased(input, key)
    input.actions:keyreleased(key)
end

function Controller:gamepadpressed(input, button)
    input.actions:gamepadpressed(button)
end

function Controller:gamepadreleased(input, button)
    input.actions:gamepadreleased(button)
end

function Controller:trigger(input, action)
    input.actions:trigger(action)
end

-- The on-screen joystick follows the layout and the axes.
function Controller:draw(input)
    if not self.view then
        self.view = require('./joystickView').new(input)
    end
    self.view:update()
end

-- Returns the walk contribution (right, forward) of the left stick and queues right-stick look.
-- Stick up is negative in the pad's axes; forward is positive here.
function Controller:pad(input, dt)
    local pad = katsa.gamepad.first()
    if not pad then
        return 0, 0
    end
    local rx, ry = Controller.stick(pad:getAxis('rightx'), pad:getAxis('righty'))
    if rx ~= 0 or ry ~= 0 then
        input.actions:look(rx * LOOK_SPEED * dt, ry * LOOK_SPEED * dt)
    end
    local lx, ly = Controller.stick(pad:getAxis('leftx'), pad:getAxis('lefty'))
    return lx, -ly
end

function Controller:update(input, dt)
    local scene = input.scene
    if scene.freeDebugCamera and scene.character then
        input.scene.character:setMove(0, 0)
    end
    local padX, padZ = self:pad(input, dt)
    local movement =
        input.actions:updateMove(input.axisX + padX, input.axisY + padZ, input.up, input.down)
    local x, z = movement[1], movement[3]
    local look = input.actions.values.Look
    if hasWorldCamera(input.scene) and (look[1] ~= 0 or look[2] ~= 0) then
        if input.actions.listeners.Look then
            input.actions.listeners.Look(input.scene, look, dt)
        else
            local rig = input.scene.camera._controller
            if rig and input.scene.camera.followMode ~= 'Free' then
                rig:look(look[1], look[2])
            else
                input.scene.camera:look(look[1], look[2], input.layout.sensitivity)
            end
        end
    end
    for name in pairs(input.actions.pressed) do
        if input.actions:consume(name) then
            if input.actions.listeners[name] then
                input.actions.listeners[name](input.scene, name)
            elseif
                name == 'Jump'
                and input.scene.character
                and not input.scene.freeDebugCamera
            then
                input.scene.character:jump()
            elseif
                name == 'Interact'
                and hasWorldCamera(input.scene)
                and not (input.scene.consume and input.scene:consume('capturesInput'))
            then
                local scene = input.scene
                local camera = scene.camera
                local cx, cy = camera.width / 2, camera.height / 2
                local covered = scene.root:find('World3D/World2D')
                    and (
                        scene.root:find('World3D/World2D'):hit(cx, cy)
                        or scene.root:find('World3D/World2D'):blocksWorldClick(cx, cy)
                    )
                for _, list in ipairs({
                    scene.renderer and scene.renderer.top or {},
                    scene.renderer and scene.renderer.transparent or {},
                }) do
                    for _, board in ipairs(list) do
                        if visualPanelAt(scene, board, cx, cy) then
                            covered = true
                        end
                    end
                end
                local detectors = not covered
                        and scene.root:find({ className = 'World3D' })
                        and require('source.engine.world.simulation.picking').detectors(
                            scene.root:find({ className = 'World3D' }),
                            camera,
                            cx,
                            cy
                        )
                    or {}
                for _, detector in ipairs(detectors) do
                    detector:click('action:Interact')
                end
            end
        end
    end
    if input.actions.listeners.Move then
        input.actions.listeners.Move(input.scene, movement, dt)
        return
    end
    if input.scene.character and not input.scene.freeDebugCamera then
        input.scene.character:setMove(x, z)
        return
    end
    if not hasWorldCamera(input.scene) then
        return
    end
    input.scene.camera:move(x, z, movement[2], dt, input.layout.speed, input.layout.verticalSpeed)
end

return Controller
