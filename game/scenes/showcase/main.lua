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
    if not os.getenv('KATSA_CLEAN') then
        scene:preparePresentation()
    end
    local systems = scene.systems
    systems:add('simulation', context:require('systems.simulation').create(state), true)
    return state
end

function Scene.update(state, dt)
    if not state.scene.focused then
        return
    end
    state.scene.systems:update(dt)
    if state.captureStep then
        state:update(state.captureStep)
    end
end

function Scene.update3D(state, dt)
    if state.scene.focused and not state.captureStep then
        state.scene.systems:update3D(dt)
    end
end

function Scene.update2D(state, dt, realDt)
    local scene = state.scene
    if not scene.focused then
        return
    end
    scene.root:find('World3D/World2D'):update(realDt or dt, dt)
    scene.systems:update2D(dt, realDt)
end

function Scene.destroy(state)
    Cleanup.run({
        function()
            state.scene.systems:release()
        end,
    })
end

return Scene
