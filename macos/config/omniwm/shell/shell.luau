-- OmniShell user settings (the bar). Overrides on top of the managed
-- default/ profile, which OmniWM rewrites on each update (gitignored).
-- Settings > Styles & Widgets edits land here too.
return {
    profile = "default",
    profiles = {
        default = {
            workspaceBar = {
                -- Floating look (as in the OmniWM demo): no bar strip, each
                -- widget draws its own rounded capsule over the wallpaper,
                -- slightly detached from the top edge.
                transparentBackground = true,
                showItemBackgrounds = true,
                height = 30,
                yOffset = -8, -- positive moves UP; -8 = gap under the screen top
            },
            widgets = {
                workspaces = { indicator = "pills" },
            },
        },
    },
}
