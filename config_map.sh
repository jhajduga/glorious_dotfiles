#!/usr/bin/env bash
# Shared mapping of dotfiles between $HOME and the repository.
# This file is sourced by backup.sh and install.sh.

set -euo pipefail

# Absolute path to the repo directory (where this file lives)
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Declare associative arrays for files and directories.
# Keys  = paths *inside repo* (relative to REPO_ROOT)
# Values = paths in $HOME (absolute)

declare -A FILE_MAP
declare -A DIR_MAP

#############################
# FILES (single files)
#############################

# zsh
FILE_MAP["shell/zsh/zshrc"]="$HOME/.zshrc"
FILE_MAP["shell/zsh/zprofile"]="$HOME/.zprofile"
FILE_MAP["shell/zsh/zshenv"]="$HOME/.zshenv"

# nano
FILE_MAP["editors/nano/nanorc"]="$HOME/.nanorc"

#############################
# DIRECTORIES
#############################

# oh-my-zsh custom (themes, plugins, etc.)
DIR_MAP["shell/zsh/oh-my-zsh-custom"]="$HOME/.oh-my-zsh/custom"

# nano extra config
DIR_MAP["editors/nano/config"]="$HOME/.config/nano"

# kitty terminal
DIR_MAP["terminal/kitty"]="$HOME/.config/kitty"

# yazi
DIR_MAP["desktop/yazi"]="$HOME/.config/yazi"

# rofi
DIR_MAP["desktop/rofi"]="$HOME/.config/rofi"

# XFCE (główne ustawienia)
DIR_MAP["desktop/xfce/xfce4"]="$HOME/.config/xfce4"

# XFCE (per-channel settings)
DIR_MAP["desktop/xfce/xfconf"]="$HOME/.config/xfconf/xfce-perchannel-xml"
