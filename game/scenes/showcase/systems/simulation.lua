local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Offline capture (KATSA_LOOP_FPS) advances the content by a fixed step per frame instead.
function Simulation:update3D(dt)
    local state = self.state
    if state.captureStep then
        state:update(state.captureStep)
    elseif state.update then
        state:update(dt)
    else
        state.scene.root:find({ className = 'World3D' }):updateNodes(dt)
    end
end

return Simulation
