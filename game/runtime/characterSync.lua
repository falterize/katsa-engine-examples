-- Keeps a scene's driven character in step with the frame: the character reads the scene camera
-- before and after the camera update, and is the world's interaction source (a scene sets
-- `scene.character`; scenes without one are untouched). A scene module of the project runtime.
local CharacterSync = {}
CharacterSync.__index = CharacterSync

function CharacterSync.install(scene)
    return setmetatable({ scene = scene }, CharacterSync)
end

-- The character follows the scene camera unless the free debug camera has taken over.
function CharacterSync:sync()
    local scene = self.scene
    if scene.character and not scene.freeDebugCamera then
        scene.character.camera = scene.camera
    end
end

function CharacterSync:presentation()
    local scene = self.scene
    if scene.character then
        scene.root:find({ className = 'World3D' }):setInteractionSource(scene.character.body.node)
    end
end

CharacterSync.beforeUpdate = CharacterSync.sync
CharacterSync.afterUpdate = CharacterSync.sync

return CharacterSync
