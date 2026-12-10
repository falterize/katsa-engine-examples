local Loader = require('source.engine.scenes.package.loader')
local Catalog = require('source.engine.scenes.package.catalog')

-- The project's scene factory: opens a scene and runs it on the engine's scene host with the
-- project's module list (`game/runtime/modules.lua`) and the 1280x720 reference UI layout the
-- example scenes are authored in. A scene's conf overrides either: `modules = { ... }` replaces the
-- list, `uiReference = false` lays its UI out over the viewport.
local Application = {}

local REFERENCE = { 1280, 720 }

function Application.new(manager, source, options)
    local package = Loader.open(source, Catalog, require('game.runtime.assetRoots').shared)
    options = options or {}
    options.uiReference = options.uiReference or REFERENCE
    if not package.settings.modules then
        options.modules = options.modules or require('game.runtime.modules')
    end
    return require('source.engine.scenes.runtime.host').new(manager, package, options)
end

return Application
