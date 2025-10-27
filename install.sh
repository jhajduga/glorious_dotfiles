#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
HOST="$(hostname)"

backup_and_link () {
  src="$REPO/$1"        # ścieżka w repo (relatywna do REPO)
  dest="$HOME/$2"       # docelowa w $HOME
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    cp -a -- "$dest" "${dest}.bak-${TS}" || true
  fi
  ln -snf -- "$src" "$dest"
  echo "→ $dest → $src"
}

echo "== Linkowanie (wspólne) =="

# Zsh / P10K
backup_and_link "zsh/.zshrc"             ".zshrc"
backup_and_link "zsh/.p10k.zsh"          ".p10k.zsh"

# Nano
backup_and_link "nano/.nanorc"           ".nanorc"
# (opcjonalnie) pakiet syntaksów:
# backup_and_link "nano/nanorc-pack"     ".nano/nanorc-pack"

# Rofi
backup_and_link "rofi/config.rasi"       ".config/rofi/config.rasi"
backup_and_link "rofi/themes"            ".config/rofi/themes"

# Git
backup_and_link "git/.gitconfig"         ".gitconfig"
backup_and_link "git/.gitignore_global"  ".gitignore_global"

# bat / fd / rg
backup_and_link "bat/config"             ".config/bat/config"
backup_and_link "fd/.fdignore"           ".fdignore"
backup_and_link "rg/.ripgreprc"          ".ripgreprc"

# Kitty
backup_and_link "kitty/kitty.conf"       ".config/kitty/kitty.conf"

# VS Code - Insiders
backup_and_link "code-insiders/settings.json"  ".config/Code - Insiders/User/settings.json"
backup_and_link "code-insiders/keybindings.json" ".config/Code - Insiders/User/keybindings.json"

# htop / mpv / yazi
backup_and_link "htop/htoprc"            ".config/htop/htoprc"
backup_and_link "mpv/mpv.conf"           ".config/mpv/mpv.conf"
backup_and_link "yazi/yazi.toml"         ".config/yazi/yazi.toml"

# XFCE (opcjonalnie)
# backup_and_link "xfce4/xfconf/xfce-perchannel-xml" ".config/xfce4/xfconf/xfce-perchannel-xml"

# Misc
backup_and_link "misc/picom.conf"        ".config/picom.conf"
backup_and_link "misc/mimeapps.list"     ".config/mimeapps.list"

# Host overrides
if [[ -d "$REPO/host.d/$HOST" ]]; then
  echo "== Host overrides ($HOST) =="
  while IFS= read -r -d '' f; do
    rel="${f#"$REPO/host.d/$HOST/"}"
    backup_and_link "host.d/$HOST/$rel" "$rel"
  done < <(find "$REPO/host.d/$HOST" -type f -print0)
fi

echo "✓ Gotowe."
