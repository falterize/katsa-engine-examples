local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- The 2D layer's physics is stepped here, once per frame (autoUpdatePhysics is off).
function Simulation:update2D(dt)
    local ui = self.state.scene.root:find('World3D/World2D')
    ui:updatePhysics(dt)
end

function Simulation:release()
    self.state.scene.root:find('World3D/World2D').autoUpdatePhysics = false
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
