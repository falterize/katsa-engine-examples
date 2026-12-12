
local Spatial = {}

function Spatial.create(state)
    local scene = state.scene
    local world3D = scene.root:find({ className = 'World3D' })
    local physics = scene:createPhysics3D({
        unitsPerMeter = 2,
        gravity = { 0, -19.62, 0 },
        backend = 'jolt',
    })
    scene.camera.position = { 0, 5, -14 }
    scene.camera.rotation = { -12, 0, 0 }
    local function box(name, position, size, kind)
        local body = world3D:create('Body3D', {
            name = name,
            position = position,
            size = size,
            bodyType = kind or 'Dynamic',
        })
        body:create('Collider3D', { shape = 'Box', size = size })
        body:create('Mesh3D', {
            name = name .. 'Mesh',
            size = size,
            color = { 0.75, 0.35, 0.2 },
            surfaceAppearance = { colorMap = 'white' },
        })
        return body
    end
    box('Floor3D', { 0, -3, 5 }, { 16, 1, 16 }, 'Static')
    for i = 1, 8 do
        box('Crate3D_' .. i, { i % 3 * 2 - 2, i * 1.8, 5 }, { 1.3, 1.3, 1.3 })
    end
    local owner =
        world3D:create('Body3D', { name = 'EditedHullBody3D', position = { 4, 6, 5 } })
    local mesh = world3D:create('Mesh3D', {
        name = 'HullSource3D',
        size = { 2, 2, 2 },
        color = { 0.2, 0.8, 0.5 },
        surfaceAppearance = { colorMap = 'white' },
    }, owner)
    local collider = world3D:create('Collider3D', { collisionLevel = 'Single Convex' }, owner)
    local points, indices = collider:getPointsFromMesh(mesh)
    for _, point in ipairs(points) do
        if point[2] > 0 then
            point[1] = point[1] + 0.4
        end
    end
    collider:setPoints(points, indices)
    -- Independent dimensions exchange gameplay events, never native collision contacts.
    state.ball:connect('triggerEnter', function()
        for _, body in ipairs(physics.bodies) do
            if body.type == 'Dynamic' then
                body:applyImpulse({ 0, 8, 0 })
            end
        end
    end)
end

return Spatial
