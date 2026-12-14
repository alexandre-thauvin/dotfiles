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
                position = "belowMenuBar",
                notchMode = "off",
                fullWidth = false,
                transparentBackground = false,
                solidBlackBackground = true,
                showItemBackgrounds = false,
                reserveLayoutSpace = false,
                height = 30,
                yOffset = -6, -- positive moves UP
            },
            widgets = {
                workspaces = { indicator = "pills" },
            },
        },
    },
}
