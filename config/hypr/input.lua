-- Keyboard, mouse, touchpad and gestures

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_options = "",
        -- Want a second layout later? e.g.  kb_layout = "us,latam"
        -- and  kb_options = "grp:alt_shift_toggle"  (Alt+Shift switches, like Windows)

        follow_mouse = 1,
        sensitivity  = 0,   -- -1.0 to 1.0, 0 = no change

        touchpad = {
            natural_scroll       = true,   -- same direction as Windows precision touchpads
            disable_while_typing = true,
            scroll_factor        = 0.5,
            -- tap-to-click is already on by default
        },
    },
})

-- 3-finger swipe left/right switches workspace (like Windows virtual desktops)
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
