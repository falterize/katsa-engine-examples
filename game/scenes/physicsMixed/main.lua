local Cleanup = require('source.engine.core.util.cleanup')

local Scene = {}
local systemSettings = {
    simulation = { order = 10, enabled = true },
}

function Scene.create(scene, context)
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', {})
    scene.root:find({ className = 'World3D' }):configure({
        sky = { enabled = false },
        fog = { enabled = false },
        ambient = { 180, 180, 180 },
    })
    local Content = context:require('scripts.content')
    local state = Content.create(scene)
    state.scene = scene
    context.instance = state
    state.world3D = scene.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    if scene.preparePresentation then
        scene:preparePresentation()
    end
    context:require('scripts.ui.interface').create(state)
    -- Discovered once at creation; order and startup are controlled by this scene.
    require('source.engine.scenes.runtime.systems').discover(scene, context, state, systemSettings)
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
        scene.systems:update2D(time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    Cleanup.run({
        function()
            state.scene.systems:release()
        end,
        function()
            if state.release then
                state:release()
            end
        end,
    })
end

return Scene
