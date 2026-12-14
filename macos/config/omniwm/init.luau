--!strict
-- OmniWM shortcuts (port of aerospace.toml [mode.main.binding] / [mode.service.binding]).
-- Everything is on ctrl-cmd, like before. settings.luau clears all default
-- shortcuts, so these are the only global bindings.
-- Reference: https://omniwm.app/config/init-luau/

local wm = omniwm
local mod = "Control+Command+"
local shiftMod = "Control+Command+Shift+"

local function bind(chord: string, action, label: string?)
    wm.keymap.set(chord, action, label and { label = label } or nil)
end

-- Layout (AeroSpace tiles/accordion -> Dwindle split toggles)
bind(mod .. "Slash", wm.cmd.toggleSplit(), "Toggle split orientation")
bind(mod .. "Comma", wm.cmd.swapSplit(), "Swap split")

-- Focus / move
for _, dir in { "Left", "Down", "Up", "Right" } do
    local d = string.lower(dir)
    bind(mod .. dir .. " Arrow", wm.cmd.focus(d :: any))
    bind(shiftMod .. dir .. " Arrow", wm.cmd.move(d :: any))
end

-- Resize (AeroSpace resize smart -50 / +50)
bind(mod .. "Minus", wm.cmd.resizeFocused("shrink"))
bind(mod .. "Equal", wm.cmd.resizeFocused("grow"))

-- Workspaces: ctrl-cmd-N switches, ctrl-cmd-shift-N moves the window and follows it.
for n = 1, 9 do
    bind(mod .. tostring(n), wm.cmd.switchWorkspace(n))
    wm.keymap.set(shiftMod .. tostring(n), function()
        wm.dispatch(wm.cmd.moveToWorkspace(n))
        wm.dispatch(wm.cmd.switchWorkspace(n))
    end, { label = "Move window to " .. n .. " and follow" })
end
bind(mod .. "Tab", wm.cmd.switchWorkspace("back-and-forth"))

bind(shiftMod .. "F", wm.cmd.toggleFullscreen())

-- App launchers
bind(mod .. "T", wm.act.openApp("net.kovidgoyal.kitty"), "kitty")
bind(mod .. "B", wm.act.openApp("com.brave.Browser"), "Brave")
bind(mod .. "M", wm.act.openApp("com.spotify.client"), "Spotify")

-- Service mode (ctrl-cmd-shift-; then one key; Escape leaves)
local service = wm.keymap.mode("service", { oneShot = true })
bind(shiftMod .. "Semicolon", service, "Service mode")
wm.keymap.set("R", wm.cmd.balanceSizes(), { mode = "service", label = "Balance sizes" })
wm.keymap.set("F", wm.cmd.toggleFocusedWindowFloating(), { mode = "service", label = "Float / tile" })
wm.keymap.set("Backspace", function(ctx: ConfigContext)
    local focused = ctx.focusTarget
    local windows = ctx.workspaceWindows
    if not focused or not windows then
        return
    end
    for _, w in windows do
        if w.id ~= focused.id then
            wm.dispatch("window", "close", w.id)
        end
    end
end, { mode = "service", label = "Close all but current", reads = { "focusTarget", "workspaceWindows" } })
-- AeroSpace join-with -> Dwindle preselect: the next window opens on that side.
-- Same chords as AeroSpace's join-with (ctrl-cmd-shift-h/j/k/l).
for key, dir in { H = "left", J = "down", K = "up", L = "right" } do
    wm.keymap.set(shiftMod .. key, wm.cmd.preselect(dir :: any), { mode = "service", label = "Preselect " .. dir })
end
-- No reload binding: OmniWM reloads settings.luau / init.luau on save.
