-- The scene's overlay layer: a canvas group above the HUD that the pause menu, the debug menu and
-- the navigation panels draw into. Installed first so the modules after it can use `ui.overlays`.
local Overlays = {}

function Overlays.install(scene)
    local ui = scene._ui
    ui.overlays = ui:canvasGroup({
        position = { 0, 0, 0, 0 },
        size = { 0, 1280, 0, 720 },
        name = 'Overlays',
        zIndex = 50,
    })
end

return Overlays
