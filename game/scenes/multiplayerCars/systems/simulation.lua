local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Runs without the window focus too: a hosted game must keep answering players, so the session's
-- update decides what to skip while unfocused (it keeps only the network side).
Simulation.unfocused = true

function Simulation:update(dt)
    self.state:update(dt)
end

-- Advances the world's nodes: the character animators and everything else that animates.
function Simulation:update3D(dt)
    local state = self.state
    if state.scene.focused then
        state.scene.world:updateNodes(dt)
    end
end

return Simulation
