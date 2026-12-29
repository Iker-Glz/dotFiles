# FRC / WPILib (and Android Studio) on Arch

**Short version:** write, build, deploy and simulate robot code on Arch, and drive the robot in practice.
Boot into **Windows for competitions** (from Linux, the Driver Station can't connect to the field) and for
Phoenix Tuner X, which also runs in the Windows VM ([virtual-machines.md](virtual-machines.md)).

> **2027 is a big change.** Robots now use the **Systemcore** instead of the roboRIO, and WPILib 2027 only
> works with Systemcore. For a robot that still has a roboRIO, keep using
> [WPILib 2026](#wpilib-2026-for-robots-with-a-roborio): both can be installed at the same time.
> The 2027 software is in beta (Beta 1 came out on December 19, 2026), so update often and expect some bugs.

## What runs where

| Tool | On Arch? | Notes |
|---|---|---|
| **WPILib 2027**: VS Code, Java/C++, gradle, build, deploy, simulator, Glass, SysId | ✅ | Officially, the only Linux WPILib supports is Ubuntu 26.04. It should work on Arch too, and if something refuses to run there's [Ubuntu in a box](#if-a-wpilib-tool-wont-run-ubuntu-in-a-box) |
| **AdvantageScope**, **Elastic** | ✅ | Included in WPILib |
| **WPI Emulator** | ⚠️ | Runs your robot project on a 3D field ([below](#wpi-emulator)). Its Linux version is barely tested by its authors |
| **Choreo**, **PathPlanner** | ✅ | `frc-install choreo`, and PathPlanner from the AUR ([below](#pathplanner-and-choreo)) |
| **FIRST Driver Station** (Systemcore) | ⚠️ | For practice and at home. It **can't connect to the competition field (FMS)** from Linux: use Windows at events |
| **Limelight** | ✅ | Its settings are a web page ([below](#limelight)) |
| **REV Hardware Client 2** | ✅ | Has a Linux version ([below](#rev-hardware-client-2)). The old REV Hardware Client was Windows-only and is discontinued |
| **Phoenix Tuner X** (CTRE) | ❌ | Windows (the VM is fine), Mac or iPhone ([below](#phoenix-tuner-x-and-canivore-ctre)) |
| **Driver Station and Imaging Tool for the roboRIO** (2026 and older) | ❌ | Windows only (FRC Game Tools) |

Sources: [2027 software and what works with what](https://github.com/wpilibsuite/SystemcoreTesting),
[New for 2027 (WPILib docs)](https://docs.wpilib.org/en/latest/docs/yearly-overview/yearly-changelog.html),
[The 2027 FIRST Driver Station (WPILib blog)](https://wpilib.org/blog/the-2027-first-driver-station),
[REV Hardware Client 2 docs](https://docs.revrobotics.com/rev-hardware-client-2).

## Installing and updating

`frc-install` gets the programs that pacman and the AUR don't have. It downloads them from their official
releases pages and compares every file with its checksum before installing it:

```bash
frc-install            # install or update everything: Driver Station, Choreo, WPI Emulator and WPILib
frc-install --check    # only show what's new and what you have
```

| One at a time | What you get | Where it goes |
|---|---|---|
| `frc-install ds` | FIRST Driver Station | `/opt/FirstDriverStation` (asks for your password) |
| `frc-install choreo` | Choreo | `~/Applications/Choreo/` |
| `frc-install emulator` | WPI Emulator | `~/Applications/WPIEmulator/` |
| `frc-install wpilib` | WPILib with its own VS Code and Java, AdvantageScope, Elastic, Glass, SysId... | `~/.local/share/wpilib/2027/` |

- WPILib is a **3 GB** download and needs **12 GB** free while it installs. If the download gets cut off,
  run the command again: it continues where it was.
- Everything shows up in **Alt+Space** ("driver", "choreo", "emulator", "wpilib", "elastic"...).
- **To update, run `frc-install` again.** The `update` command (pacman and the AUR) doesn't update these.
  Before getting a new WPILib, check that your libraries are ready for it ([next section](#versions-that-fit-together)).
- **A specific version**: `frc-install wpilib=2027.1-1.0-beta`. Works for `ds=`, `choreo=` and `emulator=` too.
- **By hand**, if `frc-install` can't do it: download WPILib's Linux `.tar.gz` from
  https://github.com/wpilibsuite/allwpilib/releases, unpack it, run `WPILibInstaller` and choose **Everything**
  ([official guide](https://docs.wpilib.org/en/latest/docs/zero-to-robot/step-2/wpilib-setup.html)).
- **One WPILib per season**: every 2027 version goes in the same folder, `2027`, so an update replaces the one you had.
  Other seasons and the 2027 alphas (`2027_alpha7`) stay installed next to it, several GB each. To delete one, remove
  its folder in `~/.local/share/wpilib/`, its link in `~/wpilib/` and its shortcuts in `~/.local/share/applications/`
  (they have the version in their name).

## Versions that fit together

During the betas everything has to match. This is the set for **WPILib 2027 Beta 1**, `2027.1-1.0-beta` (checked on
December 29, 2026). `frc-install` and `frc-vendordeps` already get the right programs and libraries. The Systemcore
and the firmware of your CTRE devices you update yourself:

| What | Version |
|---|---|
| The Systemcore's own software (OS image) | **2027.1.x** ([how to update it](#connecting-to-the-robot)). With any other one, `frc-deploy` refuses to deploy |
| FIRST Driver Station | 2027.1.0-beta |
| Phoenix 6 | 27.0.0-beta-1, with your CTRE devices on firmware **27.0.x** |
| LimelightLib 2 | Nothing to add: it's part of WPILib now |
| ChoreoLib and PathPlannerLib | ❌ Not out for the beta yet |

- **How to read `2027.1-1.0-beta`**: `2027.1` is the Systemcore image it needs, and `1.0` is the version of WPILib itself.
  Libraries say `2027.1-1`, and work with every WPILib that starts like that.
- **Libraries for the alphas don't work in the beta.** If you can't wait for ChoreoLib or PathPlannerLib, stay on Alpha 8:
  `frc-install wpilib=2027.0.0-alpha-8 ds=2027.0.0-alpha-8`, with Systemcore image 14 to 18 and CTRE firmware 26.70.x
  (CTRE doesn't support its alphas anymore).

WPILib keeps an [official list](https://github.com/wpilibsuite/SystemcoreTesting#software-compatibility) of what works
with what. Vendor libraries can come out days or weeks after a new WPILib, so look there before updating WPILib.

## Vendor libraries

Inside a robot project:

```bash
frc-vendordeps            # add or update Phoenix 6 and ChoreoLib (and LimelightLib 2 in alpha projects)
frc-vendordeps phoenix    # only one of them: phoenix, choreo or limelight
frc-build                 # once, with internet, so gradle downloads them
```

It takes the newest version made for the WPILib version of that project, and tells you if there isn't one yet.
For all the others (REVLib, PathPlannerLib, AdvantageKit...) use WPILib's VS Code: `Ctrl+Shift+P` →
**WPILib: Manage Vendor Libraries**.

## Bringing a 2026 project to 2027

Projects from a 2027 alpha need this too.

1. Open the project in **WPILib VS Code 2027**. It offers to import it: say **Yes**. You get a new copy made
   for 2027, and the old project stays as it was.
2. In the new copy, run `frc-vendordeps` and add your other libraries again.
3. Fix what's left by hand. The import already renames WPILib's own classes, but not the vendors' ones:
   `LimelightHelpers` is now the [`Limelight` class](#limelight) that comes with WPILib, and swerve code made by
   Phoenix Tuner X has to be generated again with its Preview version.
4. ⚠️ **Check your autonomous before running it.** Since the beta, the (0, 0) point is the center of the field and +X
   points at the blue alliance, so old positions and paths send the robot somewhere else.

## Terminal shortcuts (from `~/.zshrc`)

Run these inside a robot project. They use the Java of the WPILib version your project is made for, so 2026
and 2027 projects both work and you don't have to set up Java yourself.

| Command | Runs |
|---|---|
| `frc-build` | `./gradlew build` |
| `frc-deploy` | `./gradlew deploy` (be connected to the robot first) |
| `frc-sim` | The simulator: `./gradlew run` (2026 projects: `simulateJava`, C++ projects: `simulateNative`) |
| `frc-java` | Sets `JAVA_HOME` to that Java in this terminal (for running `./gradlew` yourself) |
| `frc-gradle clean` | Any other gradle task, here `clean` |

Extra options are passed along, e.g. `frc-deploy --offline`.

**Simulator:** C++ projects (and Java ones from 2026) need `includeDesktopSupport = true` in their `build.gradle`.
The simulator window has its own small driver station. To use the real one, open it on the same computer, then in
WPILib's VS Code press `Ctrl+Shift+P` → **WPILib: Simulate Robot Code** and tick **Use Real DriverStation**.
For C++, WPILib only supports GCC 14, which is older than Arch's: if it gives you errors, simulate inside
[Ubuntu in a box](#if-a-wpilib-tool-wont-run-ubuntu-in-a-box) (`sudo apt install g++-14`).

## WPI Emulator

[Overture 7421's simulator](https://github.com/Overture-7421/wpi-emulator): it runs your robot project, without changing its
code, on a 3D field with physics, simulated motors, sensors and cameras. Open it from Alt+Space ("emulator"), then
**File → Open project** and choose your project's folder ([user guide](https://github.com/Overture-7421/wpi-emulator/blob/main/docs/USER_GUIDE.md)).

- **Projects**: 2026 ones, and 2027 as a preview. Version 0.0.25 is made for WPILib `2027.1-1.0-beta`; with another 2027
  version it warns you and tries anyway.
- **Driving**: use the driver station inside the emulator, not the FIRST Driver Station.
- **Updating**: run `frc-install emulator`, not the app's own **Update** button. The button leaves the new version next to
  the old one, and Alt+Space keeps opening the old one. (`frc-install emulator` also cleans that up.)
- It saves your robot's model in the project, in `.wpiemu/robot.json`. Commit it to share it with your team.
- **It doesn't open**: start it from a terminal to see why: `~/Applications/WPIEmulator/wpi-emulator.AppImage`.
  If it complains about FUSE, put `APPIMAGE_EXTRACT_AND_RUN=1 ` in front of that.

## FIRST Driver Station

Open it from Alt+Space ("driver"). The first time, it asks you to press Space to check that the emergency stop
works. Set your team number and it connects to the robot by itself.

⚠️ **Its keyboard shortcuts work even when another window is focused.** Don't type anywhere else while the robot is enabled:

| Keys | What they do |
|---|---|
| `Space` | **Emergency stop** (while the robot is enabled) |
| `Enter` | Disable |
| `Backspace` | Stop autonomous |
| `[` + `]` + `\` | **Enable** |
| `Left Ctrl` | Look for controllers again |
| `Esc` + `I`, held for 1 second | Undo the emergency stop |

- **Dashboard**: choose Elastic in its settings. It looks for it in WPILib's `2027` folder. If your WPILib is in another one
  (an alpha), open http://localhost:6768/overrides.html (with the Driver Station open) and tell it the name of that folder.
- **Logs**: open http://localhost:6768 and click the log viewer (it's a built-in AdvantageScope).
  The files are in `~/.local/share/FIRSTDriverStation/Logs/`.
- **The window stays empty or never shows**: create `~/.local/share/FIRSTDriverStation/UIOverrides.txt` with the line
  `DisableWayland=true`. If that's not enough, try `ForceSoftwareRendering=true`.
- **Starting it from a terminal**: `cd /opt/FirstDriverStation && ./FirstDriverStation`. From your home folder it
  can take minutes, because it looks at every file in the folder you start it from.
- Its "docked" mode (a bar at the edge of the screen) doesn't exist on Wayland.

## Connecting to the robot

| Connected through | Address |
|---|---|
| Any of these | **`robot.local`** |
| The robot's radio | `10.TE.AM.2` (team 1234: `10.12.34.2`) |
| USB cable | `172.27.0.1` (on Windows it's `172.26.0.1`) |
| The Systemcore's own Wi-Fi (`SYSTEMCORE-...`, the password is on its screen) | `172.30.0.1` |
| Ethernet cable | Shown on its screen |
| roboRIO (2026 and older), USB cable | `172.22.11.2` |

- **Wi-Fi**: click the network icon in waybar, or run `nmtui`. A "no internet" warning is normal on robot networks.
- **The Systemcore's web page** is http://robot.local: team number, cameras, extra packages.
- **Updating the Systemcore**: download the `.llupdate` file from
  https://github.com/LimelightVision/systemcore-os-public/releases, then upload it at the bottom of
  http://robot.local/configure. Alpha units have their own file, and beta and production units use the "beta" one.
  Skip the files with `usb` in their name (those are for a Systemcore that starts from a USB drive).
- **`robot.local` isn't found?** `ping robot.local` tells you if it's only one program. If nothing finds it, see if
  avahi is running (`systemctl status avahi-daemon`), or use the number from the table.
- Arch has **no firewall** turned on by default, so dashboards and deploys just work. If you ever add one,
  allow the FRC ports and UDP port 5353 (the one `robot.local` uses).

## Phoenix Tuner X and CANivore (CTRE)

- For 2027 you need **Phoenix Tuner X Preview**: [Windows](https://apps.microsoft.com/detail/9n17ns6nm06v) (the
  [Windows VM](virtual-machines.md) is fine) or [Mac/iPhone](https://testflight.apple.com/join/1kftrjGW).
  It can be installed next to the normal one, which is for 2026.
- **CANivore**: the Systemcore needs an extra package. Download the `canivore-usb` file for your OS image from
  [CTRE's 2027 page](https://github.com/wpilibsuite/SystemcoreTesting/blob/main/CTR-Phoenix.md#downloads),
  then http://robot.local → **Add Package**.
- [CTRE's normal docs](https://v6.docs.ctr-electronics.com/en/stable/) still describe 2026. What's different in 2027 is
  on that 2027 page.

## Limelight

- **Vision is built into the Systemcore**: plug a USB camera into it and open the cameras tab of http://robot.local.
- **Limelight cameras** need the [2027 beta image](https://drive.google.com/drive/folders/1NwZB1yKtuCkDpp5WSTrInyImtRlClsnv).
- **Limelight Hardware Manager** has a [Linux version](https://downloads.limelightvision.io/software/LimelightHardwareManager-x86_64_2_0_13.AppImage.zip):
  unzip it and make the `.AppImage` executable (`chmod +x`). `fuse2`, which AppImages need, is already installed.
- The code uses LimelightLib 2, which is part of WPILib since the beta. In Java:
  `import org.wpilib.drivers.vision.limelight.Limelight;`
  ([how to use it](https://github.com/wpilibsuite/SystemcoreTesting/blob/main/LimelightVision.md), skip the part about the vendordep).

## PathPlanner and Choreo

- **PathPlanner**: `yay -S pathplanner-bin`. From then on, `update` keeps it up to date.
- **Choreo**: `frc-install choreo`. Use the Choreo and ChoreoLib of the same year: the 2027 Choreo writes
  its Java code for WPILib 2027. The newest one is still for the alphas, and ChoreoLib doesn't work with the beta yet
  ([versions](#versions-that-fit-together)). For a 2026 project: `frc-install choreo=2026.0.3` (it replaces the 2027 one).
- **Choreo opens an empty window** (it can happen with NVIDIA): start it with
  `WEBKIT_DISABLE_DMABUF_RENDERER=1 ~/Applications/Choreo/choreo`. If that fixes it, put
  `env WEBKIT_DISABLE_DMABUF_RENDERER=1 ` at the start of the `Exec=` line in `~/.local/share/applications/choreo.desktop`
  (updating Choreo resets that file).

## REV Hardware Client 2

- Get the Linux version from REV's website (start at the [REV Hardware Client 2 docs](https://docs.revrobotics.com/rev-hardware-client-2)).
- It only talks to devices on **2026 firmware or newer**. Older SPARKs need one update through
  **Recovery Mode** first. If that won't work on Linux, do it once from Windows or the VM.
- If it doesn't see a SPARK plugged in over USB, follow REV's Linux notes: on Linux your user has to
  be in the right group to use REV USB devices. Their changelog has a Linux fix for exactly this.

## WPILib 2026, for robots with a roboRIO

```bash
frc-install wpilib=2026.2.1
```

This downloads it and tells you how to open its installer, because 2026 can only be installed from a window.
Choose **Everything**. It goes to `~/wpilib/2026/`, and the `frc-...` shortcuts use it in your 2026 projects by themselves.
Driving a roboRIO robot still needs Windows, with the Driver Station from the FRC Game Tools.

## If WPILib's VS Code forgets your GitHub login

WPILib's VS Code can't find the keyring (where logins are saved) on Hyprland by itself.
`install.sh` fixes this for the normal VS Code (`code`). If WPILib's copy warns about the
**OS keyring** or keeps logging you out: `Ctrl+Shift+P` → **Preferences: Configure Runtime Arguments**
→ add this line inside the `{ }` → restart VS Code:

```json
"password-store": "gnome-libsecret",
```

## If AdvantageScope doesn't open

Run `frc-fix-advantagescope` (it asks for your password). The normal Arch kernel doesn't need it, but
`linux-hardened` does. Run it again after each WPILib update.

## If a window is grey or tiny

- **Blank grey windows** in Java programs (Android Studio, and Shuffleboard or SmartDashboard from 2026):
  `config/hypr/hyprland.lua` already sets `_JAVA_AWT_WM_NONREPARENTING=1`, which fixes it.
- **Small windows on a scaled screen**: `config/hypr/monitors.lua` keeps X11 apps (most Java tools,
  Android Studio) sharp with `force_zero_scaling`, but that also means they aren't enlarged. If your
  screen scale is above 1 and they look too small, delete that line: they get bigger but a bit blurry.

## If a WPILib tool won't run: Ubuntu in a box

WPILib's official Linux is Ubuntu. `distrobox` (installed) runs an Ubuntu terminal inside Arch.
Apps from it open as normal windows:

```bash
distrobox create --name ubuntu --image ubuntu:26.04 --home ~/distrobox/ubuntu
distrobox enter ubuntu
```

`--home` gives the box its own home folder, so a WPILib installed inside it doesn't mix with the
one you have on Arch. Inside the box, `distrobox-export --app <name>` adds an app to Alt+Space.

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

## Windows-only tools

Use the **Windows VM** for Phoenix Tuner X and the roboRIO Imaging Tool (2026 and older), with the
device's USB handed to the VM. See [virtual-machines.md](virtual-machines.md).
**Don't drive the robot from the VM**: use the Driver Station on Arch, or real Windows (reboot) for a roboRIO
robot and for competitions.
