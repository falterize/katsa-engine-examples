local unpack = require('source.engine.math.array').unpack
local ipairs = require('source.engine.math.array').ipairs
local Models = require('source.engine.import.models')

local Scene = {}
Scene.__index = Scene

function Scene.new(scene)
    scene.camera.position = { 0, 18, -75 }
    local world3D = scene.root:find({ className = 'World3D' })
    world3D.environment.fog.enabled = false
    world3D.environment.debug.gizmos.enabled = false
    world3D.environment.ambient = { 130, 130, 145 }
    world3D:create('Mesh3D', {
        name = 'Floor',
        shape = 'Plane',
        position = { 0, -10, 40 },
        size = { 200, 0, 200 },
        surfaceAppearance = { colorMap = 'dirt' },
    })
    local obj = Models.load('assets/models/examples/pyramid.obj', scene.resources)
    Models.instantiate(
        scene.root:find({ className = 'World3D' }),
        obj,
        { name = 'OBJ', position = { -28, -10, 35 }, size = { 20, 20, 20 } }
    )
    scene.model = Models.load('scene://models/animated.glb', scene.resources)
    Models.instantiate(
        scene.root:find({ className = 'World3D' }),
        scene.model,
        { name = 'GLB', position = { 25, 0, 35 }, size = { 18, 18, 18 } }
    )
    local track = (scene.model.animator or scene.model.controller):load(1)
    track.looped = true
    track:play()
    scene.modelTrack = track
    local converted = Models.load('assets/models/examples/converted.glb', scene.resources)
    Models.instantiate(
        scene.root:find({ className = 'World3D' }),
        converted,
        { name = 'FBX', position = { 0, 0, 85 }, size = { 10, 10, 10 } }
    )
    world3D:create('PointLight3D', {
        name = 'ModelLight',
        position = { 0, 45, 5 },
        range = 180,
        radius = 10,
        color = { 255, 220, 175 },
    })
    world3D:create('Mesh3D', {
        name = 'Glass',
        position = { 0, 2, 5 },
        size = { 18, 24, 1 },
        color = { 0.3, 0.7, 1 },
        transparency = 0.7,
        blend = true,
    })
    local b = scene.root:find({ className = 'World3D' }):create('BillboardUI', {
        name = 'Attached',
        adornee = scene.model.objects[1],
        position = { 0, 28, 0 },
        size = { 0, 360, 0, 100 },
        canvasSize = { 0, 360, 0, 100 },
        sizeMode = 'Screen',
        onTop = false,
        maxDistance = 250,
    })
    do
        local node = b.ui:labelButton({
            position = { 0, 0, 0, 0 },
            size = { 0, 360, 0, 100 },

            backgroundColor = { 0.15, 0.25, 0.4 },
            backgroundTransparency = 0,
            text = 'ANIMATED GLB\nTap to play spatial stereo',
            fontSize = 26,
        }, b.ui.content)
        node:connect('press', function()
            scene.audio:play('assets/audio/effects/stereoChime.wav', {
                object = scene.model and scene.model.objects[1],
                minDistance = 30,
                maxDistance = 220,
            })
        end)
    end
    return setmetatable({ scene = scene }, Scene)
end

function Scene:update(dt)
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Scene
