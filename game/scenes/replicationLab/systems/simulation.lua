local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

-- Runs without the window focus too: a frozen server would let the client time out and drop every
-- replicated node, so the hosting side keeps ticking while the rest of the lab waits.
Simulation.unfocused = true

function Simulation:update(dt)
    local state = self.state
    if not state.scene.focused then
        state.host:update(dt)
        state.session:update(dt)
    end
end

function Simulation:update3D(dt)
    local state = self.state
    if not state.scene.focused then
        return
    end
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
