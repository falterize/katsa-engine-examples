local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update3D(dt)
    self.state.world:updateNodes(dt)
end

function Simulation:update2D(dt)
    local state = self.state
    if state.update then
        state:update(dt)
    end
end

return Simulation
