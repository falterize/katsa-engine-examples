-- Esc pause menu, a scene module. The project's module list installs it (freezing game time while
-- open); a scene's main.lua can replace it:
--
--     require('game.runtime.pauseMenu').attach(scene, true)  -- keeps time running (hosted multiplayer)
--
-- It is an overlay inside the scene, not a scene of its own, so the scene keeps updating under it.
-- Opening sets the time scale to 0 and closing restores the previous value; with `keepTime`
-- the time scale is never touched.
local PauseMenu = {}
PauseMenu.__index = PauseMenu

-- The module-list entry: the default menu, which freezes time while open.
function PauseMenu.install(scene)
    local menu = setmetatable({ scene = scene, keepTime = false, name = 'pauseMenu' }, PauseMenu)
    scene.pauseMenu = menu
    return menu
end

-- The ImGui tool bar gets the project's own buttons: back to the scene menu and the pause menu.
function PauseMenu:imguiAttached(host)
    local scene = self.scene
    local manager = scene.manager
    local function click()
        scene.audio:play('assets/audio/effects/click.wav', { group = 'ui', timeScaled = false })
    end
    if manager.homeScene then
        host:addToolbarItem({
            id = 'menu',
            label = 'Menu',
            order = 10,
            onClick = function()
                click()
                host:defer(function()
                    manager:switch(manager.sceneFactory, manager.homeScene)
                end)
            end,
        })
    end
    host:addToolbarItem({
        id = 'pause',
        label = 'Pause',
        order = 20,
        onClick = function()
            click()
            scene.pauseMenu:toggle()
        end,
    })
end

function PauseMenu.attach(scene, keepTime)
    local menu = setmetatable({ scene = scene, keepTime = keepTime == true }, PauseMenu)
    -- Attaching replaces the installed menu as a module.
    local list = scene.moduleList or {}
    scene.moduleList = list
    for index = #list, 1, -1 do
        if list[index] == scene.pauseMenu then
            table.remove(list, index)
        end
    end
    list[#list + 1] = menu
    scene.pauseMenu = menu
    return menu
end

-- Gameplay input (mouse capture, movement) pauses while the menu is open, even with time running.
function PauseMenu:capturesInput()
    return self:isOpen()
end

function PauseMenu:isOpen()
    return self.root ~= nil and self.root.visible
end

function PauseMenu:build()
    local scene = self.scene
    local ui = scene.root:find('World3D/World2D')
    self.root = ui:create('Frame', {
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0, 0, 0 },
        backgroundTransparency = 0.4,
        zIndex = 400,
        visible = false,
    }, require('game.runtime.overlays').layer(scene))
    local panel = ui:create('Frame', {
        position = { 0.5, 0, 0.5, 0 },
        size = { 0, 360, 0, 200 },
        anchorPoint = { 0.5, 0.5 },
        backgroundColor = { 0.035, 0.065, 0.105 },
    }, self.root)
    ui:create('Label', {
        position = { 0, 16, 0, 12 },
        size = { 1, -32, 0, 40 },
        text = 'Paused',
        fontSize = 26,
        align = 'Left',
    }, panel)
    do
        local node = ui:labelButton({
            position = { 0, 12, 0, 62 },
            size = { 1, -24, 0, 48 },
            text = 'Resume',
            fontSize = 19,
            backgroundColor = { 0.1, 0.32, 0.45 },
        }, panel)
        node.press:connect(function()
            self:close()
        end)
    end
    do
        local node = ui:labelButton({
            position = { 0, 12, 0, 122 },
            size = { 1, -24, 0, 48 },
            text = 'Return to menu',
            fontSize = 19,
            backgroundColor = { 0.085, 0.135, 0.19 },
        }, panel)
        node.press:connect(function()
            self.scene.manager:switch(require('game.runtime.menu').new)
        end)
    end
end

function PauseMenu:open()
    if self:isOpen() then
        return
    end
    if not self.root then
        self:build()
    end
    self.root.visible = true
    if not self.keepTime then
        local time = self.scene.manager.time
        self.previousScale = time.scale
        time:setScale(0)
    end
    if self.scene.input then
        self.scene.input:reset()
    end
end

function PauseMenu:close()
    if not self:isOpen() then
        return
    end
    self.root.visible = false
    if self.previousScale then
        self.scene.manager.time:setScale(self.previousScale)
        self.previousScale = nil
    end
end

function PauseMenu:toggle()
    if self:isOpen() then
        self:close()
    else
        self:open()
    end
end

-- Scenes forward Esc here; true when the key was handled.
function PauseMenu:keypressed(key)
    if key == 'escape' then
        self:toggle()
        return true
    end
    return false
end

-- The gamepad Start button opens and closes the menu too.
function PauseMenu:gamepadpressed(_, button)
    if button == 'start' then
        self:toggle()
        return true
    end
    return false
end

-- Leaving the scene never leaves game time frozen.
function PauseMenu:exit()
    self:close()
end

function PauseMenu:release()
    self:close()
end

return PauseMenu
