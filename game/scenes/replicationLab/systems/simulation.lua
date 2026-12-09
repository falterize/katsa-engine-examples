local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Every frame, focused or not: the server and the client connection keep ticking.
function Simulation:update(dt)
    self.state:serveNetwork(dt)
end

-- Called by main.lua only while the window is focused.
function Simulation:update3D(dt)
    local state = self.state
    -- Install only while this system runs; disabling it freezes the FSM and solver.
    if not self.beforeStep then
        self.beforeStep = function(_, step)
            state.player:step(step)
        end
        state.scene.physics.beforeStep = self.beforeStep
    end
    state.scene.physics:update(dt)
    state.scene.world:updateNodes(dt)
    state:updateNetwork(dt)
    state.orbit:update()
end

function Simulation:release()
    self.state.scene.physics.beforeStep = nil
end

return Simulation
