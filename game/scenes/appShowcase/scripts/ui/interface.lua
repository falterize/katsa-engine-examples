-- The showcase's screen: an explanation, the Start button, a readout of the identity the window
-- currently shows, and a red close button in the top right corner (always there, also the forced
-- exit; Escape does the same).
local Interface = {}

-- `top` clears the runtime's own menu bar and its Debug button.
local CLOSE = { size = 36, margin = 8, top = 108 }

local TEXT = 'Application info showcase\n\n'
    .. 'Start shrinks this full-display window into a small one.\n'
    .. 'Then its title, icon and data change quickly, it jumps and stretches,\n'
    .. 'fades in and out, the game turns pixelated and back (it is drawn in a smaller size and\n'
    .. 'scaled up, even as a 256x320 game), and the pointer is taken to the close button.\n\n'
    .. 'Escape or the red button quits at any moment.\n'
    .. 'Overscan (before Start): 2 extra pixels on the full-display window, as in Godot.'

-- Returns { readout, start, overscan, close } (nodes). `callbacks.start`, `callbacks.overscan` and
-- `callbacks.quit` run on press.
function Interface.create(scene, callbacks)
    local ui = scene.root:find('World3D/World2D')
    local card = ui:create('Frame', {
        position = { 0.5, -260, 0.5, -150 },
        size = { 0, 520, 0, 300 },
        backgroundColor = { 0.08, 0.1, 0.16 },
        backgroundTransparency = 0.1,
    }, ui.content)
    ui:create('Label', {
        position = { 0, 16, 0, 12 },
        size = { 1, -32, 0, 150 },
        text = TEXT,
        fontSize = 16,
    }, card)
    local widgets = {}
    widgets.readout = ui:create('Label', {
        position = { 0, 16, 0, 170 },
        size = { 1, -32, 0, 54 },
        text = '',
        fontSize = 15,
        textColor = { 0.6, 0.9, 0.7 },
    }, card)
    widgets.start = ui:labelButton({
        position = { 1, -196, 1, -62 },
        size = { 0, 180, 0, 44 },
        text = 'Start',
        backgroundColor = { 0.1, 0.32, 0.45 },
    }, card)
    widgets.start:connect('press', callbacks.start)
    widgets.overscan = ui:labelButton({
        position = { 0, 16, 1, -62 },
        size = { 0, 210, 0, 44 },
        text = 'Overscan: off',
        backgroundColor = { 0.2, 0.2, 0.28 },
    }, card)
    widgets.overscan:connect('press', callbacks.overscan)
    widgets.close = ui:labelButton({
        position = { 1, -(CLOSE.size + CLOSE.margin), 0, CLOSE.top },
        size = { 0, CLOSE.size, 0, CLOSE.size },
        text = 'X',
        backgroundColor = { 0.55, 0.12, 0.12 },
    }, ui.content)
    widgets.close:connect('press', callbacks.quit)
    return widgets
end

-- Rectangle of a node in window units (x, y, width, height), whatever the window size.
function Interface.rectOf(node)
    local x, y = node:getPixelPosition()
    local width, height = node:getPixelSize()
    return x, y, width, height
end

return Interface
