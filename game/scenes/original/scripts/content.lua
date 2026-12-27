local unpack = require('source.engine.math.array').unpack
local ipairs = require('source.engine.math.array').ipairs

local Scene = {}
Scene.__index = Scene

function Scene.new(scene)
    local data = require('scene.scripts.data.layout')
    for _, entry in ipairs(data.objects) do
        local a = entry.args
        scene.root:find({ className = 'World3D' }):create('Mesh3D', {
            name = tostring(a[1]),
            shape = entry.shape,
            position = { unpack(a[2]) },
            size = { unpack(a[3]) },
            surfaceAppearance = { colorMap = a[4] },
        })
    end
    scene.root:find({ className = 'World3D' }).byName.Sphinx.size[2] = 150
    for _, a in ipairs(data.lights) do
        scene.root:find({ className = 'World3D' }):create(a[3], {
            name = a[1],
            position = { unpack(a[2]) },
            rotation = a[3] ~= 'PointLight3D' and { unpack(a[4]) } or nil,
            color = { unpack(a[5]) },
            brightness = a[6],
            range = a[7],
            radius = a[8],
            enabled = a[9],
            rainbow = a[10],
        })
    end
    scene.rainbowMotion =
        { enabled = true, center = { 0, 15, -100 }, amplitude = 25, arc = 55, period = 5, hz = 15 }
    scene.boards = require('scene.scripts.ui.world.billboards').build(scene)
    return setmetatable({ scene = scene }, Scene)
end

function Scene:update(dt)
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Scene
