#!/usr/bin/env bash
set -euo pipefail

# Defaults
REPO="${HOME}/glorious_dotfiles"
MODE="copy"        # copy|move
FORCE=0

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)   REPO="$2"; shift 2 ;;
    --force|-f) FORCE=1; shift ;;
    --move)   MODE="move"; shift ;;
    --help|-h)
      echo "Usage: $0 [--repo DIR] [--force] [--move]"
      exit 0 ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

echo "=== Dotfiles bootstrap ==="
echo "Repo:  ${REPO}"
echo "Mode:  ${MODE}   (use --move to move instead of copy)"
echo "Force: $FORCE    (use --force to overwrite existing in repo)"
echo

# Helpers
COPIED=()
SKIPPED=()
EXISTS=()
FAILED=()

ensure_dir() { mkdir -p -- "$1"; }

copy_item() {
  local src="$1" dest="$2"
  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ $FORCE -eq 1 ]]; then
      rm -rf -- "$dest"
    else
      EXISTS+=("$dest (already in repo)")
      return 0
    fi
  fi
  ensure_dir "$(dirname "$dest")"
  if [[ "$MODE" == "move" ]]; then
    mv -f -- "$src" "$dest" && COPIED+=("$dest  ← moved") || FAILED+=("$src → $dest")
  else
    if [[ -d "$src" ]]; then
      rsync -a -- "$src/" "$dest/" && COPIED+=("$dest/  ← copied dir") || FAILED+=("$src → $dest/")
    else
      install -m 0644 /dev/null "$dest" 2>/dev/null || true   # ensure file exists with perms
      cp -a -- "$src" "$dest" && COPIED+=("$dest  ← copied") || FAILED+=("$src → $dest")
    fi
  fi
}

add_file() {
  local src="$1" rel="$2"
  [[ -f "$src" ]] || { SKIPPED+=("$rel (missing)"); return; }
  copy_item "$src" "${REPO}/${rel}"
}

add_dir() {
  local src="$1" rel="$2"
  [[ -d "$src" ]] || { SKIPPED+=("$rel/ (missing)"); return; }
  copy_item "$src" "${REPO}/${rel}"
}

# Make root
ensure_dir "$REPO"

echo "→ Collecting existing configs from \$HOME …"

######## ZSH / P10K ########
add_file "${HOME}/.zshrc"          "zsh/.zshrc"
add_file "${HOME}/.p10k.zsh"       "zsh/.p10k.zsh"

######## NANO ########
add_file "${HOME}/.nanorc"         "nano/.nanorc"
# optional: vendored syntax pack if present
add_dir  "${HOME}/.nano/nanorc-pack" "nano/nanorc-pack"

######## ROFI ########
add_file "${HOME}/.config/rofi/config.rasi"      "rofi/config.rasi"
add_dir  "${HOME}/.config/rofi/themes"           "rofi/themes"
# If you used an alternate dir like ~/.config/rofi.jackie – grab it as well
add_dir  "${HOME}/.config/rofi.jackie"           "rofi/.legacy-rofi.jackie"

######## GIT ########
add_file "${HOME}/.gitconfig"       "git/.gitconfig"
add_file "${HOME}/.gitignore_global" "git/.gitignore_global"

######## BAT / FD / RG ########
add_file "${HOME}/.config/bat/config" "bat/config"
add_file "${HOME}/.fdignore"           "fd/.fdignore"
add_file "${HOME}/.ripgreprc"          "rg/.ripgreprc"

######## KITTY ########
add_file "${HOME}/.config/kitty/kitty.conf" "kitty/kitty.conf"

######## CODE - INSIDERS ########
add_file "${HOME}/.config/Code - Insiders/User/settings.json"   "code-insiders/settings.json"
add_file "${HOME}/.config/Code - Insiders/User/keybindings.json" "code-insiders/keybindings.json"

######## HTOP / MPV / YAZI ########
add_file "${HOME}/.config/htop/htoprc"    "htop/htoprc"
add_file "${HOME}/.config/mpv/mpv.conf"   "mpv/mpv.conf"
add_file "${HOME}/.config/yazi/yazi.toml" "yazi/yazi.toml"

######## XFCE (opcjonalnie) ########
add_dir  "${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml" "xfce4/xfconf/xfce-perchannel-xml"

######## MISC (z Twojej listy) ########
add_file "${HOME}/.config/picom.conf"     "misc/picom.conf"
add_file "${HOME}/.config/mimeapps.list"  "misc/mimeapps.list"
add_dir  "${HOME}/.config/eww"            "eww"
add_dir  "${HOME}/.config/fastfetch"      "fastfetch"
add_dir  "${HOME}/.config/kitty"          "kitty"             # full dir as backup
add_dir  "${HOME}/.config/yazi"           "yazi"              # full dir as backup
add_dir  "${HOME}/.config/plank"          "plank"
add_dir  "${HOME}/.config/htop"           "htop"              # full dir as backup
add_dir  "${HOME}/.config/bat"            "bat"               # full dir as backup

######## NICE-TO-HAVE FROM YOUR LIST (only if present) ########
add_dir  "${HOME}/.config/FreeCAD"               "FreeCAD"
add_dir  "${HOME}/.config/GIMP"                  "GIMP"
add_dir  "${HOME}/.config/inkscape"              "inkscape"
add_dir  "${HOME}/.config/mpv"                   "mpv"
add_dir  "${HOME}/.config/kitty"                 "kitty"
add_dir  "${HOME}/.config/yay"                   "yay"
add_dir  "${HOME}/.config/yazi"                  "yazi"
# Add more app dirs here as you like, the script will skip missing ones.

echo
echo "=== SUMMARY ==="
echo "Created/updated in repo: ${REPO}"
echo

if [[ ${#COPIED[@]} -gt 0 ]]; then
  echo "✔ COPIED (${#COPIED[@]}):"
  printf '  - %s\n' "${COPIED[@]}"
  echo
fi

if [[ ${#EXISTS[@]} -gt 0 ]]; then
  echo "• ALREADY IN REPO (skipped, use --force to overwrite) (${#EXISTS[@]}):"
  printf '  - %s\n' "${EXISTS[@]}"
  echo
fi

if [[ ${#SKIPPED[@]} -gt 0 ]]; then
  echo "○ MISSING ON SYSTEM (not found) (${#SKIPPED[@]}):"
  printf '  - %s\n' "${SKIPPED[@]}"
  echo
fi

if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "✖ FAILED (${#FAILED[@]}):"
  printf '  - %s\n' "${FAILED[@]}"
  echo
fi

echo "=== REPO TREE ==="
if command -v tree >/dev/null 2>&1; then
  (cd "$REPO" && tree -a -I '.git')
else
  (cd "$REPO" && find . -mindepth 1 | sort)
fi

echo
echo "Done."
