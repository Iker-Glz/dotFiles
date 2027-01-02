-- ┌──────────────────────────────────────────────────────────────────┐
-- │ Hyprland main config (Lua — Hyprland 0.57+)                      │
-- │ Wiki: https://wiki.hypr.land/configuring/                        │
-- │ After editing, check for mistakes with:  hyprctl configerrors    │
-- └──────────────────────────────────────────────────────────────────┘
--
-- Hyprland reloads automatically when you save any of these files.
--
-- Split into small files so it stays readable:
--   programs.lua  -> which terminal / browser / launcher to use
--   monitors.lua  -> screens / resolution / scaling
--   look.lua      -> colours, gaps, blur, animations
--   input.lua     -> keyboard layout, touchpad, gestures
--   autostart.lua -> programs started at login
--   desktop.lua   -> the home button in the top bar (hides every window)
--   keybinds.lua  -> every shortcut (Windows-like where possible)
--   rules.lua     -> per-app rules (floating dialogs, Android Studio fixes...)
--
-- Each require() runs on its own: a mistake in one file doesn't stop the others.

-- ── Environment ─────────────────────────────────────────────────────
-- The mouse cursor. Hyprland tells GTK apps to use it too. For a black one: Bibata-Modern-Classic
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots")
-- Java/Swing apps (WPILib tools, Android Studio...) show blank grey windows
-- on tiling compositors without this:
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
-- Electron apps (VS Code, Discord...) run natively on Wayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

require("monitors")
require("look")
require("input")
require("autostart")
require("desktop")
require("keybinds")
require("rules")
