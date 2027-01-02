# dotFiles

My Arch Linux + Hyprland setup, built to code FRC robots with WPILib 2027 (and Android apps on the side).

Theme: **Catppuccin Mocha** everywhere: boot menu, login screen, Hyprland borders, top bar, launcher, notifications, lock screen, kitty
and what runs inside it (prompt, fastfetch, Neovim, btop, fzf, bat, git diffs, cava), VS Code. GTK apps, like Thunar, are dark grey.

## What's in here

| Path | What it is |
|---|---|
| `config/hypr/` | Hyprland window manager (**Lua config**, Hyprland 0.57+), hyprlock (lock screen), hypridle (auto-sleep), hyprpaper (wallpaper), hyprsunset (night light) |
| `config/kitty/` | kitty terminal |
| `config/fastfetch/` | The coloured system info a new kitty window shows (`small.jsonc` in small windows) |
| `config/rofi/` | **Alt+Space** launcher (PowerToys Run replacement) |
| `config/waybar/` | [Top bar](#top-bar): home button, apps, music, clock, Wi-Fi, battery... |
| `config/swaync/` | Notifications, and the panel that keeps them (`Super + N`) |
| `config/swayosd/` | The pop-up with the volume or brightness when you change it |
| `config/satty/` | satty, where you draw on a screenshot |
| `config/cava/` | Bars that move with the music, in the top bar and in the terminal |
| `config/btop/`, `config/bat/` | The colours of btop (task manager) and bat (shows files with colours) |
| `config/yazi/` | yazi, a file manager inside the terminal |
| `config/nvim/` | Neovim, a code editor inside the terminal (starter config: mouse, clipboard, `Ctrl+S` saves) |
| `config/git/` | Git settings + **delta** for readable diffs |
| `config/starship.toml` | The terminal prompt (shows git branch, Java/Gradle in robot projects) |
| `config/claude-desktop-flags.conf` | Options for the Claude app (makes it remember your sign-in) |
| `config/electron-flags.conf` | Options for Obsidian (lets it use the keyring) |
| `config/spotify-launcher.conf` | Options for Spotify (makes it run natively on Wayland) |
| `home/.zshrc` | zsh shell: autosuggestions, syntax highlighting, Windows-like keys, FRC helpers, and what a new kitty window runs |
| `packages/` | Packages to install (`pacman.txt` official, `aur.txt` AUR) |
| `bin/` | My scripts (linked into `~/.local/bin`) |
| `wallpapers/` | `spiderman_wp.png` (desktop) and `black_wp.png` (lock screen) |
| `docs/` | Dual-boot checklist, FRC/WPILib + Android on Linux, virtual machines |

### Hyprland config files (`config/hypr/`)

Hyprland 0.57 only reads **`hyprland.lua`** (the old `hyprland.conf` format is gone).
It's split into small files: `programs.lua` (default apps), `monitors.lua`, `look.lua`,
`input.lua`, `autostart.lua`, `desktop.lua` (the home button), `keybinds.lua`, `rules.lua`. Saving any of them reloads Hyprland.
hyprlock, hypridle, hyprpaper and hyprsunset still use their `.conf` files.

**Size of everything:** the laptop's screen is at 1.25x, in `monitors.lua`. 1.5 is bigger, but the top bar gets crowded.

**Night light:** the screen gets warmer by itself from 21:00 to 5:00. The times and the colour are in `hyprsunset.conf`.

### Top bar

| Left (pink) | What a click does |
|---|---|
| Home | Hides every window. Click it again and they come back as they were |
| Name of the active window | |
| `>_` / `</>` / Chrome | Always there. Goes to kitty / VS Code / Chrome, or opens it if it's closed. Click again for its next window, middle button for a new one |
| The other open apps | One symbol for each window. Goes to it |
| Song and ⏮ ⏯ ⏭ (purple) | Controls what's playing. Hidden when there's nothing |
| Bars that move with the music (purple) | Opens them big (cava). Hidden when nothing sounds |

| Right (blue) | What a click does |
|---|---|
| Red dot | Stops recording the screen. Only there while you record |
| Wi-Fi | Menu: choose a network, look for more, turn Wi-Fi off, settings |
| Volume | Opens the mixer (scroll on it to change the volume) |
| Use of the processor (chip), RAM (stick) and graphics (card with two fans) | Opens btop, the task manager |
| Processor temperature, battery | |
| Power | Menu: lock, sleep, log out, restart, shut down |

The app you're using is a pink square. WPILib's VS Code and the normal one share the `</>` button, because Hyprland sees them as the
same app. If neither is open, a click opens WPILib's. The middle button always opens WPILib's.

An app without its own symbol shows an empty window. To give it one, add it to the list in `wlr/taskbar`, in `config/waybar/config.jsonc`.

The date and time are in the middle, in purple. A click opens the notifications, like in Windows.

The buttons are in `config/waybar/config.jsonc`, the colours in `config/waybar/style.css`, the drawings of the chip, RAM and graphics card
in `config/waybar/icons/`, the two menus in `bin/bar-menu`, the graphics use in `bin/bar-gpu`, the music bars in `bin/bar-cava`
(how many and how fast: `config/cava/waybar.conf`) and what the three fixed apps do in `bin/bar-app`.

The graphics number is how much of the time they were awake, because Intel only gives the exact use to root. It can read a bit
higher than the real one. With an NVIDIA card it doesn't show.

**Home doesn't really minimize**, because Hyprland can't: it takes you to an empty workspace. If you open something there,
your other windows are still in theirs (`Super + 1..0`, or swipe with 3 fingers).

### See-through windows and wallpapers

You can see the wallpaper through every app. To change how much (1 = solid, lower = more wallpaper):

| What | Where |
|---|---|
| All apps: VS Code, AdvantageScope, Chrome, Spotify... | `active_opacity` and `inactive_opacity` in `config/hypr/look.lua` |
| kitty and what runs inside it (yazi, Neovim, btop...) | `background_opacity` in `config/kitty/kitty.conf` |
| Top bar and its menus, launcher, notifications, volume pop-up | The background colour in `config/waybar/style.css`, `config/rofi/catppuccin.rasi`, `config/swaync/style.css` and `config/swayosd/style.css` |

Fullscreen windows stay solid (except kitty), and so do photos and videos. To keep an app solid too, give it a rule with `opaque = true` in `config/hypr/rules.lua`.

**To change a wallpaper**, put the image in `wallpapers/`, run `./install.sh` and write its name in
`config/hypr/hyprpaper.conf` (desktop, shows the next time you log in) or `config/hypr/hyprlock.conf` (lock screen).

## Install (on Arch)

```bash
sudo pacman -S --needed git         # to download this repo
git clone https://github.com/Iker-Glz/dotFiles.git ~/dotFiles
cd ~/dotFiles
./install.sh --dry-run --packages   # preview, changes nothing
./install.sh --packages             # install everything + link configs
```

`./install.sh --packages`:
1. installs everything in `packages/` (plus the **AUR helper yay**), and **video drivers for your GPU** (Intel/AMD detected automatically; NVIDIA gets a warning with the setup guide)
2. enables Wi-Fi, Bluetooth, the login screen (with the Catppuccin look), virtual machines (libvirt) and finding the robot by name (`robot.local`)
3. adds you to the `kvm` + `libvirt` groups (Android emulator, VMs) and sets up podman for distrobox
4. makes **zsh** your shell
5. if your disk is **btrfs**: sets up **snapper** (a snapshot before/after every update) and keeps VM disks out of the snapshots
6. with **GRUB**: shows **Windows** in the boot menu (os-prober), adds an entry for each snapshot and gives the menu the Catppuccin look
7. links the configs and wallpapers (below), sets Chrome / Thunar / imv (photos) / mpv (videos) as default apps, makes GTK apps dark, applies the VS Code keyring fix and its Catppuccin colours, sets btop's colours and creates `~/XD` for your projects

Plain `./install.sh` only does step 7. It **symlinks** `config/*` into `~/.config/`, `home/*` into `~` and
`wallpapers/*` into `~/Pictures/Wallpapers/`, so editing `~/.config/kitty/kitty.conf` is really editing this repo → just `git commit` and push.
Anything already there is moved to `backup/` (git-ignored), never deleted. Running it again is safe.

**Reboot after the first install** (new groups and the shell change apply after a reboot).

Then get the robot software (WPILib, FIRST Driver Station, Choreo and WPI Emulator), which isn't in the package lists:

```bash
frc-install
```

## Keybinds (Windows-like)

`SUPER` = Windows key. See all of them on the system with `hyprctl binds`.

| Keys | Action | Windows equivalent |
|---|---|---|
| `Alt + Space` / `Super + Space` | App search (rofi), press again to close | PowerToys Run |
| `Super + V` | Clipboard history | same |
| `Super + N` | Notifications | same |
| `Super + Shift + S` | Screenshot region → clipboard. Click its notification to draw on it | Snipping Tool |
| `Super + Shift + R` | Record a region → `~/Videos/Recordings`, without sound. Press again to stop | same |
| `Print` | Full screenshot → `~/Pictures/Screenshots` | same |
| `Super + E` | File manager (Thunar) | Explorer |
| `Super + Shift + E` | yazi (file manager in the terminal) | |
| `Super + L` | Lock | same |
| `Super + .` | Emoji picker | same |
| `Alt + F4` / `Super + Q` | Close window | same |
| `Alt + Tab` | Next window | same |
| `Ctrl + Shift + Esc` | btop (task manager) | Task Manager |
| `Ctrl + Super + ←/→` | Previous / next workspace | Virtual desktops |
| `Super + 1..0` | Go to workspace N | Taskbar app N |
| `Super + Shift + 1..0` | Move window to workspace N | |
| `Ctrl + Alt + G` / `Ctrl + Alt + T` / `Super + Enter` | Terminal (kitty), opens in `~/XD` | Git Bash (`Ctrl + Alt + G`) |
| `Super + B` / `Super + C` | Chrome / VS Code | |
| `Alt + =` | Calculator in rofi | |
| `Super + arrows` | Move focus | |
| `Super + Shift + arrows` | Move window | Snap |
| `Super + Alt + arrows` | Resize window | |
| `Super + F` / `Super + Shift + F` | Maximize / fullscreen | |
| `Super + T` | Toggle floating | |
| `` Super + ` `` | Scratchpad (pop-up hidden workspace) | |
| `Super + Shift + M` | Log out of Hyprland | |
| 3-finger swipe | Switch workspace | same |

## Terminal cheat sheet (zsh)

Like Git Bash on Windows, a **new kitty window** goes to `~/XD` and runs `fastfetch` and `ls`. To run something else too,
add it at the end of `home/.zshrc`; the colours are in `config/fastfetch/`. Tabs (`Ctrl + Shift + T`) and splits
(`Ctrl + Shift + Enter`) skip that and stay in the folder you're in.

| Type | What it does |
|---|---|
| `frc-install` | Install or update **WPILib, the FIRST Driver Station, Choreo and WPI Emulator** (`--check` only shows what's new) |
| `frc-build` / `frc-deploy` / `frc-sim` | Build, deploy or simulate, using the **Java of your project's WPILib version** (run inside a robot project) |
| `frc-code` | Open WPILib's VS Code (`frc-code .` opens the project you're in) |
| `code-theme` | Put the Catppuccin colours in VS Code and WPILib's (the installers already do it) |
| `frc-vendordeps` | Add or update Phoenix 6 and ChoreoLib in a robot project |
| `frc-java` | Point `JAVA_HOME` at WPILib's JDK in this terminal |
| `claude` | Claude Code, working in the folder you're in. `Alt + V` pastes a screenshot into it (`Ctrl + V` pastes text) |
| `claude --chrome` | The same, but it can also use Chrome: open pages, click, fill in forms (needs the Claude extension, see the list below) |
| `y` | Browse files with yazi; when you quit, the terminal moves to that folder |
| `z part-of-a-folder` | Jump to a folder you've visited before (zoxide) |
| `Ctrl + R` | Fuzzy-search your command history (fzf) |
| `ll` / `la` / `tree` | Nicer file lists (eza) |
| `bat file` | Show a file with colours |
| `cava` | Bars that move with the music |
| `open file` | Open with the default app |
| `update` | Update everything (`yay -Syu`, snapshot taken first on btrfs) |
| `Ctrl + ←/→`, `Ctrl + Backspace`, `Home`/`End` | Work like in Windows |
| `↑` / `↓` | History search for what you've already typed |
| `→` | Accept the grey autosuggestion |

## TODO before / after installing

- [ ] Read `docs/dual-boot-checklist.md` **before** touching partitions. In archinstall: **manual partitioning**,
      a 1 GiB `/boot`, **btrfs**, **GRUB** with "Unified kernel images" and "removable location" **off**
- [ ] Set monitor resolution / refresh rate in `config/hypr/monitors.lua` (`hyprctl monitors`)
- [ ] Set your git name/email: `git config --global user.name "..."` and `git config --global user.email "..."`
- [ ] Sign in to GitHub from the terminal: `gh auth login`
- [ ] Sign in to Claude twice: in the app (`Alt + Space` → Claude) and in kitty (type `claude`)
- [ ] Let Claude use Chrome: add the [Claude extension](https://chromewebstore.google.com/detail/claude/fcoeoabgfenejglbffodgkkbkcdhcgfn),
      sign in to it with the same account, and run `claude --chrome`. If it says it isn't connected, close Chrome completely,
      open it again and type `/chrome` in Claude
- [ ] Get WPILib, the Driver Station, Choreo and WPI Emulator: `frc-install`
- [ ] Read `docs/frc-wpilib.md` (WPILib 2027, Driver Station, vendor libraries, Android Studio) and `docs/virtual-machines.md`

## Inspiration

Ideas borrowed from:
- [MaCaDo1136/PersonalDotfiles](https://github.com/MaCaDo1136/PersonalDotfiles): package lists + setup scripts, hyprlock/hypridle, animations
- [SolDoesTech/hyprland](https://github.com/SolDoesTech/hyprland): kitty + Catppuccin Mocha, simple waybar layout
- [hisuic/dotfiles](https://github.com/hisuic/dotfiles): cliphist clipboard, kitty cursor trail, swallow, rofi

## Editing from Windows

This repo has a `.gitattributes` that forces **LF** line endings, so you can
edit it in VS Code on Windows without breaking scripts on Linux.
