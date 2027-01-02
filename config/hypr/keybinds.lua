-- ┌──────────────────────────────────────────────────────────────────┐
-- │ Keybinds — chosen to feel like Windows where possible            │
-- │ SUPER = the Windows key.  See them all with:  hyprctl binds      │
-- │ Docs: https://wiki.hypr.land/configuring/core/binds/             │
-- └──────────────────────────────────────────────────────────────────┘
local apps    = require("programs")
local mainMod = "SUPER"

local function run(cmd) return hl.dsp.exec_cmd(cmd) end

-- ── The ones you already know from Windows ──────────────────────────
hl.bind("ALT + SPACE",           run(apps.menu),       { description = "App search (PowerToys Run)" })
hl.bind(mainMod .. " + SPACE",   run(apps.menu),       { description = "App search" })
hl.bind("ALT + F4",              hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + E",       run(apps.fileManager), { description = "File manager (Explorer)" })
hl.bind(mainMod .. " + L",       run("loginctl lock-session"), { description = "Lock screen" })
hl.bind(mainMod .. " + V",       run("cliphist list | rofi -dmenu -p Clipboard | cliphist decode | wl-copy"),
                                 { description = "Clipboard history" })
hl.bind(mainMod .. " + N",       run("swaync-client -t -sw"), { description = "Notifications" })
hl.bind(mainMod .. " + SHIFT + S", run("~/.local/bin/snip photo"),
                                 { description = "Snip a region to the clipboard (click the notification to draw on it)" })
hl.bind(mainMod .. " + SHIFT + R", run("~/.local/bin/snip video"),
                                 { description = "Record a region of the screen (press again to stop)" })
hl.bind("Print",                 run("hyprshot -m output"), { description = "Full screenshot to ~/Pictures/Screenshots" })
hl.bind(mainMod .. " + period",  run("rofi -modi emoji -show emoji"), { description = "Emoji picker" })
hl.bind("CTRL + SHIFT + Escape", run(apps.terminal .. " -e btop"),    { description = "Task manager (btop)" })

-- ── Launch apps ─────────────────────────────────────────────────────
hl.bind(mainMod .. " + Return",    run(apps.terminal),   { description = "Terminal" })
hl.bind("CTRL + ALT + G",          run(apps.terminal),   { description = "Terminal (same as Git Bash on Windows)" })
hl.bind("CTRL + ALT + T",          run(apps.terminal),   { description = "Terminal" })
hl.bind(mainMod .. " + SHIFT + E", run(apps.terminalFM), { description = "yazi (terminal file manager)" })
hl.bind(mainMod .. " + B",         run(apps.browser),    { description = "Browser" })
hl.bind(mainMod .. " + C",         run(apps.editor),     { description = "VS Code" })
hl.bind("ALT + equal",             run("rofi -show calc -modi calc -no-show-match -no-sort"),
                                   { description = "Calculator" })

-- ── Window management ───────────────────────────────────────────────
hl.bind(mainMod .. " + Q",         hl.dsp.window.close(),                           { description = "Close window" })
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximize (keeps the bar)" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Real fullscreen" })
hl.bind(mainMod .. " + T",         hl.dsp.window.float({ action = "toggle" }),       { description = "Toggle floating" })
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo(),                          { description = "Pseudo-tile" })
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"),                    { description = "Toggle split direction" })
hl.bind(mainMod .. " + SHIFT + M",
    run("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
    { description = "Log out of Hyprland" })

-- Scratchpad: a hidden workspace that pops over everything (great for a
-- terminal running robot logs / ./gradlew while you code)
hl.bind(mainMod .. " + grave",         hl.dsp.workspace.toggle_special("scratch"),          { description = "Show/hide scratchpad" })
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratch" }), { description = "Send window to scratchpad" })

-- Alt+Tab: next window, brought to the front
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { description = "Next window" })

local directions = { left = "left", right = "right", up = "up", down = "down" }
local resizeStep = {
    left  = { x = -40, y = 0 },
    right = { x = 40,  y = 0 },
    up    = { x = 0,   y = -40 },
    down  = { x = 0,   y = 40 },
}

for key, dir in pairs(directions) do
    -- Super + arrows: move focus
    hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ direction = dir }))
    -- Super + Shift + arrows: move the window (like Windows snap)
    hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ direction = dir }))
    -- Super + Alt + arrows: resize (hold to keep resizing)
    hl.bind(mainMod .. " + ALT + " .. key,
        hl.dsp.window.resize({ x = resizeStep[key].x, y = resizeStep[key].y, relative = true }),
        { repeating = true })
end

-- Mouse: Super + left-drag moves, Super + right-drag resizes
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── Workspaces (Super+1..0 like the taskbar shortcuts) ──────────────
for i = 1, 10 do
    local key = i % 10   -- workspace 10 is on the 0 key
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Ctrl+Super+Left/Right = previous/next workspace (same as Windows virtual desktops)
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

-- ── Laptop function keys (also work on the lock screen) ─────────────
-- SwayOSD changes the volume or the brightness and shows it on the screen. If it isn't running,
-- what's after the || changes it anyway, without showing it
local function osd(option, backup) return run("swayosd-client " .. option .. " || " .. backup) end

hl.bind("XF86AudioRaiseVolume",  osd("--output-volume raise",       "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  osd("--output-volume lower",       "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         osd("--output-volume mute-toggle", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      osd("--input-volume mute-toggle",  "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   osd("--brightness raise",          "brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", osd("--brightness lower",          "brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioNext",  run("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  run("playerctl previous"),   { locked = true })
hl.bind("XF86AudioPlay",  run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })

-- Closing the lid locks automatically (logind + hypridle handle it), no bind needed.
