#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────
#  dotFiles installer
#
#  ./install.sh              -> symlink configs into ~/.config
#  ./install.sh --packages   -> install packages, then symlink
#  ./install.sh --dry-run    -> show what would happen, change nothing
#
#  Existing configs are MOVED to ./backup/<date>/ — never deleted.
# ──────────────────────────────────────────────────────────────────
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$DOTFILES/backup/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
INSTALL_PKGS=0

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

install_packages() {
    if [[ ! -f /etc/arch-release ]]; then
        warn "Not Arch Linux — skipping package install."
        return
    fi

    info "Updating system and installing official packages..."
    local wanted=() missing=()
    while read -r p; do
        if pacman -Si "$p" &>/dev/null; then wanted+=("$p"); else missing+=("$p"); fi
    done < <(read_list "$DOTFILES/packages/pacman.txt")
    (( ${#missing[@]} )) && warn "Not in official repos (will try AUR helper): ${missing[*]}"
    run sudo pacman -Syu --needed --noconfirm "${wanted[@]}"

    # AUR helper (yay). Installs it if missing.
    if ! command -v yay &>/dev/null; then
        info "Installing yay (AUR helper)..."
        local tmp; tmp="$(mktemp -d)"
        run git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && run makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi

    info "Installing AUR packages..."
    mapfile -t aur < <(read_list "$DOTFILES/packages/aur.txt")
    run yay -S --needed --noconfirm "${aur[@]}" "${missing[@]}"

    info "Enabling services..."
    run sudo systemctl enable --now NetworkManager.service
    run sudo systemctl enable --now bluetooth.service
    run sudo systemctl enable sddm.service
}

link() {   # link <source in repo> <target path>
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        echo "   ok       $dst"
        return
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
    info "Linking configs into ~/.config ..."
    for dir in "$DOTFILES"/config/*/; do
        dir="${dir%/}"
        link "$dir" "$HOME/.config/$(basename "$dir")"
    done

    # Wallpaper: use wallpapers/wallpaper.jpg if you add one to the repo
    if [[ -f "$DOTFILES/wallpapers/wallpaper.jpg" ]]; then
        link "$DOTFILES/wallpapers/wallpaper.jpg" "$HOME/Pictures/Wallpapers/wallpaper.jpg"
    else
        warn "No wallpapers/wallpaper.jpg in the repo yet — add one for hyprpaper/hyprlock."
    fi

    # Personal scripts -> ~/.local/bin
    for f in "$DOTFILES"/bin/*; do
        [[ -f "$f" ]] && link "$f" "$HOME/.local/bin/$(basename "$f")"
    done
    run mkdir -p "$HOME/Pictures/Screenshots"
}

(( INSTALL_PKGS )) && install_packages
link_configs

info "Done! Log out and pick 'Hyprland' at the login screen."
info "Inside Hyprland, run  hyprctl configerrors  to check for config problems."
