-- The project's overlay layer, a scene module: a canvas group above the HUD that the pause menu
-- draws into (`ui.overlays`). It is listed first in modules.lua so later modules find it; a module
-- that needs it without being sure it was listed asks `Overlays.layer(scene)`.
local Overlays = {}

-- The layer of the scene's UI, created on first use. It covers the whole screen at any window
-- size.
function Overlays.layer(scene)
    local ui = scene.root:find('World3D/World2D')
    if not ui.overlays then
        ui.overlays = ui:create('CanvasGroup', {
            position = { 0, 0, 0, 0 },
            size = { 1, 0, 1, 0 },
            name = 'Overlays',
            zIndex = 50,
        })
    end
    return ui.overlays
end

function Overlays.install(scene)
    Overlays.layer(scene)
    return { name = 'overlays' }
end

return Overlays
