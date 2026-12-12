local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Called every focused frame by main.lua. `dt` is already scaled by the World3D's TimeScale.
function Simulation:update3D(dt)
    local state = self.state
    if state.preferences.rotationEnabled then
        state.cube.rotation[2] = (state.cube.rotation[2] + dt * 30) % 360
    end
    -- Step the physics first (only if the scene created it with scene:createPhysics3D), then the
    -- nodes: scripts, animations and particles see the poses the bodies just reached.
    if state.scene.physics3D then
        state.scene.physics3D:update(dt)
    end
    local world3D = state.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

-- Same for the World2D, with the delta scaled by the World2D's TimeScale. With 2D physics
-- (scene:createPhysics2D) add `state.world2D.physics:update(dt)` before `updateNodes`.
function Simulation:update2D(dt)
    self.state.world2D:updateNodes(dt)
end

return Simulation
