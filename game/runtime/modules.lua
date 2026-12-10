-- The project's scene modules (see source/engine/scenes/runtime/modules.lua). Each entry is a
-- module under game/. Delete a line, and the folder it names, to build without that feature; the
-- engine and the scenes keep working because they only reach modules through `scene:module(name)`
-- and the hooks.
return {
    'source.engine.scenes.runtime.overlays',
    'game.runtime.touchControls',
    'game.runtime.freeCamera',
    'game.runtime.characterSync',
    -- The scene modules of the enabled plugins (devTools: editor, Debug menu) come before the
    -- console overlay: the ImGui host takes F1/F3/F4 first, the overlay is the fallback.
    '@plugins',
    'source.engine.debug.console.overlay',
    'game.runtime.pauseMenu', -- Esc reaches the tools first
    'game.runtime.referenceLayout', -- last: converts the pixel UI of every module above
}
