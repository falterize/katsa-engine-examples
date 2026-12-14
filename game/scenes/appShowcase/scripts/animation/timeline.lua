-- A list of timed steps played one after another. A step is
-- { duration = seconds, enter = fn(), update = fn(progress, time, dt), leave = fn() }; every
-- function is optional. `progress` runs 0..1 and reaches exactly 1 before the step is left.
local Timeline = { className = 'Timeline' }
Timeline.__index = Timeline

-- Eases in and out (zero speed at both ends), so a long change starts and ends unnoticed.
function Timeline.smooth(t)
    return t * t * t * (t * (t * 6 - 15) + 10)
end

function Timeline.lerp(from, to, t)
    return from + (to - from) * t
end

function Timeline.new(steps)
    return setmetatable({ steps = steps, index = 0, time = 0, running = false }, Timeline)
end

function Timeline:start()
    self.index, self.time, self.running = 0, 0, true
    self:advance()
end

function Timeline:isRunning()
    return self.running
end

-- Name of the step being played, or nil when idle.
function Timeline:current()
    local step = self.running and self.steps[self.index]
    return step and step.name
end

function Timeline:advance()
    local previous = self.steps[self.index]
    if previous and previous.leave then
        previous.leave()
    end
    self.index, self.time = self.index + 1, 0
    local step = self.steps[self.index]
    if not step then
        self.running = false
    elseif step.enter then
        step.enter()
    end
end

function Timeline:update(dt)
    if not self.running then
        return
    end
    local step = self.steps[self.index]
    self.time = self.time + dt
    local progress = math.min(self.time / step.duration, 1)
    if step.update then
        step.update(progress, self.time, dt)
    end
    if progress >= 1 then
        self:advance()
    end
end

return Timeline
