local Scene = {}
local systemSettings = {
    simulation = { order = 10, enabled = true },
}

function Scene.create(scene, context)
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', {})
    local Content = context:require('scripts.content')
    local state = Content.new(scene)
    state.scene = scene
    state.context = context
    context.instance = state
    state.world3D = scene.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    scene:preparePresentation()
    context:require('scripts.ui.interface').create(state)
    -- F4, Stats, Console and the Profiler are ImGui windows when the native library loads; say so
    -- when it does not, instead of silently showing the legacy menus.
    local devtools = scene:module('editor')
    if devtools and not devtools.imgui then
        state:notify(
            'Dear ImGui is not loaded ('
                .. tostring(devtools.reason)
                .. '): F4 shows the legacy Debug menu'
        )
    end
    -- Discovered once at creation; order and startup are controlled by this scene.
    scene.systems:discover(context, state, systemSettings)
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
