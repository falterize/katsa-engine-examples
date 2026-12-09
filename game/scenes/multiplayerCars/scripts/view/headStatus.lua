-- The voice indicator over a player's head: a billboard with a microphone that fills with yellow
-- (bottom up, brighter when louder) while the player speaks, and the player's webcam picture beside
-- it while the camera is on.
--
-- The microphone is white at rest. The yellow fill is a Ramp gradient over a frame whose height
-- follows the loudness; the picture is an ImageRect showing the thumbnail Image of WebcamShare.
local HeadStatus = {}
HeadStatus.__index = HeadStatus

local HEIGHT_ABOVE_HEAD = 2.55
local WHITE = { 1, 1, 1 }
local IDLE_HOLD = 4 -- seconds the white microphone stays after the last sign of life

function HeadStatus.new(world, parent, name)
    local self = setmetatable({ level = 0, shown = 0, idle = IDLE_HOLD }, HeadStatus)
    self.board = world:create('BillboardUI', {
        name = name or 'HeadStatus',
        position = { 0, HEIGHT_ABOVE_HEAD, 0 },
        size = { 0, 1.1, 0, 0.5 },
        sizeMode = 'World3D',
        canvasSize = { 0, 220, 0, 100 },
        onTop = true,
        maxDistance = 40,
        visible = false,
    }, parent)
    local board = self.board
    self.picture = world:create('ImageRect', {
        name = 'Webcam',
        position = { 0, 4, 0, 8 },
        size = { 0, 128, 0, 96 },
        backgroundColor = { 0, 0, 0 },
        visible = false,
    }, board)
    world:create('UICorner', { radius = { 0, 8 } }, self.picture)
    world:create('UIStroke', { thickness = { 0, 3 }, color = WHITE }, self.picture)
    -- The holder keeps the microphone on the right whether or not the picture is there.
    local mic = world:create('Frame', {
        name = 'Microphone',
        position = { 1, -76, 0, 0 },
        size = { 0, 72, 0, 100 },
        backgroundTransparency = 1,
    }, board)
    local cup = world:create('Frame', {
        name = 'Cup',
        position = { 0, 10, 0, 40 },
        size = { 0, 52, 0, 40 },
        backgroundTransparency = 1,
    }, mic)
    world:create('UICorner', { radius = { 0, 20 } }, cup)
    world:create('UIStroke', { thickness = { 0, 5 }, color = WHITE }, cup)
    world:create('Frame', {
        name = 'Stem',
        position = { 0, 32, 0, 80 },
        size = { 0, 8, 0, 12 },
        backgroundColor = WHITE,
    }, mic)
    world:create('Frame', {
        name = 'Base',
        position = { 0, 18, 0, 92 },
        size = { 0, 36, 0, 8 },
        backgroundColor = WHITE,
    }, mic)
    self.body = world:create('Frame', {
        name = 'Body',
        position = { 0, 22, 0, 2 },
        size = { 0, 28, 0, 66 },
        backgroundColor = WHITE,
    }, mic)
    world:create('UICorner', { radius = { 0, 14 } }, self.body)
    -- The fill sits inside the body and grows from its bottom.
    self.fill = world:create('Frame', {
        name = 'Level',
        position = { 0, 0, 1, 0 },
        size = { 1, 0, 0, 0 },
        backgroundColor = { 1, 0.85, 0.1 },
        visible = false,
    }, self.body)
    world:create('UICorner', { radius = { 0, 14 } }, self.fill)
    self.ramp = world:create('Ramp', {
        rotation = 90,
        points = {
            { time = 0, value = { 1, 0.95, 0.4, 1 } },
            { time = 1, value = { 1, 0.7, 0.0, 1 } },
        },
    }, self.fill)
    return self
end

-- Sets the loudness (0..1), whether the picture is on and whether the player counts as present.
-- `picture` is an Image or nil.
function HeadStatus:update(dt, level, picture, present)
    self.level = level
    if level > 0.02 or picture or present then
        self.idle = 0
    else
        self.idle = self.idle + dt
    end
    -- Quick rise, slower fall: the fill reads like a level meter.
    self.shown = level > self.shown and level or math.max(0, self.shown - dt * 3)
    local visible = self.idle < IDLE_HOLD
    if self.board.visible ~= visible then
        self.board.visible = visible
    end
    local speaking = self.shown > 0.03
    self.fill.visible = speaking
    if speaking then
        local height = math.min(1, 0.12 + self.shown * 0.88)
        self.fill.position = { 0, 0, 1 - height, 0 }
        self.fill.size = { 1, 0, height, 0 }
        local glow = 0.55 + 0.45 * math.min(1, self.shown)
        self.fill.backgroundColor = { glow, glow * 0.85, 0.1 }
    end
    if picture then
        if self.picture.image ~= picture then
            self.picture.image = picture
        end
    end
    local hasPicture = picture ~= nil
    if self.picture.visible ~= hasPicture then
        self.picture.visible = hasPicture
    end
end

function HeadStatus:destroy()
    self.board:destroy()
end

return HeadStatus
