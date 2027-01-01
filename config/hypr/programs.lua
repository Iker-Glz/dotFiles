-- Default programs. Change one here and every keybind that uses it follows.
return {
    terminal    = "kitty",
    fileManager = "thunar",          -- Super+E (like File Explorer)
    terminalFM  = "kitty -e yazi",   -- Super+Shift+E (file manager inside the terminal)
    browser     = "google-chrome-stable",
    editor      = "code",            -- VS Code (WPILib also installs its own copy)
    -- Alt+Space launcher. Pressing the shortcut again closes it.
    menu        = "pkill -x rofi || rofi -show drun",
}
