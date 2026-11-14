# dotFiles

My Arch Linux + Hyprland setup, built to code FRC robots with WPILib.

Theme: **Catppuccin Mocha** everywhere (Hyprland borders, kitty, rofi, waybar, mako, hyprlock).

## What's in here

| Folder | What it is |
|---|---|
| `config/hypr/` | Hyprland (window manager), hyprlock (lock screen), hypridle (auto-sleep), hyprpaper (wallpaper) |
| `config/kitty/` | kitty terminal |
| `config/rofi/` | **Alt+Space** launcher (PowerToys Run replacement) |
| `config/waybar/` | Top bar (workspaces, clock, Wi-Fi, battery...) |
| `config/mako/` | Notification popups |
| `packages/` | Lists of packages to install (`pacman.txt` official, `aur.txt` AUR) |
| `bin/` | My own scripts (get linked into `~/.local/bin`) |
| `wallpapers/` | Put a `wallpaper.jpg` here |
| `docs/` | Notes: dual-boot checklist, FRC/WPILib on Linux |

## Install (on Arch)

```bash
git clone https://github.com/Iker-Glz/dotFiles.git ~/dotFiles
cd ~/dotFiles
./install.sh --dry-run     # preview, changes nothing
./install.sh --packages    # install packages + link configs
```

`install.sh` **symlinks** each `config/*` folder into `~/.config/`, so editing
`~/.config/kitty/kitty.conf` is really editing this repo → just `git commit` and push.
Anything already in `~/.config` is moved to `backup/` (git-ignored), never deleted.

## Keybinds (Windows-like)

`SUPER` = Windows key.

| Keys | Action | Windows equivalent |
|---|---|---|
| `Alt + Space` / `Super + Space` | App search (rofi) | PowerToys Run |
| `Super + V` | Clipboard history | same |
| `Super + Shift + S` | Screenshot region → clipboard | Snipping Tool |
| `Print` | Full screenshot → `~/Pictures/Screenshots` | same |
| `Super + E` | File manager (Thunar) | Explorer |
| `Super + L` | Lock | same |
| `Super + .` | Emoji picker | same |
| `Alt + F4` / `Super + Q` | Close window | same |
| `Alt + Tab` | Next window | same |
| `Ctrl + Shift + Esc` | btop (task manager) | Task Manager |
| `Ctrl + Super + ←/→` | Previous / next workspace | Virtual desktops |
| `Super + 1..0` | Go to workspace N | Taskbar app N |
| `Super + Shift + 1..0` | Move window to workspace N | |
| `Super + Enter` / `Ctrl + Alt + T` | Terminal (kitty) | |
| `Super + B` / `Super + C` | Browser / VS Code | |
| `Alt + =` | Calculator in rofi | |
| `Super + arrows` | Move focus | |
| `Super + Shift + arrows` | Move window | Snap |
| `Super + Alt + arrows` | Resize window | |
| `Super + F` / `Super + Shift + F` | Maximize / fullscreen | |
| `Super + T` | Toggle floating | |
| `` Super + ` `` | Scratchpad (pop-up hidden workspace) | |
| `Super + Shift + M` | Log out of Hyprland | |
| 3-finger swipe | Switch workspace | same |

## TODO before / after installing

- [ ] Set keyboard layout in `config/hypr/hyprland.conf` (`kb_layout`)
- [ ] Set monitor resolution / refresh rate in `config/hypr/monitors.conf` (`hyprctl monitors`)
- [ ] Add `wallpapers/wallpaper.jpg`
- [ ] Read `docs/dual-boot-checklist.md` **before** touching partitions
- [ ] Read `docs/frc-wpilib.md`

## Inspiration

Ideas borrowed from:
- [MaCaDo1136/PersonalDotfiles](https://github.com/MaCaDo1136/PersonalDotfiles) — package lists + setup scripts, hyprlock/hypridle, animations
- [SolDoesTech/hyprland](https://github.com/SolDoesTech/hyprland) — kitty + Catppuccin Mocha, simple waybar layout
- [hisuic/dotfiles](https://github.com/hisuic/dotfiles) — cliphist clipboard, kitty cursor trail, swallow, rofi

## Editing from Windows

This repo has a `.gitattributes` that forces **LF** line endings, so you can
edit it in VS Code on Windows without breaking scripts on Linux.
