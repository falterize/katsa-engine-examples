local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Every frame, focused or not: a hosted game must keep answering players.
function Simulation:update(dt)
    self.state:updateNetwork(dt)
end

-- Called by main.lua only while the window is focused: the game itself, then the world's nodes
-- (the character animators and everything else that animates).
function Simulation:update3D(dt)
    local state = self.state
    state:updateGameplay(dt)
    local world3D = state.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Simulation
