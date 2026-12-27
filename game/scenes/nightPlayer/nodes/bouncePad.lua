local BouncePad = {
    base = 'Body3D',
    signals = { 'launched' },
    properties = {
        size = { type = 'vector3', hint = 'Size of the pad box (collider and mesh).' },
        launchSpeed = {
            type = 'number',
            hint = 'Upward launch speed in world units per second.',
            min = 0,
        },
    },
}

function BouncePad.initialize(self)
    self.enabled = self.enabled ~= false
    self.launchSpeed = self.launchSpeed or 160
    self:onDestroy(function()
        self.pendingLaunch = nil
    end)
    self.bodyType = 'Static'
    self.friction = 0.7
    self.restitution = 0
end

-- A pad is a static Body3D with a Collider3D and the visible Mesh3D as children.
function BouncePad:bindPhysics(player)
    self:create('Collider3D', { shape = 'Box', size = self.size })
    self:create('Mesh3D', { name = 'PadMesh', size = self.size, color = { 0.2, 0.85, 0.4 } })
    self.contactBegin:connect(function(other)
        if self.enabled and other and other == player then
            self.pendingLaunch = other
        end
    end)
end

function BouncePad:update(dt)
    local body = self.pendingLaunch and self.pendingLaunch.physics
    if self.enabled == false then
        self.pendingLaunch = nil
        return
    end
    if not body then
        return
    end
    self.pendingLaunch = nil
    if body.destroyed then
        return
    end
    self._launchVelocity = self._launchVelocity or {}
    local velocity = body:getVelocity(self._launchVelocity)
    velocity[2] = self.launchSpeed
    body:setVelocity(velocity)
    self.launched:emit(body.node)
end

function BouncePad.register(world)
    return world:registerNodeType('BouncePad', BouncePad)
end

return BouncePad
