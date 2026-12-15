# Virtual machines (virt-manager)

Mainly for a **Windows 11 VM** that runs the Windows-only robot tools (Phoenix Tuner X, and the
roboRIO Imaging Tool for 2026 robots) without rebooting. For an Ubuntu terminal, distrobox is lighter
than a VM ([frc-wpilib.md](frc-wpilib.md#if-a-wpilib-tool-wont-run-ubuntu-in-a-box)).

## What `install.sh --packages` already did

- Installed **QEMU/KVM + libvirt + virt-manager** (the VM app), **UEFI firmware with Secure Boot**
  (`edk2-ovmf`) and a **virtual TPM** (`swtpm`). Windows 11 needs both.
- Turned on the `libvirtd` service and the default VM network (VMs get internet through Arch).
- Added you to the `libvirt` and `kvm` groups, so no password prompts (after a reboot).
- Tried to install `virtio-win` from the AUR: Windows drivers for faster disks and network, as an ISO file.
- On **btrfs**: made `/var/lib/libvirt/images` (where VM disks go) its own subvolume. Snapshots of `/`
  skip it; otherwise every update's snapshot would keep an old copy of your Windows disk and fill
  the drive. Copy-on-write is also off there, which is faster for VM disks.

**Virtualization must be on in the BIOS** (Intel VT-x / AMD SVM). Check on Arch: `ls /dev/kvm`
should exist. Check in Windows: Task Manager → Performance → CPU → "Virtualization: Enabled".

## Windows 11 VM, step by step

1. Download the Windows 11 ISO ("Disk Image (ISO) for x64 devices"):
   https://www.microsoft.com/software-download/windows11
2. Open **Virtual Machine Manager** (Alt+Space → "virt").
3. **File → New Virtual Machine → Local install media** → Browse → pick the ISO.
   It should detect "Microsoft Windows 11". If it asks to fix permissions on the folder, say **Yes**.
4. Memory **8192 MB** (4096 is the minimum), CPUs **4** (at most half of your laptop's).
5. Disk **80 GB** (Windows 11 needs at least 64 GB). The file only grows as Windows uses space.
6. Name it `win11`, tick **Customize configuration before install**, click Finish.
7. In the settings window that opens:
   - **Overview**: Chipset **Q35**; Firmware: the **UEFI** option with **`secboot`** in its name.
   - There must be a **TPM** in the list. If not: Add Hardware → TPM → Emulated, version **2.0**.
   - **Easy way (recommended)**: leave the disk on **SATA** and the network card on **e1000e**.
     Windows has drivers for both built in.
   - **Faster way (more steps)**: set the disk bus to **VirtIO** and the network card model to
     **virtio**, then Add Hardware → Storage → CDROM device → the virtio-win ISO (find it with
     `pacman -Ql virtio-win | grep '\.iso$'`). During Windows setup there will be no disk to install
     to: click **Load driver** → the virtio CD → `viostor\w11\amd64`.
8. **Begin Installation** and install Windows normally.
9. After Windows is installed: select the VM's **CD drive** in its hardware list, change it to the
   **virtio-win ISO**, then run `virtio-win-guest-tools.exe` from that CD inside Windows. It installs
   the remaining drivers and guest tools: shared clipboard, and the screen resizes with the window.

Shut the VM down when you're done with it: it holds on to its 8 GB of RAM while running.

## Giving a USB device to the VM (SPARK, CANivore, roboRIO)

With the VM running, in its window: **Virtual Machine → Redirect USB device** → tick the device.
It disappears from Arch and shows up in Windows. Untick it to give it back.

- **Firmware updates / recovery mode**: the device restarts as a *different* USB device
  (an STM32 bootloader / "DFU" device). When that appears, redirect it too.
- To give a device to the VM every time it starts: shut the VM down → Show virtual hardware →
  **Add Hardware → USB Host Device**.
- Phoenix Tuner X can also reach CTRE devices over the robot network, without USB. If it can't find
  `robot.local` from the VM, type the robot's address (`10.TE.AM.2`) instead.
- For 2027 robots, install **Phoenix Tuner X Preview**
  ([link and details](frc-wpilib.md#phoenix-tuner-x-and-canivore-ctre)).

**Don't drive the robot from the VM.** The Driver Station needs exact timing and direct
joystick access. Use the Driver Station on Arch to practice (2027 robots), and reboot into real
Windows for competitions and for robots with a roboRIO.

## Backups

virt-manager can take snapshots (in the VM window: **View → Snapshots → +**). If it refuses for
this VM (some libvirt versions can't snapshot UEFI VMs), back up the disk file with the VM shut down:

```bash
sudo cp /var/lib/libvirt/images/win11.qcow2 ~/win11-backup.qcow2
```

## Had VM disks before running `install.sh`?

Then `install.sh` printed "already has VM disks in it, not touching it", and those disks are inside the
snapshots of `/`. To fix it, shut down all VMs and run:

```bash
sudo mv /var/lib/libvirt/images /var/lib/libvirt/images.old
sudo btrfs subvolume create /var/lib/libvirt/images
sudo chmod 711 /var/lib/libvirt/images
sudo chattr +C /var/lib/libvirt/images
sudo cp /var/lib/libvirt/images.old/* /var/lib/libvirt/images/
```

Start the VM. If it works, delete the old copy: `sudo rm -r /var/lib/libvirt/images.old`.
`cp` (not `mv`) is on purpose: only new files get the faster no-copy-on-write setting.
