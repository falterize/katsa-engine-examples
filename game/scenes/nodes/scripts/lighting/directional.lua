-- Example-only shared directional setup; every source is a real hierarchy node.
local Directional = {}

function Directional.create(world, name)
    name = name or 'Sun'
    local existing = world:find({ className = 'DirectionalLight3D', name = name }, true)
    if existing then
        return existing
    end
    return world:create('DirectionalLight3D', {
        name = name,
        rotation = { 63.434948822922, 53.130102354156, 0 },
        color = { 255, 238, 210 },
        brightness = 1,
    })
end

return Directional
