-- Multiplayer cars client: LAN server list, driving, chat, voice and nitro refill by rewarded ad.
-- This file only wires the lifecycle; the game lives in scripts/ and the car in nodes/vehicle/.
-- The authoritative server is server/ (settings.server): `--server` runs it instead of this file.
local Scene = {}

function Scene.create(scene, context)
    local Session = context:require('scripts.content')
    -- Esc opens the pause menu without stopping time: the host's server must keep simulating.
    require('source.runtime.pauseMenu').attach(scene, true)
    scene:preparePresentation()
    local state = Session.new(scene)
    context.instance = state
    scene.systems:add('simulation', context:require('systems.simulation').create(state), true)
    return state
end

function Scene.update(state, dt)
    state.scene.systems:update(dt)
end

function Scene.update3D(state, dt)
    state.scene.systems:update3D(dt)
end

function Scene.update2D(state, dt)
    state.scene.systems:update2D(dt)
end

function Scene.destroy(state)
    state.scene.systems:release()
    state:release()
end

return Scene
