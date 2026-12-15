
-- The scene is one seamless loop: every moving part makes whole turns in LOOP seconds, and the
-- palette is the logo's (crimson, magenta, violet on black).
local Showcase = {}
Showcase.__index = Showcase

local LOOP = 10
local TAU = math.pi * 2
local ORBS = 9

local CRIMSON = { 1, 0.1, 0.3 }
local MAGENTA = { 0.95, 0.2, 0.9 }
local VIOLET = { 0.5, 0.25, 1 }
local PALETTE = { CRIMSON, MAGENTA, VIOLET }

local function points(a, b, c)
    return { { time = 0, value = a }, { time = 0.5, value = b }, { time = 1, value = c } }
end

local function emitter(world, name, parent, props)
    local base = { name = name, blendMode = 'Add', seed = #name }
    for key, value in pairs(props) do
        base[key] = value
    end
    return world:create('ParticleEmitter3D', base, parent)
end

function Showcase.new(scene, captureFps)
    local self = setmetatable({ scene = scene, time = 0, orbs = {}, lights = {} }, Showcase)
    self.captureStep = captureFps and 1 / captureFps
    -- Nothing here is steered by the player: no joystick.
    scene.controls.joystick.blocked = true
    local world = scene.root:find({ className = 'World3D' })
    local environment = world.environment
    environment.debug.gizmos.enabled = false
    environment.sky.enabled = false
    environment.ambient = { 40, 24, 48 }
    environment.shadows.enabled = false
    environment.glow.enabled = true
    environment.glow.intensity = 0.8
    environment.glow.hdrThreshold = 0.62
    environment.ssao.enabled = true
    environment.render.screenSpaceAA = 'FXAA'
    environment.adjustments.enabled = true
    environment.adjustments.contrast = 1.12
    environment.adjustments.saturation = 1.15
    environment.fog.enabled = true
    environment.fog.volumetric = true
    environment.fog.color = { 70, 20, 90 }
    environment.fog.density = 0.005
    environment.fog.volumetricDistance = 260
    environment.lightSettings.maxActiveLights = 8

    world:create('Mesh3D', {
        name = 'Floor',
        shape = 'Plane',
        position = { 0, 0, 0 },
        size = { 900, 0, 900 },
        surfaceAppearance = { color = { 0.16, 0.1, 0.2 }, metalness = 0.6, roughness = 0.3 },
    })
    self.core = world:create('Mesh3D', {
        name = 'Core',
        shape = 'Sphere',
        position = { 0, 26, 0 },
        size = { 30, 30, 30 },
        surfaceAppearance = {
            color = { 0.08, 0.02, 0.06 },
            metalness = 0.9,
            roughness = 0.15,
            emissionColor = CRIMSON,
            emissionStrength = 2.2,
        },
    })
    for i = 1, ORBS do
        local color = PALETTE[(i - 1) % 3 + 1]
        self.orbs[i] = world:create('Mesh3D', {
            name = 'Orb' .. i,
            shape = i % 2 == 0 and 'Sphere' or 'Capsule',
            size = i % 2 == 0 and { 7, 7, 7 } or { 7, 14, 7 }, -- a capsule: diameter, height
            surfaceAppearance = {
                color = { 0.9, 0.9, 0.95 },
                metalness = 1,
                roughness = 0.12,
                emissionColor = color,
                emissionStrength = 0.9,
            },
        })
    end
    world:create('DirectionalLight3D', {
        name = 'Moon',
        rotation = { 50, 200, 0 },
        color = { 120, 90, 200 },
        brightness = 0.35,
    })
    for i = 1, 3 do
        local color = PALETTE[i]
        self.lights[i] = world:create('PointLight3D', {
            name = 'Light' .. i,
            position = { 0, 30, 0 },
            range = 220,
            radius = 20,
            brightness = 5,
            color = { color[1] * 255, color[2] * 255, color[3] * 255 },
        })
    end
    local anchor = world:create('Attachment3D', { name = 'CoreAnchor', position = { 0, 26, 0 } })
    emitter(world, 'Embers', anchor, {
        rate = 70,
        shape = 'Sphere',
        shapeSize = { 70, 6, 70 },
        surfaceOnly = true,
        lifetime = { 3, 5 },
        speed = { 6, 14 },
        spread = 25,
        startSize = { 2.4, 4.5 },
        gravityScale = -0.04,
        drag = 0.3,
        lifetimeBindings = {
            size = points(0.2, 1, 0),
            color = points({ 1, 0.9, 0.95 }, { 1, 0.2, 0.55 }, { 0.45, 0.1, 0.9 }),
        },
    })
    emitter(world, 'Swirl', anchor, {
        rate = 60,
        shape = 'Sphere',
        surfaceOnly = true,
        shapeSize = { 110, 110, 110 },
        lifetime = { 2.5, 4 },
        speed = { 0, 0 },
        startSize = { 2, 4 },
        attractionEnabled = true,
        attractionStrength = 70,
        attractionSoftening = 30,
        attractionPoint = { 0, 0, 0 },
        drag = 0.25,
        lifetimeBindings = {
            color = points({ 1, 0.4, 0.8 }, { 0.8, 0.2, 1 }, { 1, 0.1, 0.3 }),
        },
    })
    return self
end

function Showcase:pose()
    local phase = (self.time % LOOP) / LOOP * TAU
    self.core.rotation = { 0, phase * 180 / TAU, 0 }
    for i, orb in ipairs(self.orbs) do
        local a = phase * (i % 2 == 0 and 1 or -1) + i / ORBS * TAU
        local radius = 52 + (i % 3) * 9
        orb.position = {
            math.cos(a) * radius,
            26 + math.sin(phase * 2 + i * 1.7) * 9,
            math.sin(a) * radius,
        }
        orb.rotation = { phase * 180 / TAU * 2, phase * 180 / TAU, 0 }
    end
    for i, light in ipairs(self.lights) do
        local a = -phase + i / 3 * TAU
        light.position = { math.cos(a) * 55, 14 + i * 4, math.sin(a) * 55 }
    end
    -- One full turn of the camera per loop, always looking at the core.
    local a, radius, height = phase, 112, 70
    local camera = self.scene.camera
    camera.position = { math.sin(a) * radius, height, -math.cos(a) * radius }
    camera.rotation = { -math.deg(math.atan((height - 30) / radius)), math.deg(-a), 0 }
end

function Showcase:update(dt)
    self.time = self.time + dt
    self:pose()
    local world3D = self.scene.root:find({ className = 'World3D' })
    world3D:updateNodes(dt)
end

return Showcase
