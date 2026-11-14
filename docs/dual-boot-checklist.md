# Dual-boot checklist (Windows + Arch)

Do these **in Windows, before** booting the Arch USB.

## 1. Back up
- [ ] Back up anything important (OneDrive / external drive). Partitioning mistakes happen.

## 2. BitLocker (very important)
Many Windows 11 laptops encrypt the disk by default.
- [ ] Check: Settings → Privacy & security → Device encryption (or `manage-bde -status` in an admin terminal).
- [ ] **Save your recovery key** (https://account.microsoft.com/devices/recoverykey or print it).
      Changing boot settings can make Windows ask for it — without it you lose Windows.
- [ ] Optional but safer: suspend/turn off BitLocker while you set up dual boot.

## 3. Windows settings
- [ ] Turn off **Fast Startup**: Control Panel → Power Options → "Choose what the power buttons do" → uncheck *Turn on fast startup*.
      (Otherwise the Windows partition stays "locked" and Linux can't safely mount it.)
- [ ] Fix the clock jumping between OSes: in an admin terminal run
      `reg add "HKLM\System\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /d 1 /t REG_DWORD /f`

## 4. Make space
- [ ] Disk Management (`diskmgmt.msc`) → right-click C: → **Shrink Volume**. 80–150 GB for Arch is comfortable
      (WPILib alone is ~3 GB, plus gradle caches).
- [ ] Leave the freed space **unallocated** — the Arch installer will use it.
- [ ] Note the size of the existing **EFI System Partition** (usually 100–260 MB). You'll reuse it.
      If it's only 100 MB, mount it at `/boot/efi` with GRUB (or `/efi` with systemd-boot+UKI) instead of `/boot`,
      so kernels don't fill it up.

## 5. BIOS / UEFI
- [ ] Find the key for the boot menu / BIOS on your laptop model (F2, F12, Esc, Del...).
- [ ] **Secure Boot**: easiest is to disable it. (Can be re-enabled later with `sbctl`.)
- [ ] If storage mode is **RAID / Intel RST**, Linux may not see the SSD → switch to **AHCI**
      (look up how to do this *without* breaking Windows first — it needs a safe-mode boot trick).

## 6. USB
- [ ] Download the ISO from https://archlinux.org/download/ and flash with Rufus or Ventoy.

## 7. Installing
- `archinstall` (included in the ISO) is fine and has a Hyprland profile. Pick:
  - bootloader **GRUB** (+ `os-prober`) or systemd-boot — both can show Windows
  - audio **pipewire**, network **NetworkManager**
  - your user with sudo
- Then: `git clone` this repo and run `./install.sh --packages`.

## 8. After install
- [ ] Windows appears in the boot menu? If using GRUB: `sudo pacman -S os-prober`, set `GRUB_DISABLE_OS_PROBER=false`
      in `/etc/default/grub`, then `sudo grub-mkconfig -o /boot/grub/grub.cfg`.
- [ ] `hyprctl configerrors` shows nothing.
