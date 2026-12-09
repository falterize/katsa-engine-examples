local Application = require('./application')

-- The project's part of the startup (named by `startup` in conf.lua): scenes are opened by the
-- project's runtime, so a scene can be a Game, a standalone Host or an interface.
return {
    createScene = Application.new,
}
