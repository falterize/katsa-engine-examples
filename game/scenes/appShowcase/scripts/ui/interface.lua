-- The showcase's screen: an explanation, the Start button, a readout of the identity the window
-- currently shows, and a red close button in the top right corner (always there, also the forced
-- exit; Escape does the same).
local Interface = {}

-- `top` clears the runtime's own menu bar and its Debug button.
local CLOSE = { size = 36, margin = 8, top = 108 }

local TEXT = 'Application info showcase\n\n'
    .. 'Start shrinks this fullscreen window into a small one.\n'
    .. 'Then its title, icon and data change quickly, it jumps and stretches,\n'
    .. 'fades in and out, and the pointer is taken to the close button.\n\n'
    .. 'Escape or the red button quits at any moment.'

-- Returns { readout = node, start = node, close = node }. `callbacks.start` and `callbacks.quit`
-- run on press.
function Interface.create(scene, callbacks)
    local ui = scene.root:find('World3D/World2D')
    local card = ui:container({
        position = { 0.5, -260, 0.5, -150 },
        size = { 0, 520, 0, 300 },
        backgroundColor = { 0.08, 0.1, 0.16 },
        backgroundTransparency = 0.1,
    }, ui.content)
    ui:text({
        position = { 0, 16, 0, 12 },
        size = { 1, -32, 0, 150 },
        text = TEXT,
        fontSize = 16,
    }, card)
    local widgets = {}
    widgets.readout = ui:text({
        position = { 0, 16, 0, 170 },
        size = { 1, -32, 0, 54 },
        text = '',
        fontSize = 15,
        textColor = { 0.6, 0.9, 0.7 },
    }, card)
    widgets.start = ui:labelButton({
        position = { 0.5, -90, 1, -62 },
        size = { 0, 180, 0, 44 },
        text = 'Start',
        backgroundColor = { 0.1, 0.32, 0.45 },
    }, card)
    widgets.start:connect('press', callbacks.start)
    widgets.close = ui:labelButton({
        position = { 1, -(CLOSE.size + CLOSE.margin), 0, CLOSE.top },
        size = { 0, CLOSE.size, 0, CLOSE.size },
        text = 'X',
        backgroundColor = { 0.55, 0.12, 0.12 },
    }, ui.content)
    widgets.close:connect('press', callbacks.quit)
    return widgets
end

-- Centre of a node in window units (where a click on it must land), whatever the window size.
function Interface.centerOf(node)
    local x, y = node:getPixelPosition()
    local width, height = node:getPixelSize()
    return x + width / 2, y + height / 2
end

return Interface
