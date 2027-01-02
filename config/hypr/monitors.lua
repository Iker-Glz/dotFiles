-- Screens. "preferred / auto / auto" works for almost every laptop out of the box.
-- Find your monitor names with:  hyprctl monitors
--
-- Examples:
--   laptop panel at 144 Hz:
--     hl.monitor({ output = "eDP-1", mode = "1920x1080@144", position = "0x0", scale = 1 })
--   external screen to the right:
--     hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto-right", scale = 1 })
--   HiDPI laptop at 160% scaling:
--     hl.monitor({ output = "eDP-1", mode = "2560x1600@165", position = "0x0", scale = 1.6 })

-- The laptop's own screen. Hyprland would choose 1.5 by itself: everything a bit bigger, but less fits
-- (the top bar gets crowded). If the text is too small for you, write 1.5 here
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1.25,
})

-- Fallback rule for any screen without its own rule
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

hl.config({
    xwayland = {
        -- Prevents blurry X11 apps (some Java/WPILib tools, the Android
        -- emulator) when scaling isn't 1
        force_zero_scaling = true,
    },
})
