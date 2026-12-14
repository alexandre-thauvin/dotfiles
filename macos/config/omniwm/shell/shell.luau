-- OmniShell user settings (the bar). Overrides on top of the managed
-- default/ profile, which OmniWM rewrites on each update (gitignored).
-- Settings > Styles & Widgets edits land here too.
return {
    profile = "default",
    profiles = {
        default = {
            workspaceBar = {
                -- Floating island (as in the OmniWM demo): one compact dark
                -- capsule, centered, detached below the notch/menu-bar zone.
                -- Rounded corners come from the native material, so keep
                -- solidBlackBackground off (it draws a square slab) and get
                -- the dark tone from barFill instead.
                position = "belowMenuBar",
                notchMode = "off",
                fullWidth = false,
                transparentBackground = false,
                solidBlackBackground = false,
                backgroundOpacity = 0.9,
                barFill = "background",
                showItemBackgrounds = false,
                reserveLayoutSpace = false,
                -- Default level (popup) sits above notification banners and hides
                -- their close button; floating stays above windows, below banners.
                windowLevel = "floating",
                height = 30,
                yOffset = -6, -- positive moves UP
            },
            widgets = {
                workspaces = { indicator = "pills" },
            },
            center = {
                "active-window",
            },
            leading = {
                "app-menu",
                "apple-menu",
                "omniwm",
                "workspaces",
                "scratchpads",
            },
            trailing = {
                "media",
                "notifications",
                "volume",
                "wifi",
                "battery-details",
                "control-center",
                "system-stats",
                "clock",
            },
        },
    },
}
