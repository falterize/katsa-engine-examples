local SceneButton = {
    base = 'Body3D',
    properties = {
        size = { type = 'vector3', hint = 'Size of the button box (collider and mesh).' },
    },
}

function SceneButton.initialize(self)
    self.bodyType = 'Static'
    self.friction = 0.8
end

-- A button is a static Body3D with a Collider3D and the visible Mesh3D as children.
function SceneButton:bindPhysics(player, manager, factory, zone)
    self:create('Collider3D', { shape = 'Box', size = self.size })
    self:create('Mesh3D', { name = 'ButtonMesh', size = self.size, color = { 0.95, 0.3, 0.2 } })
    self.contactBegin:connect(function(other)
        if not self.activated and other and other == player then
            self.activated = true
            manager:requestSwitch(factory, zone)
        end
    end)
end

function SceneButton.register(world)
    return world:registerNodeType('SceneButton', SceneButton)
end

return SceneButton
