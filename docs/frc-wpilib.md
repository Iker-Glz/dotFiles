# FRC / WPILib (and Android Studio) on Arch

**Short version:** write, build, deploy and simulate robot code on Arch.
Boot into **Windows for competitions** (Driver Station on the field) and for the
few tools that are Windows-only. Those tools can also run in the Windows VM
([virtual-machines.md](virtual-machines.md)).

## What runs where

| Tool | On Arch? | Notes |
|---|---|---|
| **WPILib**: VS Code, Java/C++, gradle, build, deploy, simulation (Sim GUI, Glass) | ✅ | Officially WPILib supports Ubuntu on Linux, but Arch works. If something refuses to run, see [Ubuntu in a box](#if-a-wpilib-tool-wont-run-ubuntu-in-a-box) |
| **AdvantageScope**, **Elastic** | ✅ | Included in the WPILib installer. Run `frc-fix-advantagescope` once |
| **PathPlanner**, **Choreo** | ✅ | Linux downloads on their GitHub releases pages ([below](#pathplanner-and-choreo)) |
| **Driver Station, 2027+** (SystemCore) | ⚠️ | The new Driver Station runs on Linux for practice, but **can't connect to the competition field (FMS)**. Use Windows at events |
| **Driver Station, 2026 and older** (roboRIO) | ❌ | Windows only (FRC Game Tools), and so is the roboRIO Imaging Tool |
| **REV Hardware Client 2** | ✅ | Has a Linux version ([below](#rev-hardware-client-2)). The old REV Hardware Client was Windows-only and is discontinued |
| **Phoenix Tuner X** (CTRE) | ❌ | Windows 10/11 and Android only: use the Windows VM, Windows itself, or the Android app on a phone |

Sources: [The 2027 FIRST Driver Station (WPILib blog)](https://wpilib.org/blog/the-2027-first-driver-station),
[New for 2027 (WPILib docs)](https://docs.wpilib.org/en/latest/docs/yearly-overview/yearly-changelog.html),
[REV Hardware Client 2 docs](https://docs.revrobotics.com/rev-hardware-client-2).

## Installing WPILib

1. Download the **Linux** `.tar.gz` for this season from
   https://github.com/wpilibsuite/allwpilib/releases
2. Extract it and run `WPILibInstaller` inside.
3. Choose **Everything**. It goes to `~/wpilib/<year>/` with its own JDK, its own VS Code,
   AdvantageScope and Elastic. It also creates shortcuts, so all of them show up in **Alt+Space**.
4. Run **`frc-fix-advantagescope`** once (it asks for your password). AdvantageScope won't start on
   Linux until its `chrome-sandbox` helper is owned by root. Run it again after installing a new WPILib year.

Official guide: https://docs.wpilib.org/en/stable/docs/zero-to-robot/step-2/wpilib-setup.html

### If WPILib's VS Code forgets your GitHub login

WPILib's VS Code can't find the keyring (where logins are saved) on Hyprland by itself.
`install.sh` fixes this for the normal VS Code (`code`). If WPILib's copy warns about the
**OS keyring** or keeps logging you out: `Ctrl+Shift+P` → **Preferences: Configure Runtime Arguments**
→ add this line inside the `{ }` → restart VS Code:

```json
"password-store": "gnome-libsecret",
```

## Terminal shortcuts (from `~/.zshrc`)

Run these inside a robot project. They use the JDK from the newest `~/wpilib/<year>/`,
so you don't have to set up Java yourself.

| Command | Runs |
|---|---|
| `frc-build` | `./gradlew build` |
| `frc-deploy` | `./gradlew deploy` (be connected to the robot first) |
| `frc-sim` | `./gradlew simulateJava` (C++ projects: `./gradlew simulateNative`) |
| `frc-java` | Sets `JAVA_HOME` to WPILib's JDK in this terminal (for running `./gradlew` yourself) |

Extra options are passed along, e.g. `frc-deploy --offline`.

## Connecting to the robot

- **Robot Wi-Fi**: click the network icon in waybar, or run `nmtui`.
  A "no internet" warning is normal on robot networks.
- **USB**: plug in the controller. For the roboRIO it's `172.22.11.2`.
- **Ethernet**: works like on Windows.
- Arch has **no firewall** turned on by default, so NetworkTables, dashboards and deploys just work.
  If you ever add a firewall, allow the FRC ports.

## Java tools on Hyprland

- **Blank grey windows** (Shuffleboard, SmartDashboard, Sim GUI, some Java tools):
  `config/hypr/hyprland.lua` already sets `_JAVA_AWT_WM_NONREPARENTING=1`, which fixes it.
- **Small windows on a scaled screen**: `config/hypr/monitors.lua` keeps X11 apps (most Java tools,
  Android Studio) sharp with `force_zero_scaling`, but that also means they aren't enlarged. If your
  screen scale is above 1 and they look too small, delete that line: they get bigger but a bit blurry.

## PathPlanner and Choreo

Download the **Linux** file from each releases page:
- PathPlanner: https://github.com/mjansen4857/pathplanner/releases
- Choreo: https://github.com/SleipnirGroup/Choreo/releases

Put them in `~/Applications/`. An `.AppImage` file needs `chmod +x` first. `fuse2`, which AppImages need,
is in `packages/pacman.txt`. To make an app show up in **Alt+Space**, create
`~/.local/share/applications/pathplanner.desktop`, and change `Exec=` to the file you downloaded:

```ini
[Desktop Entry]
Type=Application
Name=PathPlanner
Exec=/home/YOUR_USER/Applications/PathPlanner/pathplanner
```

## REV Hardware Client 2

- Get the Linux version from REV's website (start at the [REV Hardware Client 2 docs](https://docs.revrobotics.com/rev-hardware-client-2)).
- It only talks to devices on **2026 firmware or newer**. Older SPARKs need one update through
  **Recovery Mode** first. If that won't work on Linux, do it once from Windows or the VM.
- If it doesn't see a SPARK plugged in over USB, follow REV's Linux notes: on Linux your user has to
  be in the right group to use REV USB devices. Their changelog has a Linux fix for exactly this.

## Android Studio

- Installed from the AUR (`android-studio`) by `install.sh --packages`. The first start opens a wizard
  that downloads the Android SDK to `~/Android/Sdk`.
- **Emulator speed**: it uses KVM. `install.sh` added you to the `kvm` group, which works after a reboot.
  Virtualization also has to be on in the BIOS ([dual-boot-checklist.md](dual-boot-checklist.md)).
- **Emulator window**: by default it runs inside an Android Studio panel, which works fine on Hyprland.
  If you switch it to its own window and it crashes or never shows, start Android Studio with
  `QT_QPA_PLATFORM=xcb android-studio`. If that fixes it, make it permanent: copy Android Studio's
  `.desktop` file from `/usr/share/applications/` to `~/.local/share/applications/` and put
  `env QT_QPA_PLATFORM=xcb ` at the start of its `Exec=` line.
- **Sharper on Wayland (optional)**: Help → Edit Custom VM Options → add `-Dawt.toolkit.name=WLToolkit`.
  This mode is new, so remove the line again if anything misbehaves.
- Popups and the emulator window already behave (`config/hypr/rules.lua`).
- **Real phone**: turn on USB debugging on the phone, plug it in, run `adb devices`.
  If it says "no permissions", see https://wiki.archlinux.org/title/Android#Configuring_adb

## If a WPILib tool won't run: Ubuntu in a box

WPILib's official Linux is Ubuntu. `distrobox` (installed) runs an Ubuntu terminal inside Arch.
Apps from it open as normal windows:

```bash
distrobox create --name ubuntu --image ubuntu:latest --home ~/distrobox/ubuntu
distrobox enter ubuntu
```

`--home` gives the box its own home folder, so a WPILib installed inside it doesn't overwrite
the one in your real `~/wpilib`. Inside the box, `distrobox-export --app <name>` adds an app to Alt+Space.

## Windows-only tools

Use the **Windows VM** for Phoenix Tuner X and the roboRIO Imaging Tool (2026 and older), with the
device's USB handed to the VM. See [virtual-machines.md](virtual-machines.md).
**Don't drive the robot from the VM**: use real Windows (reboot) for the Driver Station.
