-- Look & feel — Catppuccin Mocha colours
-- All options: https://wiki.hypr.land/configuring/core/config-options/

hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(89b4faff)", "rgba(cba6f7ff)" }, angle = 45 },
            inactive_border = "rgba(45475aff)",
        },

        resize_on_border = true,   -- drag window edges to resize, like Windows
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- See-through windows: 1.0 = solid, lower = you see more of the wallpaper.
        -- Hyprland does this itself, so it works for every app (VS Code, AdvantageScope,
        -- Firefox...). Fullscreen windows stay solid. For the exceptions, see rules.lua
        active_opacity   = 0.85,   -- the window you're using
        inactive_opacity = 0.78,   -- the other ones

        shadow = {
            enabled      = true,
            range        = 6,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        -- Blur looks nice but costs battery on a laptop. Set enabled = false to save power.
        blur = {
            enabled  = true,
            size     = 4,
            passes   = 2,
            vibrancy = 0.1696,
            popups   = true,   -- right-click menus too, so the text behind doesn't mix with theirs
            xray     = true,   -- floating windows show the wallpaper, not the windows under them
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,   -- needed for Super+J (toggle split)
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,      -- hyprpaper draws the wallpaper
        disable_hyprland_logo   = true,
        -- Opening a GUI app from kitty "swallows" the terminal (the app takes its place)
        enable_swallow = true,
        swallow_regex  = "^(kitty)$",
    },
})

-- Animation curves (same as Hyprland's defaults)
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},  {0.32, 1} } })
hl.curve("linear",       { type = "bezier", points = { {0, 0},     {1, 1}    } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0},  {0.1, 1}  } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
