local Conf = {
    -- An independent scene: viewport UI layout, no project modules and no tool bar.
    modules = { 'source.engine.debug.console.overlay' },
    plugins = { devTools = false },
    frameRateLimit = 500,
}

return Conf
