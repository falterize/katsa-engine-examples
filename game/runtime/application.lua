local Loader = require('source.engine.scenes.package.loader')
local Catalog = require('source.engine.scenes.package.catalog')

local Application = {}

function Application.new(manager, source, options)
    local package = Loader.open(source, Catalog, require('game.runtime.assetRoots').shared)
    if package.settings.runtime == 'standalone' then
        options = options or {}
        options.modules = options.modules or require('game.runtime.modules').standalone
        return require('source.engine.scenes.runtime.host').new(manager, package, options)
    end
    if package.settings.kind == 'interface' then
        return require('source.engine.scenes.runtime.interface').new(manager, package, options)
    end
    return require('game.runtime.game').new(
        manager,
        package.id,
        { _package = package, modules = options and options.modules }
    )
end

return Application
