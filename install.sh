#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
BOLD='\033[1m'
RESET='\033[0m'

info() { echo -e "${BOLD}[+] $*${RESET}"; }
ok()   { echo -e "${GREEN}[✓] $*${RESET}"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIM_REPO="https://gitlab.inria.fr/mondonna/vim.git"
USER_ONLY=false

# --- Arguments ---
for arg in "$@"; do
    case "$arg" in
        --user) USER_ONLY=true ;;
        *) echo "Option inconnue : $arg"; exit 1 ;;
    esac
done

# --- Paquets officiels + Ghostty (nécessite sudo) ---
if [ "$USER_ONLY" = false ]; then
    info "Installation des paquets officiels..."
    sudo apt-get update -qq
    sudo apt-get install -y htop neovim curl gnupg lsb-release git
    ok "htop, neovim, git installés"

    info "Ajout du repo debian.griffo.io (Ghostty)..."
    curl -sS https://debian.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc \
        | sudo gpg --dearmor --yes -o /etc/apt/trusted.gpg.d/debian.griffo.io.gpg

    echo "deb https://debian.griffo.io/apt $(lsb_release -sc) main" \
        | sudo tee /etc/apt/sources.list.d/debian.griffo.io.list > /dev/null

    sudo apt-get update -qq
    sudo apt-get install -y ghostty
    ok "Ghostty installé"
else
    info "Mode --user : étapes sudo ignorées (paquets, repo)"
fi

# --- Config Ghostty ---
info "Configuration de Ghostty..."
mkdir -p "$HOME/.config/ghostty"
GHOSTTY_CONF="$HOME/.config/ghostty/config"

if [ -f "$GHOSTTY_CONF" ] && [ ! -L "$GHOSTTY_CONF" ]; then
    echo "  config existante détectée, sauvegarde → ${GHOSTTY_CONF}.bak"
    cp "$GHOSTTY_CONF" "${GHOSTTY_CONF}.bak"
fi

ln -sf "$SCRIPT_DIR/ghostty.config" "$GHOSTTY_CONF"
ok "Config Ghostty liée (~/.config/ghostty/config → $SCRIPT_DIR/ghostty.config)"

# --- Config vim/neovim ---
info "Installation de la config vim/neovim..."
if [ -d "$HOME/.vim" ]; then
    echo "  ~/.vim existe déjà, mise à jour (git pull)..."
    git -C "$HOME/.vim" pull --ff-only
else
    git clone "$VIM_REPO" "$HOME/.vim"
fi

bash "$HOME/.vim/install.sh"
ok "Config vim/neovim installée"

echo ""
ok "Tout est installé. Bonne session !"
