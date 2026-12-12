-- Independent worlds share immutable resources, never lighting/camera/simulation state.
local Demo = {}
Demo.__index = Demo

function Demo.new(scene)
    return setmetatable({ scene = scene, views = {} }, Demo)
end

function Demo:update(dt)
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Demo
