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
    state.world3D = scene.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    scene.systems:add('simulation', context:require('systems.simulation').create(state), true)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    local time = scene.time
    local dt3D = time:scaled(state.world3D)
    scene.systems:update(dt3D)
    -- Everything below waits while the window is unfocused.
    if scene.focused then
        scene.systems:update3D(dt3D)
        scene.systems:update2D(dt) -- each World2D applies its own TimeScale
    end
end

function Scene.destroy(state)
    state.scene.systems:release()
    state:release()
end

return Scene
