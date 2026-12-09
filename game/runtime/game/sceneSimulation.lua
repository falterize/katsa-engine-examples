local Game = {}

function Game:update(dt, realDt)
    local profiler = self.manager.profiler
    local updateStamp = profiler:begin() or (self.showStats and katsa.timer.getTime())
    if self.character and not self.freeDebugCamera then
        self.character.camera = self.camera
    end
    local sceneDt = dt
    local uiDt, focused = self:beginFrame(sceneDt, realDt)
    if not focused then
        if self.lifecycle then
            self.lifecycle.update(self.demo, sceneDt)
        end
        return
    end
    -- The 3D world's own clock for the engine's input, camera and audio work.
    dt = self.time:scaled(self.world._node)
    self:updateWallTime(uiDt, sceneDt)
    self:emit('update', realDt or dt)
    local inputStamp = profiler:begin()
    self.input:update(self:consume('blocksInput') and 0 or dt)
    profiler:finish('Input', inputStamp)
    local nodesStamp = profiler:begin()
    if self.lifecycle then
        self.lifecycle.update(self.demo, sceneDt)
    else
        if self.demo and self.demo.update then
            self.demo:update(dt)
        elseif not self.demo then
            self.world:updateNodes(dt)
        end
        self.systems:update(dt)
    end
    profiler:finish('Node/gameplay/physics update', nodesStamp)
    if self.model and not self.model.animator and not self.model.controller then
        local animationStamp = profiler:begin()
        self.model:update(dt)
        profiler:finish('Node animation', animationStamp)
    end
    self._ui:updateCameras()
    self.world:updateCameras(dt)
    if self.character and not self.freeDebugCamera then
        self.character.camera = self.camera
    end
    if self.world.activeCamera then
        self.camera:update(katsa.graphics.getDimensions())
    end
    local audioStamp = profiler:begin()
    self.audio:update(self.camera)
    profiler:finish('Audio', audioStamp)
    if updateStamp then
        self.updateMilliseconds = (katsa.timer.getTime() - updateStamp) * 1000
    end
    profiler:finish('Scene update', updateStamp)
end

return Game
