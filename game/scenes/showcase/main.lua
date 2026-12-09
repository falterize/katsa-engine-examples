local Cleanup = require('source.engine.core.cleanup')

-- A looping showcase. Set KATSA_CLEAN=1 to hide the collection runtime UI, and KATSA_LOOP_FPS=<n>
-- to advance by exactly 1/n second per rendered frame (offline capture of a seamless loop).
local Scene = {}

function Scene.create(scene, context)
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', {})
    local Content = context:require('scripts.content')
    local state = Content.new(scene, tonumber(os.getenv('KATSA_LOOP_FPS')))
    state.scene = scene
    context.instance = state
    state.world3D = scene.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    if not os.getenv('KATSA_CLEAN') then
        scene:preparePresentation()
    end
    local systems = scene.systems
    systems:add('simulation', context:require('systems.simulation').create(state), true)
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
    Cleanup.run({
        function()
            state.scene.systems:release()
        end,
    })
end

return Scene
