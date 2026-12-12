local ipairs = require('source.engine.math.array').ipairs

-- The free camera's touch buttons (UP / DOWN). A scene hides them with `cameraButtons = false` in
-- its conf.lua; they show only while a 3D camera is active and no character is driven.
local FreeCamera = { name = 'freeCamera' }
FreeCamera.__index = FreeCamera

-- Scenes whose own tool UI covers the screen.
local HIDDEN_IN = { uiGallery = true, audioNodes = true, surfaceGallery = true }

function FreeCamera.install(scene)
    return setmetatable({ scene = scene, buttons = {} }, FreeCamera)
end

function FreeCamera:presentation()
    local scene = self.scene
    for i, label in ipairs({ 'UP', 'DOWN' }) do
        local node = scene._ui:labelButton({
            position = { 1, -30, 1, -230 + (i - 1) * 80 },
            anchorPoint = { 1, 0 },
            size = { 0, 130, 0, 62 },
            backgroundColor = { 0.1, 0.2, 0.3 },
            backgroundTransparency = 0.2,
            text = label,
            visible = not scene.character
                and scene.settings.cameraButtons ~= false
                and not HIDDEN_IN[scene.zone],
            fontSize = 24,
        }, scene._ui.content)
        local field = i == 1 and 'up' or 'down'
        node:connect('press', function()
            scene.input[field] = 1
        end)
        local function releaseButton()
            scene.input[field] = 0
        end
        node:connect('release', releaseButton)
        node:connect('cancel', releaseButton)
        node._cameraControlEligible = node.visible
        node.visible = node.visible and scene.root:find({ className = 'World3D' }).currentCamera ~= nil
        self.buttons[#self.buttons + 1] = node
    end
end

function FreeCamera:beforeUI()
    local world3D = self.scene.root:find({ className = 'World3D' })
    local active = world3D.currentCamera ~= nil
    for _, node in ipairs(self.buttons) do
        node.visible = active and node._cameraControlEligible
    end
end

-- Orthographic free cameras have no dolly zoom (moving does not change scale), so the wheel
-- adjusts magnification instead, when no UI took it.
function FreeCamera:wheelUnhandled(_, y)
    local scene = self.scene
    local camera = scene.camera
    if scene.freeDebugCamera and camera and camera.orthographic and y ~= 0 then
        camera:zoomBy(y)
    end
end

return FreeCamera
