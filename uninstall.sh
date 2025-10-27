#!/usr/bin/env bash
set -euo pipefail
TS_PATTERN='*.bak-*'

restore_bak () {
  dest="$HOME/$1"
  if [[ -L "$dest" ]]; then
    rm -f -- "$dest"
  fi
  latest="$(ls -1t "${dest}".bak-* 2>/dev/null | head -n1 || true)"
  if [[ -n "$latest" ]]; then
    mv -f -- "$latest" "$dest"
    echo "↩ przywrócono $dest z $latest"
  else
    echo "x brak backupu dla $dest"
  fi
}

restore_bak ".zshrc"
restore_bak ".p10k.zsh"
restore_bak ".nanorc"
restore_bak ".config/rofi/config.rasi"
restore_bak ".config/rofi/themes"
restore_bak ".gitconfig"
restore_bak ".gitignore_global"
restore_bak ".config/bat/config"
restore_bak ".fdignore"
restore_bak ".ripgreprc"
restore_bak ".config/kitty/kitty.conf"
restore_bak ".config/Code - Insiders/User/settings.json"
restore_bak ".config/Code - Insiders/User/keybindings.json"
restore_bak ".config/htop/htoprc"
restore_bak ".config/mpv/mpv.conf"
restore_bak ".config/yazi/yazi.toml"
restore_bak ".config/xfce4/xfconf/xfce-perchannel-xml"
restore_bak ".config/picom.conf"
restore_bak ".config/mimeapps.list"

echo "✓ Uninstall zakończony."
