local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(lab)
    return setmetatable({ lab = lab }, Simulation)
end

function Simulation:update3D(dt)
    local lab = self.lab
    lab.scene.physics3D:update(dt)
    local world3D = lab.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
    if lab.info then
        lab.info.text = string.format(
            'Wave: %s / Order %d / Speed %.2f / Weight %.2f\n10 attachment constraints; rolling '
                .. 'spheres and live motors.',
            lab.tracks.wave.state,
            lab.tracks.wave.order,
            lab.tracks.wave.speed,
            lab.tracks.wave._blendWeight
        )
    end
end

return Simulation
