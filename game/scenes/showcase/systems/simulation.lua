local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Offline capture (KATSA_LOOP_FPS) advances the content by a fixed step per frame instead.
function Simulation:update(dt)
    local state = self.state
    if state.captureStep then
        state:update(state.captureStep)
    end
end

function Simulation:update3D(dt)
    local state = self.state
    if state.captureStep then
        return
    end
    if state.update then
        state:update(dt)
    else
        state.scene.world:updateNodes(dt)
    end
end

return Simulation
