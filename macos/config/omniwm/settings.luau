--!strict
-- OmniWM settings (migrated from AeroSpace, 2026-12).
-- Only overrides live here; every key left out keeps OmniWM's default.
-- Reference: https://omniwm.app/config/settings-reference/
-- Shortcuts are NOT here: they live in init.luau (ctrl-cmd scheme). The empty
-- `hotkeys` table below clears every default global shortcut (Option+digits,
-- Option+arrows...) which clash with typing on a Swiss keyboard.

local function rgb(hex: number, alpha: number?): { red: number, green: number, blue: number, alpha: number }
    return {
        red = bit32.band(bit32.rshift(hex, 16), 0xff) / 255,
        green = bit32.band(bit32.rshift(hex, 8), 0xff) / 255,
        blue = bit32.band(hex, 0xff) / 255,
        alpha = alpha or 1,
    }
end

-- Workspaces 1-9, all on the main display, all Dwindle (BSP, closest to
-- AeroSpace "tiles"). IDs are stable identities: never change them.
local workspaceIds = {
    "1648B3A5-1D62-403B-B6BA-77F20189545A",
    "3E0685EB-376F-4336-A6FF-005D55349A7E",
    "C387BA6D-E270-4C26-9CFE-F7C687209688",
    "C04308E5-1ECE-4E69-BE49-7229DDAEFA26",
    "6F9D1D2F-B3C6-4ED2-9753-A32C095CE51F",
    "FC80D2AF-3703-4926-933E-13C7B05A1757",
    "914AC5E5-23A2-44B2-8023-DF820A20AE78",
    "4E0959F4-8C3C-41F3-8EA9-416C3FBC1428",
    "CD8414B9-E839-4665-ABE0-85E7C8F71F9A",
}
local workspaces = {}
for i, id in workspaceIds do
    table.insert(workspaces, {
        id = id,
        name = tostring(i),
        layoutType = "dwindle",
        monitorAssignment = { type = "main" },
    })
end

local settings: OmniWMSettings = {
    general = {
        defaultLayoutType = "dwindle",
        -- IPC socket for omniwmctl (scripts, watchers). Same as the
        -- status-menu "Enable IPC" toggle, but versioned here.
        ipcEnabled = true,
    },

    hotkeys = {},

    workspaces = workspaces,

    gaps = {
        size = 10,
        -- Bar floats at y=38..68 (below the notch, reserveLayoutSpace=false
        -- in shell/shell.luau), so top = bar bottom + 12pt gap.
        outer = { top = 80, left = 10, bottom = 10, right = 10 },
    },

    focus = {
        -- AeroSpace on-focus-changed = move-mouse window-lazy-center
        moveMouseToFocusedWindow = true,
    },

    -- Built-in workspace bar (the one from BarutSRB's demo video): a pill of
    -- workspaces with their app icons, drawn over the macOS menu bar just right
    -- of the notch. OmniShell's full bar (clock, battery, media...) replaces
    -- the macOS menu bar, which stays auto-hidden. Replaces SketchyBar.
    workspaceBar = {
        enabled = true,
        position = "overlappingMenuBar",
        notchMode = "rightOfNotch",
        hideEmptyWorkspaces = true,
        hoverPreviewsEnabled = true,
        accentColor = rgb(0x2dff03),
    },

    -- Replaces JankyBorders (was width 7, green 0x2dff03).
    borders = {
        enabled = true,
        width = 4,
        color = rgb(0x2dff03),
        aboveWindows = false,
        gradient = {
            direction = "topLeftToBottomRight",
            enabled = true,
            ["end"] = {
                alpha = 1,
                blue = 0,
                green = 0,
                red = 1,
            },
            start = {
                alpha = 1,
                blue = 0,
                green = 0.9807681441307068,
                red = 0,
            },
        },
        inactiveWindowDimming = {
            enabled = false,
        },
        glow = {
            enabled = false,
            opacity = 0.6,
            radius = 8,
        },
    },

    -- on-window-detected rules from aerospace.toml.
    appRules = {
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0001", bundleId = "com.google.android.studio", assignToWorkspace = "1" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0002", bundleId = "com.brave.Browser", assignToWorkspace = "2" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0003", bundleId = "com.microsoft.VSCode", assignToWorkspace = "2" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0004", bundleId = "net.kovidgoyal.kitty", assignToWorkspace = "2" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0016", bundleId = "com.vivaldi.Vivaldi", assignToWorkspace = "2" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0017", bundleId = "com.stablyai.orca", assignToWorkspace = "2" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0005", bundleId = "com.microsoft.teams2", assignToWorkspace = "3" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0006", bundleId = "com.apple.Notes", assignToWorkspace = "3" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0007", bundleId = "ru.keepcoder.Telegram", assignToWorkspace = "3" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0008", bundleId = "com.anthropic.claudefordesktop", assignToWorkspace = "3" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0009", bundleId = "org.whispersystems.signal-desktop", assignToWorkspace = "3" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0010", bundleId = "com.microsoft.Outlook", assignToWorkspace = "4" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0011", bundleId = "com.readdle.smartemail-Mac", assignToWorkspace = "4" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0012", bundleId = "com.readdle.SparkDesktop.appstore", assignToWorkspace = "4" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0013", bundleId = "com.spotify.client", assignToWorkspace = "4" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0014", bundleId = "com.axosoft.gitkraken", assignToWorkspace = "5" },
        { id = "0B1D7C4E-6A11-4C38-9E0A-0D5A4F7E0015", bundleId = "com.todoist.mac.Todoist", assignToWorkspace = "6" },
    },
    island = {
        enabled = false,
    },
    statusBar = {
        showLayout = false,
        showWorkspaceName = false,
    },
}

return settings
