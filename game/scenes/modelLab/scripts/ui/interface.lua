local ipairs = require('source.engine.math.array').ipairs
local Models = require('source.engine.import.models')
local Theme = require('source.engine.ui.style.theme')

local Interface = {}

function Interface.create(self)
    local scene, ui = self.scene, self.scene.root:find('World3D/World2D')
    local panel = ui:create('Frame', {
        name = 'ModelControls',
        position = { 0, 12, 0, 112 },
        size = { 0, 265, 0.66, -124 },
        backgroundColor = Theme.panel,
    }, ui.content)
    ui:create('UICorner', { radius = { 0, Theme.corner } }, panel)
    require('source.engine.ui.widgets.collapsible').create(
        scene,
        panel,
        'Models / bones / playback'
    )
    local body =
        ui:create('ScrollFrame', {
            size = { 1, 0, 1, 0 },
            automaticCanvasSize = 'Y',
            contentPadding = 8,
        }, panel)
    local y = 0

    local function button(text, callback)
        do
            local node = ui:labelButton({
                position = { 0, 6, 0, y },
                size = { 1, -12, 0, 32 },
                fontSize = 12,
                text = text,
                backgroundColor = Theme.button,
                radius = Theme.corner,
            }, body)
            if callback then
                node:connect('press', callback)
            end
        end
        y = y + 38
    end
    for _, name in ipairs({ 'Idle', 'Walk', 'Run', 'Jump', 'Fall', 'Wave' }) do
        button('Demo ' .. name, function()
            self.track = self.animator:transition('Demo ' .. name, 0.25)
            if not self._markerTracks[self.track] then
                self._markerTracks[self.track] = true
                self.track:connect('marker', function()
                    self.markerCount = self.markerCount + 1
                end)
            end
        end)
    end
    button('Drop collision test cube', function()
        self.dropCount = (self.dropCount or 0) + 1
        local body = scene.root:find({ className = 'World3D' }):create('Body3D', {
            name = 'TestDrop' .. self.dropCount,
            position = { -65, 110, 55 },
            restitution = 0.6,
        })
        body:addCollider({ name = 'Box', shape = 'Box', size = { 6, 6, 6 } })
        scene.root:find({ className = 'World3D' }):create('Mesh3D', {
            name = 'TestDropVisual' .. self.dropCount,
            size = { 6, 6, 6 },
            color = { 1, 0.15, 0.15 },
        }, body)
    end)
    button('Surface material ON / OFF', function()
        self.appearance.enabled = not self.appearance.enabled
    end)
    button('Normal map ON / OFF', function()
        self.appearance.normalMap = self.appearance.normalMap == ''
                and 'assets/textures/materials/normal.png'
            or ''
    end)
    button('Emission weak / strong', function()
        self.appearance.emissionStrength = self.appearance.emissionStrength < 1 and 1.5 or 0.25
    end)
    button('Metalness .0 / .9', function()
        self.appearance.metalness = self.appearance.metalness > 0 and 0 or 0.9
    end)
    button('Model transparency 0 / .5 / 1', function()
        local root = self.multi.root
        root.transparency = root.transparency == 0 and 0.5 or root.transparency == 0.5 and 1 or 0
    end)
    button('Bone debug ON / OFF', function()
        self.animator.debugEnabled = not self.animator.debugEnabled
    end)
    button('Physics debug ON / OFF', function()
        scene.physics3D.debugEnabled = not scene.physics3D.debugEnabled
    end)
    button('Animation pause / resume', function()
        if self.track.state == 'Paused' then
            self.track:resume()
        else
            self.track:pause()
        end
    end)
    button('Inspect XBot hierarchy', function()
        local editor = scene:module('editor')
        if editor then
            editor:inspect(self.model.root)
        end
    end)
    button('Inspect multi-mesh model', function()
        local editor = scene:module('editor')
        if editor then
            editor:inspect(self.multi.root)
        end
    end)
    self.info = ui:create('Label', {
        position = { 0, 6, 0, y },
        size = { 1, -12, 0, 74 },
        fontSize = 11,
        text = 'Procedural demonstration clips; XBot FBX contains no motion. Green lines: bones. '
            .. 'Purple: attachments.',
    }, body)
end

return Interface
