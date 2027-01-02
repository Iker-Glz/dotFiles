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

-- Chrome's Picture-in-Picture (a video in its own small window): floating and visible on every workspace
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture in picture)$" },
    float = true,
    pin   = true,
    opaque = true,   -- not see-through: it's a video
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
    opaque = true,   -- not see-through, so your app shows its real colours
})

-- look.lua makes every window see-through. kitty is left out because it does it by itself
-- (background_opacity in kitty.conf), and better: only the background, so the text stays sharp.
-- Want another app to be solid? Copy this rule and change the class.
hl.window_rule({
    name   = "kitty-own-transparency",
    match  = { class = "^(kitty)$" },
    opaque = true,
})

-- Photos, videos and satty (where you draw on a screenshot) are solid, so you see their real colours
hl.window_rule({
    name   = "photos-and-videos",
    match  = { class = "^(imv|mpv|com.gabm.satty)$" },
    opaque = true,
})
hl.window_rule({
    name  = "float-satty",
    match = { class = "^(com.gabm.satty)$" },
    float = true,
})

-- The top bar and its menus, the launcher, notifications and the volume pop-up aren't windows but "layers",
-- and they set their own transparency. This blurs the wallpaper behind them, like behind the windows.
hl.layer_rule({
    name         = "blur-layers",
    match        = { namespace = "^(waybar|rofi|swaync-notification-window|swaync-control-center|swayosd)$" },
    blur         = true,
    xray         = true,   -- show the wallpaper, not the windows under them
    ignore_alpha = 0.2,    -- don't blur the empty corners outside their rounded border
})

-- When you choose a region for a screenshot, the shade over the screen goes away at once.
-- If it faded out, it would be in the screenshot
hl.layer_rule({
    name    = "region-without-fade",
    match   = { namespace = "^selection$" },
    no_anim = true,
})
