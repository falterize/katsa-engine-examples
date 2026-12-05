-- The choreography of the showcase, as timeline steps over the main window: it shrinks from
-- fullscreen to a small borderless window, its title, icon and data flicker, it jumps and
-- stretches, fades in and out, and finally the pointer is led onto the close button, which closes
-- the application. Only public katsa.window / katsa.app / katsa.mouse calls are used.
local Timeline = require('scene.scripts.animation.timeline')

local WindowShow = {}

local SMALL = { 520, 320 } -- raw pixels
local TICK = 0.12 -- seconds between two identity changes

local function centerOf(x, y, width, height)
    return x + width / 2, y + height / 2
end

local function icon(color)
    local data = katsa.image.newImageData(32, 32)
    data:mapPixel(function(x, y)
        local inner = x >= 8 and x < 24 and y >= 8 and y < 24
        local shade = inner and 0.35 or 1
        return color[1] * shade, color[2] * shade, color[3] * shade, 1
    end)
    return data
end

-- `show` provides: identities (list), desktop and cover rectangles (the display and the window
-- that covers it), readout(identity), closeRect() -> x, y,
-- width, height of the close button in window units, press() (highlight), closed() and quit(). The pointer is moved and clicked
-- with katsa.mouse, so the close button gets a real press at its own position. The returned steps
-- restore nothing; WindowShow.save/restore do.
function WindowShow.steps(show)
    local window, mouse = katsa.window, katsa.mouse
    local identities = show.identities
    local icons = {}
    for index, identity in ipairs(identities) do
        icons[index] = icon(identity.color)
    end
    local rect = show.cover -- { x, y, width, height } of the borderless starting window
    local display = show.desktop -- the display itself: the small window is centred on it
    local small = {
        math.floor(display[1] + (display[3] - SMALL[1]) / 2),
        math.floor(display[2] + (display[4] - SMALL[2]) / 2),
        SMALL[1],
        SMALL[2],
    }
    local ticker, which = 0, 0

    -- Only what changed goes to the OS: a size or position call with the current value still
    -- makes the system resize or move the window, and a frame can be lost to that. Size and
    -- position are two calls, so the window is briefly half-changed in between. While it shrinks
    -- the position goes first, which keeps the window over the whole display for as long as the
    -- final rectangle does (growing does the opposite); the other order made it stop covering the
    -- display for an instant on every frame, and Windows showed the taskbar each time.
    local placed = {}
    local function place(x, y, width, height, monotone)
        width, height = math.max(math.floor(width), 160), math.max(math.floor(height), 120)
        x, y = math.floor(x), math.floor(y)
        if monotone and placed.x then
            -- Rounding makes an edge wobble by a pixel while it moves slowly; each wobble across
            -- the display's edge would show and hide the taskbar. Edges only ever move inwards.
            local right = math.min(x + width, placed.x + placed.width)
            local bottom = math.min(y + height, placed.y + placed.height)
            x, y = math.max(x, placed.x), math.max(y, placed.y)
            width, height = right - x, bottom - y
        end
        local moves = x ~= placed.x or y ~= placed.y
        local resizes = width ~= placed.width or height ~= placed.height
        local shrinking = width + height < (placed.width or math.huge) + (placed.height or math.huge)
        if moves and shrinking then
            window.setPosition(x, y)
        end
        if resizes then
            window.setSize(width, height)
        end
        if moves and not shrinking then
            window.setPosition(x, y)
        end
        placed.x, placed.y, placed.width, placed.height = x, y, width, height
    end

    -- Changes title, icon, process name and the readout to the next identity every TICK seconds.
    local function flicker(dt)
        ticker = ticker + dt
        if ticker < TICK then
            return
        end
        ticker = ticker - TICK
        which = which % #identities + 1
        local identity = identities[which]
        katsa.app.setTitle(identity.product .. ' ' .. identity.version)
        katsa.app.setIcon(icons[which])
        katsa.app.setProcessName(identity.process)
        show.readout(identity)
    end

    local mouseFrom
    return {
        {
            name = 'shrink',
            duration = 4,
            update = function(progress)
                local t = Timeline.smooth(progress)
                place(
                    Timeline.lerp(rect[1], small[1], t),
                    Timeline.lerp(rect[2], small[2], t),
                    Timeline.lerp(rect[3], small[3], t),
                    Timeline.lerp(rect[4], small[4], t),
                    true
                )
            end,
        },
        { name = 'data', duration = 3, update = function(_, _, dt) flicker(dt) end },
        {
            name = 'jump',
            duration = 3,
            update = function(progress, time, dt)
                flicker(dt)
                -- Fast, unrelated sines: the window hops about its place and its proportions
                -- stretch and squash; the amplitude dies away at the end of the step.
                local fade = 1 - Timeline.smooth(math.max(progress - 0.8, 0) / 0.2)
                local dx = math.sin(time * 23) * 70 + math.sin(time * 41) * 30
                local dy = math.cos(time * 19) * 50 + math.sin(time * 37) * 25
                local sx = 1 + math.sin(time * 11) * 0.35
                local sy = 1 + math.cos(time * 13) * 0.35
                place(
                    small[1] + (small[3] - small[3] * sx) / 2 + dx * fade,
                    small[2] + (small[4] - small[4] * sy) / 2 + dy * fade,
                    small[3] * (1 + (sx - 1) * fade),
                    small[4] * (1 + (sy - 1) * fade)
                )
            end,
            leave = function()
                place(small[1], small[2], small[3], small[4])
            end,
        },
        {
            name = 'fade',
            duration = 3,
            update = function(progress)
                -- Three slow pulses between solid and nearly see-through; ends solid.
                window.setOpacity(0.6 + 0.4 * math.cos(progress * 3 * 2 * math.pi))
            end,
            leave = function()
                window.setOpacity(1)
            end,
        },
        {
            name = 'pointer',
            duration = 2.5,
            enter = function()
                -- Where the pointer really is: getPosition is only what the window last saw,
                -- which is out of date once the pointer has been outside the window.
                mouseFrom = { mouse.getRealPosition() }
            end,
            update = function(progress)
                local t = Timeline.smooth(progress)
                local targetX, targetY = centerOf(show.closeRect())
                mouse.move(
                    Timeline.lerp(mouseFrom[1], targetX, t),
                    Timeline.lerp(mouseFrom[2], targetY, t)
                )
            end,
        },
        {
            name = 'press',
            duration = 0.6,
            enter = function()
                show.press()
                local x, y, width, height = show.closeRect()
                local px, py = mouse.getRealPosition()
                if px < x or px > x + width or py < y or py > y + height then
                    katsa.log.warn(
                        ('appShowcase: the pointer is at %.0f, %.0f, the close button spans '
                            .. '%.0f..%.0f, %.0f..%.0f (window %dx%d)'):format(
                            px, py, x, x + width, y, y + height, katsa.window.getSize()
                        )
                    )
                end
                mouse.click(centerOf(x, y, width, height))
            end,
            leave = function()
                -- The click above closes the application through the button. If it ever missed,
                -- say so instead of hiding it, and still end the show.
                if not show.closed() then
                    katsa.log.warn('appShowcase: the click did not reach the close button')
                    show.quit()
                end
            end,
        },
    }
end

-- The state the showcase changes, taken before it starts and put back when the scene ends.
function WindowShow.save()
    local x, y = katsa.window.getPosition()
    local width, height = katsa.window.getSize()
    return {
        x = x,
        y = y,
        width = width,
        height = height,
        borderless = katsa.window.isBorderless(),
        fullscreen = katsa.window.getFullscreen(),
        title = katsa.window.getTitle(),
    }
end

-- `closing` is true when the application is quitting: the window is about to vanish, so its size
-- and mode stay as they are (putting the old rectangle back showed as a flash of a bigger window
-- in the last moment before the close).
function WindowShow.restore(saved, closing)
    katsa.window.setOpacity(1)
    katsa.window.setCoversTaskbar(true)
    katsa.app.setIcon()
    katsa.app.setTitle(saved.title)
    if closing then
        return
    end
    katsa.window.setBorderless(saved.borderless)
    katsa.window.setSize(saved.width, saved.height)
    katsa.window.setPosition(saved.x, saved.y)
    if saved.fullscreen then
        katsa.window.setFullscreen(saved.fullscreen)
    end
end

-- Makes the window a borderless one that covers the whole display, which is what a fullscreen
-- picture is. The show then only resizes and moves it, so it never goes through the system's
-- fullscreen switch (a black frame showed there). The window overhangs the display by COVER
-- pixels on every side: it still hides the taskbar, but is not exactly screen sized, which is what
-- lets the system treat a window as a direct-to-screen "fullscreen" one and switch paths on its
-- first resize. If the application began in fullscreen, the one switch happens here, when the
-- scene opens. Returns the display rectangle and the window rectangle { x, y, width, height }.
local COVER = 2

function WindowShow.fillDisplay()
    local window = katsa.window
    local display = { window.getDisplayBounds(0) }
    local cover = {
        display[1] - COVER,
        display[2] - COVER,
        display[3] + COVER * 2,
        display[4] + COVER * 2,
    }
    if window.getFullscreen() then
        -- SDL keeps the windowed rectangle set during fullscreen for the way out, but ignores the
        -- frame flag until fullscreen is over: rectangle, leave, drop the frame.
        window.setPosition(cover[1], cover[2])
        window.setSize(cover[3], cover[4])
        window.setFullscreen(false)
        window.setBorderless(true)
    else
        window.setBorderless(true)
        window.setPosition(cover[1], cover[2])
        window.setSize(cover[3], cover[4])
    end
    return display, cover
end

return WindowShow
