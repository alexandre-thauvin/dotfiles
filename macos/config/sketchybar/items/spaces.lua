local colors = require("colors")
local app_icons = require("helpers.app_icons")

-- AeroSpace is queried through its CLI with sbar.exec, which is async: the
-- command runs off the Lua event thread and the callback fires when it is done.
--
-- This replaces a hand-rolled Unix-socket client that ran blocking reads on
-- the event thread (no timeout, fixed buffers, a dead socket after sleep).
-- Any stall there froze every item at once -- clock included -- and writing to
-- a dead socket raised SIGPIPE, which killed the Lua process without a trace.
-- With the CLI there is no connection state to lose, and a slow AeroSpace can
-- only delay the spaces, never the rest of the bar.

local spaces = {}

-- One round-trip: the four queries are bundled into a single JSON object.
local QUERY = [[printf '{"workspaces":%s,"windows":%s,"focused":"%s","visible":%s}' ]]
  .. [["$(aerospace list-workspaces --all --json --format '%{workspace}%{monitor-appkit-nsscreen-screens-id}')" ]]
  .. [["$(aerospace list-windows --all --json --format '%{app-name}%{workspace}')" ]]
  .. [["$(aerospace list-workspaces --focused)" ]]
  .. [["$(aerospace list-workspaces --monitor all --visible --json)"]]

local function create_workspace(workspace_name)
  local space = sbar.add("space", workspace_name, {
    position = "left",
    background = { color = colors.bg1, corner_radius = 6 },
    icon = {
      string = workspace_name,
      padding_left = 10,
      padding_right = 10,
      color = colors.blue,
      highlight_color = colors.green,
    },
    padding_right = 2,
    padding_left = 2,
    label = {
      string = "<>",
      padding_right = 20,
      color = colors.blue,
      highlight_color = colors.green,
      font = "sketchybar-app-font:Regular:16.0",
      y_offset = -1,
      drawing = true,
    },
    display = 1,
    drawing = false,
  })
  space:subscribe("mouse.clicked", function()
    sbar.exec("aerospace workspace " .. workspace_name)
  end)
  spaces[workspace_name] = space
end

local function render(state)
  local monitors = {}
  for _, entry in ipairs(state.workspaces or {}) do
    monitors[entry.workspace] = math.floor(entry["monitor-appkit-nsscreen-screens-id"])
  end

  local icons_by_workspace = {}
  for _, window in ipairs(state.windows or {}) do
    local ws = window.workspace
    local icon = app_icons[window["app-name"]] or app_icons["Default"]
    icons_by_workspace[ws] = (icons_by_workspace[ws] or "") .. icon
  end

  local visible = {}
  for _, entry in ipairs(state.visible or {}) do visible[entry.workspace] = true end

  for workspace_name, space in pairs(spaces) do
    if not monitors[workspace_name] then
      space:set({ drawing = false })
    else
      local is_visible = visible[workspace_name] == true
      local is_focused = workspace_name == state.focused
      local icon_line = icons_by_workspace[workspace_name]
      local fg_color = (is_visible and is_focused) and colors.green or colors.magenta

      space:set({
        icon = { highlight = is_visible, highlight_color = fg_color },
        label = {
          string = icon_line or " —",
          highlight = is_visible,
          highlight_color = fg_color,
        },
        background = { color = colors.transparent },
        drawing = (icon_line ~= nil) or is_visible,
        display = monitors[workspace_name],
      })
    end
  end
end

-- Events arrive in bursts (workspace change + front app switch). Each refresh
-- gets a sequence number and only the newest answer is rendered, so a slow
-- reply can never overwrite a newer one.
local latest = 0
local function update_workspaces()
  latest = latest + 1
  local seq = latest
  sbar.exec(QUERY, function(state)
    if seq ~= latest then return end
    if type(state) ~= "table" then
      print("spaces: unexpected aerospace reply: " .. tostring(state))
      return
    end
    render(state)
  end)
end

-- REVISIT: Creating empty workspaces up front instead of on the fly because
-- the Lua API doesn't yet support moving spaces.
-- See https://github.com/FelixKratz/SbarLua/issues/11.
for i = 1, 10 do create_workspace(tostring(i)) end

-- Fired by aerospace.toml's exec-on-workspace-change. Custom events must be
-- declared before anything can subscribe to them.
sbar.add("event", "aerospace_workspace_change")
sbar.add("event", "refresh_workspaces")

local observer = sbar.add("item", { drawing = false, updates = true })
observer:subscribe({
  "aerospace_workspace_change",
  "refresh_workspaces",
  "front_app_switched",
  "space_windows_change",
  "system_woke",
}, update_workspaces)

update_workspaces()
