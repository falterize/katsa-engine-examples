-- Composition of the appShowcase scene: the interface, the timeline and the window state to put
-- back when the scene ends. The scene opens fullscreen (what the show shrinks from); `Start`
-- leaves fullscreen into an identical borderless window and begins the choreography.
local Identities = require('scene.scripts.data.identities')
local Interface = require('scene.scripts.ui.interface')
local Timeline = require('scene.scripts.animation.timeline')
local WindowShow = require('scene.scripts.behaviors.windowShow')

local Content = {}
Content.__index = Content

function Content.new(scene)
    local self = setmetatable({ scene = scene }, Content)
    self.onQuit = katsa.event.quit -- replaceable, so tests do not end the run
    self.saved = WindowShow.save()
    self.desktop = WindowShow.enterFullscreen()
    scene.world.environment.debug.gizmos.enabled = false
    self.widgets = Interface.create(scene, {
        start = function()
            self:start()
        end,
        quit = function()
            self.closed = true
            self.onQuit()
        end,
    })
    self.escapeWasDown = false
    return self
end

function Content:start()
    if self.timeline and self.timeline:isRunning() then
        return
    end
    self.widgets.start.visible = false
    WindowShow.leaveFullscreen(self.desktop)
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
        closeCenter = function()
            return Interface.centerOf(self.widgets.close)
        end,
        closed = function()
            return self.closed == true
        end,
        press = function()
            self.widgets.close.backgroundColor = { 1, 0.25, 0.25 }
        end,
        quit = function()
            self.closed = true
            self.onQuit()
        end,
    }))
    self.timeline:start()
end

function Content:update(dt)
    self.scene.world:updateNodes(dt)
    local escape = katsa.keyboard.isDown('escape')
    if escape and not self.escapeWasDown then
        self.onQuit()
    end
    self.escapeWasDown = escape
    if self.timeline then
        self.timeline:update(dt)
    end
end

function Content:release()
    WindowShow.restore(self.saved)
end

return Content
