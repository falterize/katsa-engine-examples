-- Webcam thumbnails over the game's network connection.
--
-- The selected webcam (the mediaDevices plugin) is shrunk to a 24x18 picture of one byte per pixel
-- (RGB332) and sent about five times a second over an unreliable remote; the server relays it to
-- the other players. Every player's latest picture is kept as an Image that a head indicator shows.
-- A picture that stops arriving expires, so turning the camera (or the microphone) off hides it.
local ffi = require('ffi')
local bit = require('bit')
local Plugins = require('source.engine.plugins')

local WebcamShare = {}
WebcamShare.__index = WebcamShare

WebcamShare.WIDTH = 24
WebcamShare.HEIGHT = 18
local SEND_INTERVAL = 0.2
local EXPIRE_AFTER = 1.5

-- Shrinks the camera frame (RGBA ImageData) to RGB332 bytes; the picture is mirrored like a mirror.
function WebcamShare.encode(data)
    local width, height = data:getDimensions()
    local source = ffi.cast('uint8_t*', data:getPointer())
    local out = ffi.new('uint8_t[?]', WebcamShare.WIDTH * WebcamShare.HEIGHT)
    local index = 0
    for y = 0, WebcamShare.HEIGHT - 1 do
        local sy = math.floor((y + 0.5) * height / WebcamShare.HEIGHT)
        for x = 0, WebcamShare.WIDTH - 1 do
            local sx = width - 1 - math.floor((x + 0.5) * width / WebcamShare.WIDTH)
            local base = (sy * width + sx) * 4
            out[index] = bit.bor(
                bit.lshift(bit.rshift(source[base], 5), 5),
                bit.lshift(bit.rshift(source[base + 1], 5), 2),
                bit.rshift(source[base + 2], 6)
            )
            index = index + 1
        end
    end
    return ffi.string(out, WebcamShare.WIDTH * WebcamShare.HEIGHT)
end

-- Channel values of a 3-bit and a 2-bit component, spread over the full 0..255 range.
local LEVEL3, LEVEL2 = {}, {}
for value = 0, 7 do
    LEVEL3[value] = math.floor(value * 255 / 7 + 0.5)
end
for value = 0, 3 do
    LEVEL2[value] = value * 85
end

-- Writes RGB332 `bytes` into `data` (RGBA). Returns false for a packet of the wrong size.
function WebcamShare.decode(bytes, data)
    if type(bytes) ~= 'string' or #bytes ~= WebcamShare.WIDTH * WebcamShare.HEIGHT then
        return false
    end
    local target = ffi.cast('uint8_t*', data:getPointer())
    for index = 0, #bytes - 1 do
        local value = bytes:byte(index + 1)
        target[index * 4] = LEVEL3[bit.rshift(bit.band(value, 0xE0), 5)]
        target[index * 4 + 1] = LEVEL3[bit.rshift(bit.band(value, 0x1C), 2)]
        target[index * 4 + 2] = LEVEL2[bit.band(value, 0x03)]
        target[index * 4 + 3] = 255
    end
    return true
end

function WebcamShare.new(gameClient, options)
    options = options or {}
    local self = setmetatable({
        client = gameClient,
        now = 0,
        sinceSend = 0,
        pictures = {}, -- playerId (0 = you) -> { data, image, time }
        enabled = false,
        isMicOn = options.isMicOn or function()
            return true
        end,
    }, WebcamShare)
    gameClient.client:remote('webcam'):unreliable():onClient(function(id, bytes)
        self:receive(id, bytes)
    end)
    return self
end

function WebcamShare:isEnabled()
    return self.enabled
end

-- Name of the camera in use (or the one that will be), nil for the system default.
function WebcamShare:getCameraName()
    return self.camera and self.camera:getDevice() or self.device
end

function WebcamShare:setEnabled(enabled)
    self.enabled = enabled == true
    if not self.enabled then
        if self.camera then
            self.camera:close()
            self.camera = nil
        end
        self.pictures[0] = nil
        return true
    end
    local Devices = Plugins.require('mediaDevices')
    local camera, reason =
        Devices.openWebcam({ device = self.device, width = 320, height = 240, fps = 15 })
    if not camera then
        self.enabled = false
        return false, reason
    end
    camera:start()
    self.camera = camera
    return true
end

-- Switches to the next camera of the list (wrapping around). Returns the name, or nil and a reason.
function WebcamShare:cycleCamera()
    local list = Plugins.require('mediaDevices').getWebcams()
    if #list == 0 then
        return nil, 'no webcam found'
    end
    local current = self:getCameraName()
    local index = 0
    for position, entry in ipairs(list) do
        if entry.name == current then
            index = position
        end
    end
    self.device = list[index % #list + 1].name
    if self.enabled then
        self:setEnabled(false)
        local ok, reason = self:setEnabled(true)
        if not ok then
            return nil, reason
        end
    end
    return self.device
end

function WebcamShare:store(id, bytes)
    local picture = self.pictures[id]
    if not picture then
        local data = katsa.image.newImageData(WebcamShare.WIDTH, WebcamShare.HEIGHT)
        local image = katsa.graphics.newImage(data)
        image:setFilter('linear', 'linear')
        picture = { data = data, image = image }
        self.pictures[id] = picture
    end
    if WebcamShare.decode(bytes, picture.data) then
        picture.image:replacePixels(picture.data)
        picture.time = self.now
    end
end

function WebcamShare:receive(id, bytes)
    if id ~= 0 then
        self:store(id, bytes)
    end
end

-- The player's picture as an Image while it is fresh, otherwise nil.
function WebcamShare:getPicture(id)
    local picture = self.pictures[id]
    if picture and picture.time and self.now - picture.time < EXPIRE_AFTER then
        return picture.image
    end
    return nil
end

function WebcamShare:update(dt)
    self.now = self.now + dt
    local camera = self.camera
    if not camera then
        return
    end
    camera:update()
    self.sinceSend = self.sinceSend + dt
    if self.sinceSend < SEND_INTERVAL or camera:getFrameCount() == 0 then
        return
    end
    self.sinceSend = 0
    if not self.isMicOn() then
        self.pictures[0] = nil -- no microphone: no picture, for others and for you
        return
    end
    local bytes = WebcamShare.encode(camera:getImageData())
    self:store(0, bytes)
    self.client.client:remote('webcam'):fireServer(bytes)
end

function WebcamShare:destroy()
    self:setEnabled(false)
end

return WebcamShare
