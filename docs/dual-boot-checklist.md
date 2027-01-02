# Dual-boot checklist (Windows + Arch)

Steps 1–6 are done **in Windows, before** booting the Arch USB.

## 1. Back up
- [ ] Back up anything important (OneDrive / external drive). Partitioning mistakes happen.

## 2. BitLocker (very important)
Many Windows 11 laptops encrypt the disk by default ("Device encryption").
- [ ] Check: Settings → Privacy & security → Device encryption (or `manage-bde -status` in an admin terminal).
- [ ] **Save your recovery key** (https://account.microsoft.com/devices/recoverykey, or print it).
      Changing BIOS settings can make Windows ask for it. Without it you lose Windows.
- [ ] Simplest: turn Device encryption **off** while you set up dual boot (or for good, if you don't need it).
      If you keep it on and Windows asks for the recovery key every time you start it from the
      Linux boot menu, start Windows from the laptop's boot-menu key instead (step 5).

## 3. Windows settings
- [ ] Turn off **Fast Startup**: Control Panel → Power Options → "Choose what the power buttons do" → uncheck *Turn on fast startup*.
      (Otherwise the Windows partition stays "locked" and Linux can't safely use it.)
- [ ] Fix the clock jumping between the two systems: in an admin terminal run
      `reg add "HKLM\System\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /d 1 /t REG_DWORD /f`

## 4. Make space
- [ ] Disk Management (`diskmgmt.msc`) → right-click C: → **Shrink Volume**.
      Give Arch **at least 100 GB, 150 GB+ if you'll use the Windows VM and Android emulators**
      (the VM disk alone can grow to 80 GB, and every WPILib version takes several GB).
- [ ] Leave the freed space **unallocated**. The Arch installer will use it.

## 5. BIOS / UEFI
- [ ] Find your laptop's keys for the **BIOS** and the **boot menu** (F2, F12, Esc, Del...).
- [ ] **Secure Boot**: easiest is to turn it off (it can be turned back on later with `sbctl`).
- [ ] **Virtualization** (Intel VT-x / AMD SVM) must be **on**: it's needed for the Android emulator and VMs.
      Check in Windows: Task Manager → Performance → CPU → "Virtualization: Enabled".
- [ ] Storage mode **RAID / Intel RST (VMD)**: leave it as it is. Linux has a driver for it, and changing it can stop
      Windows from starting. After booting the USB, run `lsblk`: your SSD should be there (`nvme0n1`).
      Only if it's missing, switch to **AHCI** (look up how to do this *without* breaking Windows first:
      it needs a safe-mode boot trick).

## 6. USB
- [ ] Download the ISO from https://archlinux.org/download/ and flash it with Rufus or Ventoy.

## 7. Installing with archinstall
Boot the USB (boot-menu key). Connect to Wi-Fi with `iwctl` → `station wlan0 connect "Your WiFi"` → `exit`,
then run `archinstall`. Most defaults are fine. These choices matter:

**Disk configuration → Partitioning → Manual partitioning** → pick your disk.
> ⚠️ **Don't** pick "Use a best-effort default partition layout": it **erases the whole disk, Windows included.**

You'll see the Windows partitions and the free space from step 4. **Don't touch the Windows partitions,**
including Windows' small EFI partition.
1. Select the **free space** → create a partition → size **1 GiB**, filesystem **fat32**,
   mount point **`/boot`**. (archinstall marks it as the boot partition by itself.)
   Arch gets its own boot partition because Windows' is often only 100 MB, too small for Linux.
2. Select the **remaining free space** → create a partition → use all of it, filesystem **btrfs**.
   Then select that partition → **Set subvolumes** → add these four, and **Mark as compressed**:

   | Subvolume name | Mount point |
   |---|---|
   | `@` | `/` |
   | `@home` | `/home` |
   | `@log` | `/var/log` |
   | `@pkg` | `/var/cache/pacman/pkg` |

   This is archinstall's usual btrfs layout. It keeps your files, logs and downloaded packages out of
   system snapshots. `install.sh` sets up the snapshots part.
3. Before you confirm, read the summary: **only the two new partitions** may be formatted.
   Not sure about anything here? Stop and ask before continuing. This is the one step that can wipe Windows.

**Bootloader → GRUB**, with:
- **Unified kernel images: Disabled.** When on, archinstall deletes the normal boot images, and the
  snapshot entries in the boot menu can't work without them.
- **Install to removable location: No.** GRUB then gets its own entry in the laptop's boot list.
  Otherwise the laptop usually keeps starting Windows directly.

Then:
- **Profile**: Desktop → Hyprland, or Minimal. `install.sh` installs the rest either way.
- **Audio**: pipewire. **Network**: NetworkManager.
- **Additional packages**: `git` (to download this repo).
- **User**: create yours with **sudo** (superuser) rights.

## 8. After install
- [ ] Boot into Arch and connect to Wi-Fi: `nmtui`.
- [ ] Get the dotfiles and preview what the install will do:
      `git clone https://github.com/Iker-Glz/dotFiles.git ~/dotFiles && cd ~/dotFiles && ./install.sh --dry-run --packages`
- [ ] Install: `./install.sh --packages`. It also turns on **os-prober**, so Windows appears in the GRUB menu,
      and adds GRUB entries for snapshots.
- [ ] **Reboot.** Check that the GRUB menu shows **Arch** and **Windows Boot Manager**.
      If Windows is missing, run `sudo grub-mkconfig -o /boot/grub/grub.cfg` and look for "Found Windows Boot Manager".
      If the menu looks broken, delete the `GRUB_THEME` line in `/etc/default/grub` and run that same command.
      If the laptop starts Windows directly, open the BIOS and move **GRUB** to the top of the boot order.
- [ ] `hyprctl configerrors` shows nothing.
- [ ] `snapper list` shows the "dotFiles install baseline" snapshot.
- [ ] Finish the TODO list in the README (git name/email, `gh auth login`, ...).
- [ ] If you turned BitLocker off, decide whether to turn it back on (see step 2).
