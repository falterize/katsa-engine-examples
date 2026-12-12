local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update3D(dt)
    local scene = self.state.scene
    if scene.physics3D then
        scene.physics3D:update(dt)
    end
    scene.root:find({ className = 'World3D' }):updateNodes(dt)
end

function Simulation:update2D(dt)
    local ui = self.state.scene.root:find('World3D/World2D')
    ui.physics:update(dt)
    ui:updateNodes(dt)
end

return Simulation
