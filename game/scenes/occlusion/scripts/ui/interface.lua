local ipairs = require('source.engine.math.array').ipairs

local Interface = {}

function Interface.create(self)
    local scene, ui = self.scene, self.scene.root:find('World3D/World2D')
    local panel = ui:create('ScrollFrame', {
        name = 'OcclusionControls',
        position = { 0, 12, 0, 112 },
        size = { 0, 280, 0.66, -124 },
        canvasSize = { 0, 0, 0, 202 },
        visible = false,
        backgroundColor = Theme.panel,
    }, ui.content)
    ControlPanels.add(scene, panel, 'Occlusion culling')
    ui:create('Label', {
        position = { 0, 8, 0, 8 },
        size = { 1, -16, 0, 54 },
        textScaled = true,
        maxTextSize = 14,
        text = 'Compare whole objects and hidden triangles. Partial mesh mode exposes a single '
            .. 'tiled panel.',
    }, panel)
    self.toggle = ui:labelButton({
        position = { 0, 8, 0, 70 },
        size = { 1, -16, 0, 34 },
        text = 'Occlusion ON',
        textScaled = true,
        maxTextSize = 14,
    }, panel)
    ui:create('UICorner', { radius = { 0, Theme.corner } }, self.toggle)
    self.toggle.press:connect(function()
        local render = scene.root:find({ className = 'World3D' }).environment.render
        render.occlusionCulling = not render.occlusionCulling
        self.toggle.text = render.occlusionCulling and 'Occlusion ON' or 'Occlusion OFF'
    end)
    do
        local node = ui:labelButton({
            position = { 0, 8, 0, 112 },
            size = { 1, -16, 0, 34 },
            text = 'Wall motion ON / OFF',
            textScaled = true,
            maxTextSize = 14,
        }, panel)
        ui:create('UICorner', { radius = { 0, Theme.corner } }, node)
        node.press:connect(function()
            self.moving = not self.moving
        end)
    end
    do
        local node = ui:labelButton({
            position = { 0, 8, 0, 154 },
            size = { 1, -16, 0, 34 },
            text = 'Partial mesh ON / OFF',
            textScaled = true,
            maxTextSize = 14,
        }, panel)
        ui:create('UICorner', { radius = { 0, Theme.corner } }, node)
        node.press:connect(function()
            self.partialPanel.visible = not self.partialPanel.visible
            self.wall.size[1] = self.partialPanel.visible and 80 or 240
        end)
    end
end

return Interface
