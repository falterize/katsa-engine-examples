local Loader = require('source.engine.scenes.package.loader')
local Catalog = require('source.engine.scenes.package.catalog')

-- The project's scene factory: opens a scene and runs it on the engine's scene host with the
-- project's module list (`game/runtime/modules.lua`). A scene's conf can replace the list with
-- `modules = { ... }`.
local Application = {}

function Application.new(manager, source, options)
    local package = Loader.open(source, Catalog, require('game.runtime.assetRoots').shared)
    options = options or {}
    if not package.settings.modules then
        options.modules = options.modules or require('game.runtime.modules')
    end
    return require('source.engine.scenes.runtime.host').new(manager, package, options)
end

return Application
