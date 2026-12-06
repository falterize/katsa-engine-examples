-- The 2D physics on the screen: a trampoline floor, walls and a ceiling at the edges of the
-- screen, and coloured boxes and balls that bounce about within it. The world is laid out in the
-- units of the 2D layer (one unit is one UI unit), so `fit` rebuilds the boundary whenever the
-- screen changes size (the show resizes its window) and brings every body back inside.
local Bounce = {}
Bounce.__index = Bounce

local THICKNESS = 40
local FLOOR_HEIGHT = 26
local COUNT = 14
local WATCH = 1.5 -- seconds the bodies are watched after a resize
local GRAVITY = -627.84

local function colorOf(index)
    local hue = (index * 0.17) % 1
    return {
        0.55 + 0.4 * math.sin(hue * 6.28),
        0.55 + 0.4 * math.sin(hue * 6.28 + 2.1),
        0.55 + 0.4 * math.sin(hue * 6.28 + 4.2),
    }
end

-- A body with one collider and a visual frame; positions are in screen units (y down).
local function body(ui, options)
    local item = ui:create('Body2D', {
        name = options.name,
        position = { options.x, -options.y },
        size = { options.width, options.height },
        bodyType = options.type or 'Dynamic',
        restitution = options.restitution,
        friction = options.friction,
        bullet = options.type ~= 'Static',
    })
    local collider = ui:create('Collider2D', {
        name = 'Collider',
        shape = options.shape or 'Box',
        radius = options.shape == 'Circle' and options.width / 2 or nil,
        size = { options.width, options.height },
    }, item)
    local visual = ui:create('Frame', {
        name = 'Visual',
        size = { 1, 0, 1, 0 },
        backgroundColor = options.color,
    }, collider)
    if options.shape == 'Circle' then
        ui:create('UICorner', { radius = { 0.5, 0 } }, visual)
    end
    return item
end

function Bounce.create(scene)
    local ui = scene.root:find('World3D/World2D')
    local self = setmetatable({ scene = scene, ui = ui, bounds = {}, items = {}, watch = 0 }, Bounce)
    self.camera = ui:create('Camera2D', { name = 'BounceCamera', position = { 0, 0 }, zoom = 1 })
    self.physics = scene:createPhysics2D({
        units = 64,
        gravity = { 0, GRAVITY },
        fixedDelta = 1 / 60,
    })
    -- The scene steps the simulation itself (systems/simulation.lua), exactly once per frame.
    ui.autoUpdatePhysics = false
    self.width, self.height = 0, 0
    -- The scene hears of every resize through its module list (after the 2D layer was fitted).
    scene.moduleList = scene.moduleList or {}
    scene.moduleList[#scene.moduleList + 1] = {
        name = 'appShowcaseBounce',
        resize = function()
            self:fit(ui.width, ui.height)
        end,
    }
    return self
end

function Bounce:buildBounds(width, height)
    for _, item in ipairs(self.bounds) do
        item:destroy()
    end
    self.bounds = {}
    local function wall(name, x, y, w, h, restitution, color)
        self.bounds[#self.bounds + 1] = body(self.ui, {
            name = name, x = x, y = y, width = w, height = h, type = 'Static',
            restitution = restitution, friction = 0.1, color = color,
        })
    end
    -- The trampoline is the floor: its top edge is the bottom of the screen, a little lifted.
    wall('Trampoline', width / 2, height - FLOOR_HEIGHT / 2 - 6, width + THICKNESS * 2, FLOOR_HEIGHT, 1, { 0.95, 0.35, 0.55 })
    wall('LeftWall', -THICKNESS / 2, height / 2, THICKNESS, height * 2, 0.9, { 0, 0, 0 })
    wall('RightWall', width + THICKNESS / 2, height / 2, THICKNESS, height * 2, 0.9, { 0, 0, 0 })
    wall('Ceiling', width / 2, -THICKNESS / 2, width + THICKNESS * 2, THICKNESS, 0.9, { 0, 0, 0 })
    for _, item in ipairs(self.bounds) do
        if item.name ~= 'Trampoline' then
            item:findByType('Frame', true).backgroundTransparency = 1
        end
    end
end

function Bounce:spawn(width, height)
    for index = 1, COUNT do
        local size = 24 + (index * 7) % 22
        local circle = index % 2 == 0
        self.items[index] = body(self.ui, {
            name = (circle and 'Ball' or 'Crate') .. index,
            x = width * ((index * 0.137) % 0.8 + 0.1),
            y = height * (0.1 + (index * 0.071) % 0.4),
            width = size,
            height = size,
            shape = circle and 'Circle' or 'Box',
            restitution = 0.97,
            friction = 0.05,
            color = colorOf(index),
        })
    end
end

-- A body that left the screen (the boundary is rebuilt while the window jumps about, and a fast
-- body can pass through a wall that is not there for a step) is dropped back in from the top.
local function rescue(self)
    local width, height = self.width, self.height
    for index, item in ipairs(self.items) do
        local x, y = item.position[1], -item.position[2]
        if x < 0 or x > width or y < 0 or y > height then
            item.position = { width * ((index * 0.137) % 0.8 + 0.1), -height * 0.12 }
            item.velocity = { 0, 0 }
        end
    end
end

-- Lays the world out for a screen of `width` x `height` units (the 2D layer's own size). It runs
-- when the scene hears of a resize, not every frame.
function Bounce:fit(width, height)
    if width == self.width and height == self.height then
        return
    end
    local first = self.width == 0
    self.width, self.height = width, height
    self.camera.referenceHeight = height
    self.camera.position = { width / 2, -height / 2 }
    self:buildBounds(width, height)
    if first then
        self:spawn(width, height)
    end
    self.watch = WATCH
end

-- Only after a resize, for a short time, are the bodies checked against the screen.
function Bounce:update(dt)
    if self.watch > 0 then
        self.watch = self.watch - dt
        rescue(self)
    end
end

function Bounce:release() end

return Bounce
