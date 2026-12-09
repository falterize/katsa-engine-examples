local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Runs without the window focus too: the panel windows keep orbiting while another application
-- has the focus, but nothing else moves.
Simulation.unfocused = true

function Simulation:update(dt)
    if not self.state.scene.focused then
        self.state:serveWindows(dt)
    end
end

function Simulation:update3D(dt)
    local state = self.state
    if not state.scene.focused then
        return
    end
    if state.update then
        state:update(dt)
    else
        state.scene.world:updateNodes(dt)
    end
end

return Simulation
