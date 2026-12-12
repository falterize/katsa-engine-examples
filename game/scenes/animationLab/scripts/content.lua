local ipairs = require('source.engine.math.array').ipairs
local Sequence = require('source.engine.animation.clips.sequence')

local Lab = {}
Lab.__index = Lab

function Lab.new(scene)
    local self = setmetatable({ scene = scene }, Lab)
    local world3D = scene.root:find({ className = 'World3D' })
    world3D.environment.shadows.enabled = false
    world3D.environment.debug.gizmos.enabled = false
    scene.camera.position = { 0, 40, -120 }
    scene.camera.rotation = { -12, 0, 0 }
    scene:createPhysics3D({ unitsPerMeter = 20 })
    world3D.physics = scene.physics3D
    self.body = world3D:create(
        'Body3D',
        { name = 'AnimatedPlatform', bodyType = 'Kinematic', position = { -35, 10, 50 } }
    )
    world3D:create('Collider3D', { shape = 'Box', size = { 24, 8, 24 } }, self.body)
    world3D:create('Mesh3D', {
        name = 'PlatformVisual',
        size = { 24, 8, 24 },
        surfaceAppearance = { colorMap = 'bricks' },
    }, self.body)
    self.ramp = world3D:create('Ramp', {
        name = 'PreparedMotion',
        mode = 'Animated',
        playbackTime = 2,
        reverses = true,
        repeatCount = -1,
        reverseDelay = 0.25,
        repeatDelay = 0.5,
        interpolation = 'Curve',
        points = {
            { time = 0, value = 0, outgoing = { 0.2, 0 } },
            {
                time = 1,
                value = 1,
                incoming = { 0.8, 1 },
            },
        },
        bindings = {
            position = Sequence.linear({ -35, 10, 50 }, { 35, 30, 50 }),
            rotation = Sequence.linear({ 0, 0, 0 }, { 0, 90, 0 }),
        },
    }, self.body)
    return self
end

function Lab:update(dt)
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
    self.scene.physics3D:update(dt)
end

return Lab
