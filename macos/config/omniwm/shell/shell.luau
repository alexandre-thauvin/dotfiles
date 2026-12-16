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
                backgroundOpacity = 0.8,
                barFill = "background",
                showItemBackgrounds = false,
                reserveLayoutSpace = true,
                -- Default level (popup) sits above notification banners and hides
                -- their close button; floating stays above windows, below banners.
                windowLevel = "floating",
                height = 40,
                yOffset = 0, -- positive moves UP
                inactiveIconOpacity = 0.4,
                accentColor = {
                    alpha = 1,
                    blue = 0.2077363712897823,
                    green = 1,
                    red = 0.05868640154975102,
                },
                textColor = {
                    alpha = 1,
                    blue = 0.9494197964668274,
                    green = 0.5303159952163696,
                    red = 0.33537012338638306,
                },
                hoverPreviewsEnabled = false,
                notificationBadges = "dot",
                showLabels = true,
                showFloatingWindows = true,
                deduplicateAppIcons = false,
                autoHide = false,
                hideInNativeFullscreen = true,
                systemStatsButton = true,
                notificationBadgeRefreshIntervalSeconds = 2,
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
