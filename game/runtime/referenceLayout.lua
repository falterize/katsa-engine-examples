-- The example scenes' UI is authored in pixels of a 1280x720 reference canvas. This module lays it
-- out in a fitted frame while the scene builds, then converts it once to viewport fractions after
-- `created` (the last module of the list, so every module's own pixel UI is converted too). New
-- scenes author their UI with fractions and anchors and do not need it: a scene that lists its own
-- `modules` in conf.lua (the menu, the node catalog, the starter scene) leaves it out.
local ReferenceLayout = { name = 'referenceLayout' }
ReferenceLayout.__index = ReferenceLayout

local WIDTH, HEIGHT = 1280, 720

function ReferenceLayout.install(scene)
    scene._ui.layoutMode = 'Fit'
    return setmetatable({ scene = scene }, ReferenceLayout)
end

function ReferenceLayout:created()
    self.scene._ui:adaptReference(WIDTH, HEIGHT)
end

return ReferenceLayout
