# FRC / WPILib on Arch

## What works on Linux ✅
- **WPILib** (VS Code + Java/C++ + gradle, build & deploy to the roboRIO)
- **Simulation** (Sim GUI, Glass)
- **AdvantageScope**, **Elastic**, **PathPlanner**, **Choreo**: check each project's GitHub releases for Linux builds (AppImage / .deb / tar.gz), or search the AUR.
- Deploying over **USB** (roboRIO shows up as a network interface, `172.22.11.2`), **Ethernet**, or **robot Wi-Fi**.

## Windows only ❌ — that's why we dual boot
- **FRC Driver Station** — you can't *drive/enable* the robot from Linux.
- **roboRIO Imaging Tool** (part of FRC Game Tools)
- **REV Hardware Client** (SPARK MAX/Flex firmware, etc.)
- **Phoenix Tuner X** (CTRE): check CTRE's docs for current platform support.
- Radio configuration utility (depends on the year's radio)

Rule of thumb: **code + deploy + sim on Arch**, **drive + firmware updates on Windows**.

## Installing WPILib on Arch
1. Download the **Linux** `.tar.gz` for the current season from
   https://github.com/wpilibsuite/allwpilib/releases
2. Extract it and run the `WPILibInstaller` inside.
3. Choose "Everything". It installs to `~/wpilib/<year>/` with its own JDK and its own VS Code.
4. Desktop shortcuts are created → they show up in **Alt+Space**.
5. Official guide: https://docs.wpilib.org/en/stable/docs/zero-to-robot/step-2/wpilib-setup.html

Tips:
- Java GUI tools (Shuffleboard, SmartDashboard, Sim GUI) may show **blank/grey windows** on Hyprland.
  `config/hypr/hyprland.conf` already sets `_JAVA_AWT_WM_NONREPARENTING=1` to fix this.
- If `./gradlew` complains about Java, point it at WPILib's JDK:
  `export JAVA_HOME=~/wpilib/<year>/jdk`
- Connecting to the robot's Wi-Fi: click the network icon in waybar or run `nmtui`.
  NetworkManager may complain about "no internet" — that's expected on robot networks.
- Firewall: Arch has none enabled by default, so NetworkTables/dashboards just work.
