local unpack = require('source.engine.math.array').unpack
local ipairs = require('source.engine.math.array').ipairs

local Scene = {}
Scene.__index = Scene

function Scene.new(scene)
    scene.camera.position = { 0, 45, -120 }
    scene.camera.rotation = { 12, 0, 0 }
    scene.camera.drawDistance = 900
    local world3D = scene.root:find({ className = 'World3D' })
    local settings = world3D.environment
    settings.lightSettings.maxActiveLights = 32
    settings.debug.gizmos.enabled = false
    world3D:create('Mesh3D', {
        name = 'Floor',
        shape = 'Plane',
        position = { 0, -12, 100 },
        size = { 800, 0, 800 },
        surfaceAppearance = { colorMap = 'dirt' },
    })
    local stress = scene.settings.stress or {}
    local side = stress.side or 20
    for x = 1, side do
        for z = 1, side do
            world3D:create('Mesh3D', {
                name = 'Cube' .. x .. '.' .. z,
                position = { (x - (side + 1) / 2) * 24, 0, z * 24 - 60 },
                size = { 14, 18, 14 },
                surfaceAppearance = { colorMap = (x + z) % 2 == 0 and 'stone' or 'bricks' },
            })
        end
    end
    local count = stress.lights or 64
    for i = 1, count do
        world3D:create(i % 4 == 0 and 'SpotLight3D' or 'PointLight3D', {
            name = 'Stress' .. i,
            position = { ((i - 1) % 8 - 3.5) * 42, 30, math.floor((i - 1) / 8) * 42 },
            rotation = i % 4 == 0 and { 70, 0, 0 } or nil, -- a point light shines all around
            range = 150,
            radius = 25,
            brightness = 1.5,
            color = { 100 + (i * 79) % 155, 100 + (i * 41) % 155, 100 + (i * 23) % 155 },
        })
    end
    return setmetatable({ scene = scene }, Scene)
end

function Scene:update(dt)
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Scene
