-- The legacy Debug menu (F4) and its "Debug / F4" button. A project module: the engine ships the
-- Stats and Console overlays (`source/engine/debug/console/overlay.lua`) and the ImGui tools; this is the
-- in-scene UI version of the same switches, installed by the project's module list.
local DebugMenu = { name = 'debugMenu' }
DebugMenu.__index = DebugMenu

function DebugMenu.install(scene)
    return setmetatable({ scene = scene }, DebugMenu)
end

-- Hooks ---------------------------------------------------------------------------------------

function DebugMenu:created()
    local scene = self.scene
    local ui = scene._ui
    local presentation = scene.settings.presentation
    self.hidden = presentation and presentation.navigation == false
    scene.debugOverlay = require('game.runtime.debugPanel').new(scene)
    local controls = ui:canvasGroup({
        position = { 0, 0, 0, 0 },
        size = { 0, 1280, 0, 720 },
        name = 'DebugControls',
        zIndex = 200,
    })
    scene.debugButton = ui:labelButton({
        position = { 1, -12, 0, 64 },
        size = { 0, 110, 0, 34 },
        anchorPoint = { 1, 0 },
        textScaled = true,
        maxTextSize = 16,
        name = 'DebugToggle',
        visible = not self.hidden,
        _viewportAuthored = true,
        text = 'Debug / F4',
        fontSize = 22,
        backgroundColor = { 0.08, 0.16, 0.25 },
        backgroundTransparency = 0.05,
    }, controls)
    scene.debugButton:connect('press', function()
        self:toggle()
    end)
end

-- Same path for the button and F4: the ImGui Debug window when it is attached.
function DebugMenu:toggle()
    local scene = self.scene
    if not scene:consume('toggleDebug') then
        scene.debugOverlay.visible = not scene.debugOverlay.visible
    end
end

function DebugMenu:update()
    local debugOverlay = self.scene.debugOverlay
    if debugOverlay and debugOverlay.visible and debugOverlay._syncDebug then
        debugOverlay._syncDebug()
    end
end

function DebugMenu:keyUnhandled(key)
    if key == 'f4' then
        self:toggle()
        return true
    end
    return false
end

-- The Debug button hides while the editor panel is open.
function DebugMenu:editorToggled(opened)
    local button = self.scene.debugButton
    if button then
        button.visible = not opened and not self.hidden and not self.replaced
    end
end

function DebugMenu:imguiAttached()
    self.replaced = true
    if self.scene.debugButton then
        self.scene.debugButton.visible = false
    end
end

function DebugMenu:immersion(captured)
    local scene = self.scene
    self.hidden = captured
    if scene.debugButton then
        scene.debugButton.visible = not captured and not self.replaced
    end
    if captured and scene.debugOverlay then
        scene.debugOverlay.visible = false
    end
end

-- The Debug menu counts as open UI: gameplay input pauses while it is visible.
function DebugMenu:capturesInput()
    local debugOverlay = self.scene.debugOverlay
    return debugOverlay ~= nil and debugOverlay.visible == true
end

return DebugMenu
