local Prefab = {}

-- Runs once, when the scene is packed; what it creates is the prefab (the same shape as a scene's
-- main.lua: composition lives in scripts/content.lua).
function Prefab.build(scene, package)
    package:require('scripts.content').build(scene)
end

return Prefab
