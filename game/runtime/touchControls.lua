local ipairs = require('source.engine.math.array').ipairs
local Controller = require('./input.controller')

-- The on-screen joystick and the look region for touch, with the scene's walking speeds. Installs
-- the example runtime's input scheme on the scene's Input (see input/controller.lua); a scene that
-- does not list this module has pointers, hover and the InputMap only.
local TouchControls = { name = 'touchControls' }
TouchControls.__index = TouchControls

function TouchControls.install(scene)
    -- One pointer stays assigned to the joystick or the look region until release.
    scene.controls = {
        joystick = { x = 125, y = 570, radius = 88 },
        camera = { x = 0, y = 138, width = 1280, height = 582 },
        speed = 75,
        verticalSpeed = 50,
        sensitivity = 0.1,
    }
    Controller.install(scene.input, scene.controls)
    return setmetatable({ scene = scene, frames = 0 }, TouchControls)
end

-- Moves the joystick to the nearest spot no scene UI covers (a scene's own panels may sit over the
-- default corner). Runs once, on the second frame, when the scene UI exists.
function TouchControls:clearJoystickSpot()
    local joystick = self.scene.controls.joystick
    local ui = self.scene._ui
    if joystick.custom then
        return
    end
    local function free(cx, cy)
        for step = 0, 8 do
            local angle, reach = step * math.pi / 4, step == 0 and 0 or joystick.radius
            local x = (cx + math.cos(angle) * reach) * ui.scale + ui.offsetX
            local y = (cy + math.sin(angle) * reach) * ui.scale + ui.offsetY
            if ui:hit(x, y) then
                return false
            end
        end
        return true
    end
    if free(joystick.x, joystick.y) then
        return
    end
    local best, bestDistance
    local width, height = ui.width, ui.height
    for _, row in ipairs({ 570 / 720, 630 / 720, 450 / 720, 330 / 720 }) do
        for column = 1, 11 do
            local x, y = width * column / 12, height * row
            local distance = (x - joystick.x) ^ 2 + (y - joystick.y) ^ 2
            if (not best or distance < bestDistance) and free(x, y) then
                best, bestDistance = { x, y }, distance
            end
        end
    end
    if best then
        joystick.x, joystick.y = best[1], best[2]
        joystick.relocated = true
    else
        -- Full-screen tool UI (galleries, viewports): the scene's own widgets take every touch.
        joystick.blocked = true
    end
end

-- Hooks ---------------------------------------------------------------------------------------

function TouchControls:update()
    self.frames = self.frames + 1
    if self.frames == 2 then
        self:clearJoystickSpot()
    end
end

function TouchControls:resize()
    local controls = self.scene.controls
    local vw, vh = self.scene._ui.width, self.scene._ui.height
    local joystick = controls.joystick
    if not joystick.custom and not joystick.relocated then
        joystick.x = vw * 125 / 1280
        joystick.y = vh * 570 / 720
        joystick.radius = math.min(vw / 1280, vh / 720) * 88
    else
        joystick.radius = math.min(joystick.radius, math.min(vw, vh) / 2)
        joystick.x = math.max(joystick.radius, math.min(vw - joystick.radius, joystick.x))
        joystick.y = math.max(joystick.radius, math.min(vh - joystick.radius, joystick.y))
    end
    controls.camera = { x = 0, y = vh * 138 / 720, width = vw, height = vh * 582 / 720 }
end

return TouchControls
