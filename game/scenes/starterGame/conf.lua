local Conf = {
    -- An independent scene: viewport UI layout, no project modules and no tool bar.
    uiReference = false,
    modules = { 'source.engine.debug.console.overlay' },
    plugins = { devTools = false },
    frameRateLimit = 500,
}

return Conf
