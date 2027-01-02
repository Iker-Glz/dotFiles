#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────
#  dotFiles installer
#
#  ./install.sh              -> link configs into ~/.config and ~
#  ./install.sh --packages   -> install packages + set up the system, then link
#  ./install.sh --dry-run    -> show what would happen, change nothing
#
#  Existing configs are MOVED to ./backup/<date>/, never deleted.
#  Safe to run again: anything already done is skipped.
# ──────────────────────────────────────────────────────────────────
set -euo pipefail
shopt -s nullglob

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$DOTFILES/backup/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
INSTALL_PKGS=0
USES_GRUB=0          # set by detect_grub
USER="${USER:-$(id -un)}"

for arg in "$@"; do
    case "$arg" in
        --packages) INSTALL_PKGS=1 ;;
        --dry-run)  DRY_RUN=1 ;;
        -h|--help)  sed -n '3,10p' "$0"; exit 0 ;;
        *) echo "Unknown option: $arg"; exit 1 ;;
    esac
done

info() { printf '\e[1;34m::\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m!!\e[0m %s\n' "$*"; }
run()  { if (( DRY_RUN )); then echo "   [dry-run] $*"; else "$@"; fi; }

# Read a package list, dropping comments and blank lines
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"; }

is_arch() { [[ -f /etc/arch-release ]]; }

# ══════════════════════════════════════════════════════════════════
#  Packages
# ══════════════════════════════════════════════════════════════════
ensure_yay() {
    if command -v yay &>/dev/null; then return 0; fi
    info "Installing yay (AUR helper)..."
    local tmp; tmp="$(mktemp -d)"
    run git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    if (( ! DRY_RUN )); then (cd "$tmp/yay-bin" && makepkg -si --noconfirm); fi
    rm -rf "$tmp"
}

install_gpu_drivers() {
    if ! command -v lspci &>/dev/null; then
        warn "lspci not found, skipping GPU drivers."
        return 0
    fi
    local gpus; gpus="$(lspci | grep -Ei 'vga|3d controller|display controller' || true)"
    local pkgs=(libva-utils)    # `vainfo` tells you if video acceleration works

    if grep -qi 'intel' <<<"$gpus"; then
        info "Intel GPU found -> video acceleration + Vulkan drivers"
        pkgs+=(intel-media-driver vulkan-intel)
    fi
    if grep -qiE '\[AMD/ATI\]|radeon' <<<"$gpus"; then
        info "AMD GPU found -> video acceleration + Vulkan drivers"
        pkgs+=(vulkan-radeon)
        # On current Arch, AMD video acceleration is part of mesa; older setups had a separate package
        if pacman -Si libva-mesa-driver &>/dev/null; then pkgs+=(libva-mesa-driver); fi
    fi
    if grep -qi 'nvidia' <<<"$gpus"; then
        warn "NVIDIA GPU found: it needs extra setup and the right driver depends on the card. Read:"
        warn "  https://wiki.hypr.land/nvidia/   and   https://wiki.archlinux.org/title/NVIDIA"
        pkgs+=(libva-nvidia-driver)
    fi
    run sudo pacman -S --needed --noconfirm "${pkgs[@]}"
}

install_packages() {
    if ! is_arch; then
        warn "Not Arch Linux, skipping package install."
        return 0
    fi

    info "Updating the system and installing official packages..."
    local wanted=() missing=() p
    while read -r p; do
        if pacman -Si "$p" &>/dev/null; then wanted+=("$p"); else missing+=("$p"); fi
    done < <(read_list "$DOTFILES/packages/pacman.txt")
    if (( ${#missing[@]} )); then
        warn "Not in the official repos (will look in the AUR): ${missing[*]}"
    fi
    info "pacman will ask you to confirm. If it asks to replace or remove a conflicting package, 'y' is normally right."
    run sudo pacman -Syu --needed "${wanted[@]}"

    install_gpu_drivers
    ensure_yay

    info "Installing AUR packages..."
    local aur=() skipped=()
    while read -r p; do
        [[ -z $p ]] && continue
        if ! command -v yay &>/dev/null || yay -Si "$p" &>/dev/null; then aur+=("$p"); else skipped+=("$p"); fi
    done < <(read_list "$DOTFILES/packages/aur.txt"; printf '%s\n' "${missing[@]}")
    if (( ${#skipped[@]} )); then
        warn "Not found in the AUR either, skipped: ${skipped[*]}"
    fi
    if (( ${#aur[@]} )); then
        run yay -S --needed --noconfirm "${aur[@]}" \
            || warn "Some AUR packages failed to build. Run ./install.sh --packages again later."
    fi
}

# ══════════════════════════════════════════════════════════════════
#  System setup (services, groups, shell, snapshots)
# ══════════════════════════════════════════════════════════════════
# Is GRUB the boot loader, with its menu in /boot/grub? archinstall mounts /boot
# readable by root only, so a plain [[ -d /boot/grub ]] would wrongly say no.
detect_grub() {
    pacman -Q grub &>/dev/null || return 0
    if (( DRY_RUN )) || sudo test -f /boot/grub/grub.cfg; then
        USES_GRUB=1
    else
        warn "GRUB is installed but its menu isn't in /boot/grub: set up os-prober and grub-btrfs by hand."
    fi
}

setup_snapshots() {
    if [[ "$(findmnt -no FSTYPE / 2>/dev/null)" != "btrfs" ]]; then
        info "Your / isn't btrfs, skipping snapshots (see docs/dual-boot-checklist.md)."
        return 0
    fi
    if ! command -v snapper &>/dev/null && (( ! DRY_RUN )); then
        warn "snapper isn't installed, skipping snapshots."
        return 0
    fi

    if [[ -f /etc/snapper/configs/root ]]; then
        info "snapper is already set up for /."
    else
        info "Setting up snapper (automatic snapshots of /)..."
        if findmnt -n /.snapshots &>/dev/null; then
            # An @.snapshots subvolume is already mounted here (older archinstall layouts and
            # many guides make one), but snapper wants to create its own. The Arch wiki's fix:
            # https://wiki.archlinux.org/title/Snapper#Configuration_of_snapper_and_mount_point
            if ! findmnt -sn /.snapshots &>/dev/null; then
                warn "/.snapshots is mounted but not in /etc/fstab, not touching it. Set up snapper by hand."
                return 0
            fi
            if (( ! DRY_RUN )) && [[ -n "$(sudo ls -A /.snapshots)" ]]; then
                warn "/.snapshots already has files in it, not touching it. Set up snapper by hand."
                return 0
            fi
            run sudo umount /.snapshots
            run sudo rmdir /.snapshots
            run sudo snapper -c root create-config /
            run sudo btrfs subvolume delete /.snapshots
            run sudo mkdir /.snapshots
            run sudo mount /.snapshots          # mounts @.snapshots again (from /etc/fstab)
            run sudo chmod 750 /.snapshots
        elif [[ -e /.snapshots ]]; then
            warn "/.snapshots exists but isn't a mount point, not touching it. Set up snapper by hand."
            return 0
        else
            run sudo snapper -c root create-config /
        fi
        # Keep it small: no hourly snapshots, just the ones snap-pac takes around updates
        run sudo snapper -c root set-config TIMELINE_CREATE=no NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=5
    fi
    run sudo systemctl enable --now snapper-cleanup.timer

    # GRUB can list snapshots in the boot menu, so a broken update is one reboot away from fixed
    if (( USES_GRUB )); then
        info "GRUB found: adding snapshots to the boot menu (grub-btrfs)..."
        run sudo pacman -S --needed --noconfirm grub-btrfs inotify-tools
        run sudo systemctl enable --now grub-btrfsd.service   # setup_grub rebuilds the menu after this
    else
        warn "Not using GRUB: snapshots still work, but you can't boot into one from the menu."
    fi

    if (( ! DRY_RUN )); then
        sudo snapper -c root create -d "dotFiles install baseline" || true
    fi
}

# VM disks (tens of GB) must not live inside the snapshots of /: every snapshot
# would keep old copies of the disk and slowly fill the drive. A separate
# subvolume is left out of snapshots; copy-on-write off is faster for VM disks.
setup_vm_storage() {
    local dir=/var/lib/libvirt/images
    [[ -d /var/lib/libvirt ]] || return 0                     # libvirt not installed
    [[ "$(findmnt -no FSTYPE -T /var/lib/libvirt 2>/dev/null)" == "btrfs" ]] || return 0
    if [[ -d "$dir" && "$(stat -c %i "$dir")" == 256 ]]; then  # inode 256 = already a subvolume
        return 0
    fi
    if [[ -d "$dir" ]] && (( ! DRY_RUN )) && [[ -n "$(sudo find "$dir" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
        warn "$dir already has VM disks in it, not touching it (see docs/virtual-machines.md)."
        return 0
    fi
    info "Keeping VM disks out of snapshots ($dir becomes its own btrfs subvolume)..."
    if [[ -d "$dir" ]]; then run sudo rmdir "$dir"; fi
    run sudo btrfs subvolume create "$dir"
    run sudo chmod 711 "$dir"
    if command -v chattr &>/dev/null; then
        run sudo chattr +C "$dir"                               # no copy-on-write for new VM disks
    fi
}

# Write an option in /etc/default/grub. Arch has most of them there already, but commented out
set_grub() {   # set_grub <option> <value>
    if grep -q "$1=" /etc/default/grub; then
        run sudo sed -i "s|^#\?[[:space:]]*$1=.*|$1=$2|" /etc/default/grub
    else
        run sudo sh -c "echo '$1=$2' >> /etc/default/grub"
    fi
}

# The Catppuccin look of the boot menu. It goes next to the menu, in /boot, because GRUB can always read that
setup_grub_theme() {
    local theme=catppuccin-mocha-grub-theme tmp
    if grep -q '^GRUB_THEME=' /etc/default/grub; then return 0; fi     # it's there already, or you chose another one
    info "GRUB: Catppuccin look for the boot menu..."
    tmp="$(mktemp -d)"
    if run git clone --quiet --depth 1 https://github.com/catppuccin/grub.git "$tmp/grub" \
        && run sudo mkdir -p /boot/grub/themes \
        && run sudo cp -r "$tmp/grub/src/$theme" /boot/grub/themes/; then
        set_grub GRUB_THEME "\"/boot/grub/themes/$theme/theme.txt\""
    else
        warn "Couldn't get the GRUB theme, so the menu keeps its normal look. Run ./install.sh --packages again later."
    fi
    rm -rf "$tmp"
}

# GRUB: Arch ships os-prober switched off, so Windows would be missing from
# the boot menu. Turn it on, then rebuild the menu (this also adds the
# snapshot entries from grub-btrfs).
setup_grub() {
    if (( ! USES_GRUB )) || [[ ! -f /etc/default/grub ]]; then return 0; fi
    if ! grep -q '^GRUB_DISABLE_OS_PROBER=false' /etc/default/grub; then
        info "GRUB: turning on os-prober so Windows shows up in the boot menu..."
        set_grub GRUB_DISABLE_OS_PROBER false
    fi
    setup_grub_theme
    info "Rebuilding the GRUB boot menu..."
    run sudo grub-mkconfig -o /boot/grub/grub.cfg
}

# 2027 robots are found by name: robot.local. avahi looks up names like that on the network,
# and every program can use them once /etc/nsswitch.conf says "mdns4_minimal". (The 4 is for
# IPv4, which is what robots use. Without it, programs can wait for an IPv6 answer that never comes.)
# https://wiki.archlinux.org/title/Avahi#Hostname_resolution
setup_robot_names() {
    run sudo systemctl enable --now avahi-daemon.service
    if ! grep -qE '^hosts:.*mdns' /etc/nsswitch.conf; then
        info "Letting programs find the robot by its name (robot.local)..."
        # It goes right before the normal lookups (resolve or dns) and only answers .local names
        run sudo sed -i -E '/^hosts:/ s/\b(resolve|dns)\b/mdns4_minimal [NOTFOUND=return] \1/' /etc/nsswitch.conf
    fi
    if systemctl is-active --quiet systemd-resolved.service; then
        warn "systemd-resolved is running and can get in the way of robot.local. If that name doesn't work, read:"
        warn "  https://wiki.archlinux.org/title/Avahi#systemd-resolved_prevents_nss-mdns_from_working"
    fi
}

# The look of the login screen. It only writes this file if it isn't there, so you can change it later
setup_login_theme() {
    local theme=catppuccin-mocha-blue conf=/etc/sddm.conf.d/theme.conf
    if [[ -f $conf ]]; then return 0; fi
    if (( ! DRY_RUN )) && [[ ! -d /usr/share/sddm/themes/$theme ]]; then
        warn "The Catppuccin login screen isn't installed, so it keeps its normal look. Run ./install.sh --packages again later."
        return 0
    fi
    info "Login screen: Catppuccin look..."
    run sudo mkdir -p /etc/sddm.conf.d
    run sudo sh -c "printf '%s\n' '[Theme]' 'Current=$theme' 'CursorTheme=Bibata-Modern-Ice' 'CursorSize=24' > $conf"
}

setup_system() {
    if ! is_arch; then return 0; fi

    info "Enabling services..."
    run sudo systemctl enable --now NetworkManager.service
    run sudo systemctl enable --now bluetooth.service
    run sudo systemctl enable sddm.service                 # login screen (starts next boot)
    run sudo systemctl enable --now libvirtd.service       # virtual machines
    setup_login_theme
    setup_robot_names

    # kvm: fast Android emulator + VMs.  libvirt: use virt-manager without a password
    local g
    for g in kvm libvirt; do
        if getent group "$g" >/dev/null && ! id -nG "$USER" | grep -qw "$g"; then
            info "Adding $USER to the $g group..."
            run sudo usermod -aG "$g" "$USER"
        fi
    done

    # The default VM network (NAT) starts automatically
    if (( ! DRY_RUN )) && command -v virsh &>/dev/null; then
        sudo virsh net-autostart default >/dev/null 2>&1 || true
        sudo virsh net-start default >/dev/null 2>&1 || true
    fi

    # Rootless podman (used by distrobox) needs a range of sub-user IDs
    if ! grep -q "^$USER:" /etc/subuid 2>/dev/null; then
        info "Giving $USER sub-user IDs for podman/distrobox..."
        run sudo usermod --add-subuids 100000-165535 --add-subgids 100000-165535 "$USER"
    fi

    # zsh as your default shell
    if command -v zsh &>/dev/null && [[ "$(getent passwd "$USER" | cut -d: -f7)" != */zsh ]]; then
        info "Making zsh your default shell..."
        run sudo chsh -s "$(command -v zsh)" "$USER"
    fi

    detect_grub
    setup_snapshots
    setup_vm_storage
    setup_grub
}

# ══════════════════════════════════════════════════════════════════
#  Linking configs
# ══════════════════════════════════════════════════════════════════
link() {   # link <source in repo> <target path>
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        echo "   ok       $dst"
        return 0
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        run mkdir -p "$BACKUP"
        run mv "$dst" "$BACKUP/"
        echo "   backup   $dst -> $BACKUP/"
    fi
    run mkdir -p "$(dirname "$dst")"
    run ln -s "$src" "$dst"
    echo "   linked   $dst"
}

link_configs() {
    local item
    info "Linking configs into ~/.config ..."
    for item in "$DOTFILES"/config/*; do
        link "$item" "$HOME/.config/$(basename "$item")"
    done

    info "Linking home files (~/.zshrc) ..."
    for item in "$DOTFILES"/home/.[!.]* "$DOTFILES"/home/*; do
        link "$item" "$HOME/$(basename "$item")"
    done

    # hyprpaper.conf (desktop) and hyprlock.conf (lock screen) choose which one to show
    info "Linking wallpapers into ~/Pictures/Wallpapers ..."
    for item in "$DOTFILES"/wallpapers/*; do
        link "$item" "$HOME/Pictures/Wallpapers/$(basename "$item")"
    done

    # My scripts -> ~/.local/bin
    for item in "$DOTFILES"/bin/*; do
        [[ -x "$item" ]] || run chmod +x "$item"           # scripts added from Windows may not be marked executable
        link "$item" "$HOME/.local/bin/$(basename "$item")"
    done
    run mkdir -p "$HOME/Pictures/Screenshots"
}

# ══════════════════════════════════════════════════════════════════
#  Per-user settings that can't be a symlink
# ══════════════════════════════════════════════════════════════════
# The look of GTK apps. What you've already chosen stays (to change it, open nwg-look)
set_gtk() {   # set_gtk <option> <value>
    if [[ -n "$(dconf read "/org/gnome/desktop/interface/$1")" ]]; then return 0; fi
    info "GTK apps: $1 = $2..."
    run dconf write "/org/gnome/desktop/interface/$1" "'$2'" \
        || warn "Couldn't set it. Run ./install.sh again from kitty, inside Hyprland."
}

set_btop() {   # set_btop <option> <value>
    local conf="$HOME/.config/btop/btop.conf"
    if (( DRY_RUN )); then return 0; fi
    mkdir -p "$(dirname "$conf")"
    if grep -qs "^$1 *=" "$conf"; then
        sed -i "s/^$1 *=.*/$1 = $2/" "$conf"
    else
        echo "$1 = $2" >> "$conf"
    fi
}

setup_user() {
    # Your name/email live here, so `git config --global` never writes into this repo
    if [[ ! -e "$HOME/.gitconfig" ]]; then
        info "Creating ~/.gitconfig for your personal git name/email..."
        if (( ! DRY_RUN )); then
            printf '%s\n' "# Personal git settings (name, email). Shared settings: ~/.config/git/config" > "$HOME/.gitconfig"
        fi
    fi

    # Chrome opens links, Thunar opens folders (stops VS Code from grabbing "open folder"). "imv-dir" is imv, but
    # the arrows also go to the other photos of the folder
    if command -v xdg-mime &>/dev/null; then
        info "Default apps: Chrome for links, Thunar for folders, imv for photos, mpv for videos..."
        run xdg-mime default google-chrome.desktop x-scheme-handler/http x-scheme-handler/https text/html
        run xdg-mime default thunar.desktop inode/directory
        run xdg-mime default imv-dir.desktop image/png image/jpeg image/gif image/bmp image/tiff
        run xdg-mime default mpv.desktop video/mp4 video/x-matroska video/webm video/quicktime video/x-msvideo video/mpeg
    fi

    # GTK apps (Thunar, the volume mixer...) in dark, with the Papirus icons. Hyprland tells them the cursor by
    # itself (XCURSOR_THEME in hyprland.lua)
    if command -v dconf &>/dev/null; then
        set_gtk gtk-theme adw-gtk3-dark
        set_gtk color-scheme prefer-dark
        set_gtk icon-theme Papirus-Dark
    fi

    # VS Code can't detect the keyring on Hyprland by itself, so tell it which one to use
    local argv="$HOME/.vscode/argv.json"
    if ! { [[ -f $argv ]] && grep -q '"password-store"' "$argv"; }; then
        info "VS Code: save logins in the keyring (password-store = gnome-libsecret)..."
        if (( ! DRY_RUN )); then
            mkdir -p "$HOME/.vscode"
            if [[ -f $argv ]]; then
                sed -i '0,/{/s//{\n\t"password-store": "gnome-libsecret",/' "$argv"
            else
                printf '{\n\t"password-store": "gnome-libsecret"\n}\n' > "$argv"
            fi
        fi
    fi

    # VS Code: Catppuccin colours, unless you chose others
    run "$DOTFILES/bin/code-theme" || warn "Couldn't set the colours of VS Code. Run code-theme later."

    # btop rewrites its settings when it closes, so they aren't in the repo (see .gitignore), and these two go here.
    # It paints a solid background over kitty's see-through one, unless you tell it not to
    local btop="$HOME/.config/btop/btop.conf"
    if ! grep -qis '^theme_background *= *false' "$btop"; then
        info "btop: see-through background, like the rest of kitty..."
        set_btop theme_background false
    fi
    # The colours are in config/btop/themes. If you chose others in btop, they stay
    if ! grep -qs '^color_theme' "$btop" || grep -qs '^color_theme *= *"Default"' "$btop"; then
        info "btop: Catppuccin colours..."
        set_btop color_theme '"catppuccin_mocha"'
    fi

    # Your projects folder: new kitty windows open in it (see the end of home/.zshrc)
    if [[ ! -d "$HOME/XD" && ! -d "$HOME/xd" ]]; then
        info "Creating ~/XD for your projects..."
        run mkdir "$HOME/XD"
    fi
}

# ══════════════════════════════════════════════════════════════════
if (( INSTALL_PKGS )); then
    install_packages
    setup_system
fi
link_configs
setup_user

info "Done!"
if (( INSTALL_PKGS )); then
    info "Reboot now: new groups (kvm, libvirt), zsh and the login screen apply after a reboot."
fi
info "Then pick 'Hyprland' at the login screen. Check the config with:  hyprctl configerrors"
if (( INSTALL_PKGS )); then
    info "Last step, in a terminal: get WPILib, the FIRST Driver Station, Choreo and WPI Emulator with:  frc-install"
fi
