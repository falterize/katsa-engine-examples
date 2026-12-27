local ipairs = require('source.engine.math.array').ipairs
local Samples = require('scene.scripts.catalog.samples')

local Scene = {}
Scene.__index = Scene

function Scene.new(manager)
    return setmetatable({ manager = manager }, Scene)
end

function Scene:load()
    -- The host made the world, UI and input; the catalog fills the UI.
    local scene = self.scene
    self.settings = self.package.settings
    self.resources = scene.resources
    self.root, self.world, self._ui, self.input =
        scene.root, scene.root:find({ className = 'World3D' }), scene._ui, scene.input
    scene:onResize(function(width, height)
        self:resize(width, height)
    end)
    self.panel = self._ui:create('Frame', {
        position = { 0.5, 0, 0.5, 0 },
        size = { 1, -24, 1, -24 },
        anchorPoint = { 0.5, 0.5 },
        backgroundColor = { 0.035, 0.065, 0.105 },
    }, self._ui.content)
    self._ui:create('Label', {
        position = { 0, 16, 0, 12 },
        size = { 1, -32, 0, 44 },
        text = 'Node catalog / runnable samples',
        textScaled = true,
        maxTextSize = 26,
    }, self.panel)
    do
        local node = self._ui:labelButton({
            position = { 0, 16, 0, 64 },
            size = { 1, -32, 0, 38 },
            text = 'Back to scenes',
        }, self.panel)
        node.press:connect(function()
            self.manager:switch(require('game.runtime.menu').new)
        end)
    end
    self.entries = Samples.entries()
    self.tab, self.query = 'All', ''
    self.search = self._ui:create('TextBox', {
        name = 'CatalogSearch',
        position = { 0, 16, 0, 110 },
        size = { 1, -32, 0, 34 },
        text = '',
        placeholderText = 'Search nodes or plugins',
        fontSize = 16,
        backgroundColor = { 0.08, 0.16, 0.24 },
        backgroundTransparency = 0,
    }, self.panel)
    self.search.textChanged:connect(function(_, text)
        self.query = text:lower()
        self:refill()
    end)
    self.tabButtons = {}
    local tabs = Samples.TABS
    for i, name in ipairs(tabs) do
        self.tabButtons[name] = self._ui:labelButton({
            position = { (i - 1) / #tabs, (i == 1) and 16 or 2, 0, 152 },
            size = { 1 / #tabs, (i == 1 or i == #tabs) and -18 or -4, 0, 32 },
            text = name,
            fontSize = 13,
        }, self.panel)
        self.tabButtons[name].press:connect(function()
            self.tab = name
            self:refill()
        end)
    end
    self.count = self._ui:create('Label', {
        position = { 0, 16, 0, 190 },
        size = { 1, -32, 0, 22 },
        text = '',
        textScaled = true,
        maxTextSize = 14,
    }, self.panel)
    self.list = self._ui:create(
        'ScrollFrame',
        { position = { 0, 16, 0, 216 }, size = { 1, -32, 1, -232 }, canvasSize = { 0, 0, 0, 0 } },
        self.panel
    )
    self:refill()
    self:resize(katsa.graphics.getDimensions())
end

-- Rebuilds the list for the current tab and search text.
function Scene:refill()
    for _, child in ipairs(self.list:getChildren()) do
        child:destroy()
    end
    local shown = 0
    for _, entry in ipairs(self.entries) do
        local plugin = entry.plugin or ''
        local haystack = (entry.name .. ' ' .. plugin .. ' ' .. entry.tab):lower()
        if (self.tab == 'All' or entry.tab == self.tab) and haystack:find(self.query, 1, true) then
            shown = shown + 1
            local label = entry.name
                .. ' / '
                .. (entry.plugin and ('plugin ' .. entry.plugin .. ' / ') or '')
                .. entry.zone
            do
                local node = self._ui:labelButton({
                    position = { 0, 0, 0, (shown - 1) * 46 },
                    size = { 1, 0, 0, 42 },
                    text = label,
                    fontSize = 16,
                    align = 'Left',
                }, self.list)
                node.press:connect(function()
                    self.manager:switch(
                        require('game.runtime.application').new,
                        entry.zone,
                        entry.name
                    )
                end)
            end
        end
    end
    self.list.canvasSize[4] = shown * 46
    self.count.text = shown .. ' nodes'
    for name, button in pairs(self.tabButtons) do
        button.backgroundColor = name == self.tab and { 0.12, 0.32, 0.5 } or { 0.08, 0.16, 0.25 }
    end
end

function Scene:resize(w, h)
    self.panel.size = { 0, math.min(760, self._ui.width - 24), 1, -24 }
end

return Scene
