local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Every frame, focused or not: the panel windows keep orbiting while another application has the
-- focus, but nothing else moves.
function Simulation:update(dt)
    self.state:serveWindows(dt)
end

-- Called by main.lua only while the window is focused.
function Simulation:update3D(dt)
    local state = self.state
    if state.update then
        state:update(dt)
    else
        state.scene.root:find({ className = 'World3D' }):updateNodes(dt)
    end
end

return Simulation
