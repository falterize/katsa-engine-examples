-- A scene object: a plain Mesh3D, or, with `bodySettings`, a Body3D that owns a Collider3D (its
-- shape) and the Mesh3D you see. Returns the node to move: the mesh or the body.
local Object = {}

-- Body3D properties that bodySettings may carry besides `type` and `collider`.
local BODY_KEYS = {
    'mass',
    'density',
    'friction',
    'restitution',
    'linearDamping',
    'angularDamping',
    'gravityScale',
    'autoSleep',
}

function Object.create(scene, name, position, size, properties, bodySettings)
    local world = scene.root:find('World3D')
    properties = properties or {}
    properties.size = size
    if not bodySettings then
        properties.name = name
        properties.position = position
        return world:create('Mesh3D', properties)
    end
    local body = {
        name = name,
        position = position,
        size = size,
        bodyType = bodySettings.type or 'Dynamic',
    }
    for _, key in ipairs(BODY_KEYS) do
        body[key] = bodySettings[key]
    end
    local node = world:create('Body3D', body)
    local collider = bodySettings.collider or { shape = 'Box' }
    if collider.shape == 'Box' and not collider.size then
        collider.size = size
    end
    world:create('Collider3D', collider, node)
    properties.name = name .. 'Mesh'
    world:create('Mesh3D', properties, node)
    return node
end

return Object
