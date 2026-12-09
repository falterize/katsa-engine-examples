local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- The 2D layer is stepped here once per frame, like the 3D one: physics first, then its nodes.
function Simulation:update2D(dt)
    local ui = self.state.scene.root:find('World3D/World2D')
    ui.physics2D:update(dt)
    ui:updateNodes(dt)
end

function Simulation:update3D(dt)
    local state = self.state
    if state.update then
        state:update(dt)
    else
        state.scene.world:updateNodes(dt)
    end
end

return Simulation
