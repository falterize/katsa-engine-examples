local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state, ui = self.state, self.state.scene.root:find('World3D/World2D')
    state.controller:update(dt)
    ui.physics:update(dt)
    ui:updateNodes(dt)
end

function Simulation:update3D(dt)
    local world3D = self.state.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Simulation
