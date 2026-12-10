-- Per-app window rules
-- Find an app's class/title with:  hyprctl clients
-- Docs: https://wiki.hypr.land/configuring/core/rules/window-rules/

-- Ignore "maximize" requests from apps (they'd break tiling)
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Small settings windows float instead of taking half the screen
local floaters = {
    "^(org.pulseaudio.pavucontrol)$",   -- volume mixer
    "^(blueman-manager)$",              -- Bluetooth
    "^(nm-connection-editor)$",         -- Wi-Fi settings
    "^(org.gnome.seahorse.Application)$", -- saved passwords (keyring)
}
for i, class in ipairs(floaters) do
    hl.window_rule({ name = "float-" .. i, match = { class = class }, float = true })
end

-- Firefox Picture-in-Picture: floating and visible on every workspace
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
})

-- Android Studio (and other JetBrains IDEs): stop tooltips / completion
-- popups (windows titled "win0", "win1"...) from stealing keyboard focus
hl.window_rule({
    name  = "jetbrains-popups",
    match = { class = "^(jetbrains-.*)$", title = "^(win[0-9]+)$", float = true },
    no_initial_focus = true,
})

-- Android emulator: keep its phone-shaped window floating instead of stretched
hl.window_rule({
    name  = "android-emulator",
    match = { class = "^(Emulator)$" },
    float = true,
})
