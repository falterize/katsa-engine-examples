local Scene = {}
local systemSettings = {}

function Scene.create(scene, context)
    local Controller = context:require('scripts.ui.controller')
    local state = Controller.new(scene.manager)
    context.instance = state
    scene.state = state
    state.scene = scene
    state.package = context
    state.systems = scene.systems
    state:load()
    state.world3D = state.root:find('World3D')
    state.world2D = state.world3D:find('World2D')
    local systems = state.systems
    -- Discovered once at creation; order and startup are controlled by this scene.
    scene.systems:discover(context, state, systemSettings)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    local time = scene.time
    local dt3D = time:scaled(state.world3D)
    state.systems:update(dt3D)
    -- Everything below waits while the window is unfocused.
    if scene.focused then
        state.systems:update3D(dt3D)
        state.systems:update2D(time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    Cleanup.run({
        function()
            state.systems:release()
        end,
        function()
            if state.release then
                state:release()
            end
        end,
    })
end

return Scene
