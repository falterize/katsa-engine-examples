-- The `main.lua` of a map prefab scene: boxes marked with the `Solid` attribute (each client gives
-- them physics, see scripts/game/solids.lua) around the origin of the prefab.
local MapPrefab = {}

function MapPrefab.define(spec)
    local Prefab = {}

    function Prefab.build(scene)
        for index, box in ipairs(spec.boxes) do
            scene.root
                :find({ className = 'World3D' })
                :create('Mesh3D', {
                    name = 'Part' .. index,
                    position = { box[1], box[2], box[3] },
                    size = { box[4], box[5], box[6] },
                    color = box[7],
                })
                :setAttribute('Solid', true)
        end
        return spec
    end

    return Prefab
end

return MapPrefab
