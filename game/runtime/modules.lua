-- Optional scene modules per runtime (see source/engine/scenes/runtime/modules.lua). Each entry is a
-- module under game/. Delete a line, and the folder it names, to build without that feature; the
-- engine and the scenes keep working because they only reach modules through `scene:module(name)`
-- and the hooks.
return {
    -- The full runtime: the demonstration runtime for the example scenes.
    game = {
        'game.runtime.overlays',
        'game.runtime.touchControls',
        'game.runtime.freeCamera',
        'source.engine.debug.console.overlay',
        'game.runtime.debugMenu',
        'game.runtime.navigation',
        'game.runtime.editor',
        'game.runtime.pauseMenu', -- last: Esc reaches the tools first
    },
    -- The standalone host of independent games: only the Stats and Console overlays.
    standalone = {
        'source.engine.debug.console.overlay',
    },
}
