local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- The 2D layer is stepped here once per frame, like the 3D one: physics first, then its nodes.
function Simulation:update2D(dt)
    local ui = self.state.scene.root:find('World3D/World2D')
    ui.physics:update(dt)
    ui:updateNodes(dt)
end

function Simulation:update3D(dt)
    local state = self.state
    if state.update then
        state:update(dt)
    else
        state.scene.root:find({ className = 'World3D' }):updateNodes(dt)
    end
end

return Simulation
