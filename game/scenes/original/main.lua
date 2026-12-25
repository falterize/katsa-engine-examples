local Scene = {}
local systemSettings = {
    simulation = { order = 10, enabled = true },
    motion = { order = 20, enabled = true },
}

function Scene.create(scene, context)
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', {})
    scene.resources:define('bricks', { path = 'shared://textures/surfaces/bricks.jpg' })
    scene.resources:define(
        'deltarune',
        { path = 'scene://textures/deltarune.jpg', filter = 'nearest' }
    )
    scene.resources:define('dirt', { path = 'shared://textures/surfaces/dirt.jpg' })
    scene.resources:define('second', { path = 'scene://textures/second.jpg' })
    scene.resources:define('skebob', { path = 'scene://textures/skebob.jpg' })
    scene.resources:define(
        'stone',
        { path = 'shared://textures/surfaces/stone.png', filter = 'nearest' }
    )
    local Content = context:require('scripts.content')
    local state = Content.new(scene)
    state.scene = scene
    context.instance = state
    state.world3D = scene.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    scene:preparePresentation()
    context:require('scripts.ui.interface').create(state)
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
