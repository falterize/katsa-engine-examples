-- The 3D backdrop: a small world behind the interface (a ground of tiles, a ring of coloured
-- solids turning around a pillar, a slowly orbiting camera). It only shows that a 3D world and the
-- window's content scaling work together; nothing in it is physical.

local Backdrop = {}
Backdrop.__index = Backdrop

local SOLIDS = 7
local RADIUS = 7

local function solid(scene, name, shape, position, size, color)
    local world3D = scene.root:find({ className = 'World3D' })
    return world3D:create('Mesh3D', {
        name = name,
        shape = shape,
        position = position,
        size = size,
        color = color,
        surfaceAppearance = { colorMap = 'white' },
    })
end

function Backdrop.create(scene)
    local self = setmetatable({ scene = scene, time = 0, solids = {} }, Backdrop)
    local world3D = scene.root:find('World3D')
    self.camera = world3D:create('Camera3D', { name = 'BackdropCamera' })
    world3D.currentCamera = self.camera
    scene.root:find({ className = 'World3D' }):configure({
        sky = { enabled = false },
        fog = { enabled = false },
        ambient = { 200, 200, 210 },
    })
    for x = -3, 3 do
        for z = -3, 3 do
            local shade = (x + z) % 2 == 0 and 0.2 or 0.12
            solid(
                scene,
                'Tile' .. x .. '_' .. z,
                'Box',
                { x * 4, -1, z * 4 },
                { 4, 0.4, 4 },
                { shade, shade + 0.04, shade + 0.1 }
            )
        end
    end
    solid(scene, 'Pillar', 'Box', { 0, 2, 0 }, { 1.6, 6, 1.6 }, { 0.85, 0.85, 0.9 })
    for index = 1, SOLIDS do
        local hue = index / SOLIDS
        local color = {
            0.5 + 0.5 * math.sin(hue * 6.28),
            0.5 + 0.5 * math.sin(hue * 6.28 + 2.1),
            0.5 + 0.5 * math.sin(hue * 6.28 + 4.2),
        }
        self.solids[index] = solid(
            scene,
            'Solid' .. index,
            index % 2 == 0 and 'Sphere' or 'Box',
            { 0, 1, 0 },
            { 2, 2, 2 },
            color
        )
    end
    self:update(0)
    return self
end

function Backdrop:update(dt)
    self.time = self.time + dt
    for index, mesh in ipairs(self.solids) do
        local angle = self.time * 0.6 + index / SOLIDS * math.pi * 2
        mesh.position = {
            math.cos(angle) * RADIUS,
            1.5 + math.sin(self.time * 1.7 + index) * 0.8,
            math.sin(angle) * RADIUS,
        }
        mesh.rotation = { self.time * 40 + index * 20, self.time * 55, 0 }
    end
    local orbit = self.time * 0.15
    self.camera.position = { math.sin(orbit) * 4, 9, -20 + math.cos(orbit) * 2 }
    self.camera.rotation = { -22, math.sin(orbit) * -10, 0 }
end

function Backdrop:release() end

return Backdrop
