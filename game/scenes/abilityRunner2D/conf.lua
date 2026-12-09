local Conf = {
    frameRateLimit = 144,
    -- InputMap actions: the scene runs on any runtime (the minimal Host included), and a player can
    -- rebind them. Defaults only; a binding the player changed is kept.
    input = {
        runnerLeft = { 'key:a', 'key:left' },
        runnerRight = { 'key:d', 'key:right' },
        runnerJump = { 'key:space', 'pad:a' },
        runnerDash = { 'key:lshift', 'pad:x' },
        runnerSlide = { 'key:c', 'pad:b' },
        runnerRespawn = { 'key:r', 'pad:y' },
    },
}

return Conf
