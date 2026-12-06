-- Composition of the appShowcase scene: the interface, the timeline and the window state to put
-- back when the scene ends. The scene opens as a borderless window over the whole display (what
-- the show shrinks from); `Start` begins the choreography without any change of window mode.
local Identities = require('scene.scripts.data.identities')
local Interface = require('scene.scripts.ui.interface')
local Timeline = require('scene.scripts.animation.timeline')
local WindowShow = require('scene.scripts.behaviors.windowShow')
local Backdrop = require('scene.scripts.builders.backdrop3D')
local BounceWorld = require('scene.scripts.builders.bounceWorld')

local Content = {}
Content.__index = Content

function Content.new(scene)
    local self = setmetatable({ scene = scene }, Content)
    self.onQuit = katsa.event.quit -- replaceable, so tests do not end the run
    self.saved = WindowShow.save()
    self.desktop = WindowShow.fillDisplay()
    scene.world.environment.debug.gizmos.enabled = false
    -- The 3D backdrop is not flown about: no touch joystick over the show.
    scene.controls.joystick.blocked = true
    self.backdrop = Backdrop.create(scene)
    self.bounce = BounceWorld.create(scene)
    self.ui = scene.root:find('World3D/World2D')
    self.bounce:fit(self.ui.width, self.ui.height)
    self.widgets = Interface.create(scene, {
        start = function()
            self:start()
        end,
        overscan = function()
            self:setOverscan(not self.overscan)
        end,
        quit = function()
            self:quit()
        end,
    })
    self.escapeWasDown = false
    return self
end

-- Overscan on: the display-sized window is made two pixels wider and clipped back to the display,
-- the way Godot's fullscreen window is, so the system does not treat it as exclusive fullscreen.
function Content:setOverscan(enabled)
    if self.timeline and self.timeline:isRunning() then
        return
    end
    self.overscan = enabled
    self.desktop = WindowShow.fillDisplay(enabled)
    self.widgets.overscan.text = enabled and 'Overscan: on' or 'Overscan: off'
end

function Content:start()
    if self.timeline and self.timeline:isRunning() then
        return
    end
    self.widgets.start.visible = false
    self.timeline = Timeline.new(WindowShow.steps({
        identities = Identities,
        desktop = self.desktop,
        readout = function(identity)
            self.widgets.readout.text = ('%s\n%s   v%s'):format(
                identity.product,
                identity.company,
                identity.version
            )
        end,
        closeRect = function()
            return Interface.rectOf(self.widgets.close)
        end,
        closed = function()
            return self.closed == true
        end,
        press = function()
            self.widgets.close.backgroundColor = { 1, 0.25, 0.25 }
        end,
        quit = function()
            self:quit()
        end,
    }))
    self.timeline:start()
end

-- Every way out (close button, Escape, the show's own fallback) ends here.
function Content:quit()
    self.closed = true
    self.onQuit()
end

function Content:update(dt)
    self.scene.world:updateNodes(dt)
    self.backdrop:update(dt)
    self.bounce:fit(self.ui.width, self.ui.height)
    local escape = katsa.keyboard.isDown('escape')
    if escape and not self.escapeWasDown then
        self:quit()
    end
    self.escapeWasDown = escape
    if self.timeline then
        self.timeline:update(dt)
    end
end

function Content:release()
    self.bounce:release()
    self.backdrop:release()
    WindowShow.restore(self.saved, self.closed)
end

return Content
