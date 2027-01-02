-- Programs started once when you log in to Hyprland

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")                                  -- top bar
    hl.exec_cmd("swaync")                                  -- notifications, and the panel that keeps them (Super+N)
    hl.exec_cmd("swayosd-server")                          -- shows the volume and brightness when you change them
    hl.exec_cmd("hyprpaper")                               -- wallpaper
    hl.exec_cmd("hyprsunset")                              -- night light, from 21:00 to 5:00 (see hyprsunset.conf)
    hl.exec_cmd("hypridle")                                -- auto lock / sleep
    hl.exec_cmd("nm-applet --indicator")                   -- asks for Wi-Fi passwords, tells you when you connect
    hl.exec_cmd("blueman-applet")                          -- Bluetooth pairing (to open it: Alt+Space, "Bluetooth")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")  -- password popups for admin apps
    -- Password keyring: VS Code, GitHub sign-in and browsers store logins here.
    -- The login screen (SDDM) unlocks it with your password; this makes sure it's running.
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    -- Clipboard history (Super+V)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
