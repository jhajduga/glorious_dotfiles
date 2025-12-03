#!/usr/bin/env bash
# Install dotfiles by symlinking FROM repo (REPO_ROOT) TO $HOME.

set -euo pipefail

if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    echo "[-] Do NOT run this script as root. Exiting."
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/config_map.sh"

timestamp() {
    date +"%Y%m%d-%H%M%S"
}

echo "==> Installing dotfiles from repo: $REPO_ROOT"
echo

#############################
# FILES
#############################
for repo_rel in "${!FILE_MAP[@]}"; do
    repo_path="$REPO_ROOT/$repo_rel"
    target="${FILE_MAP[$repo_rel]}"

    if [ ! -e "$repo_path" ]; then
        echo "[SKIP] Repo file missing, cannot link: $repo_path"
        continue
    fi

    mkdir -p "$(dirname "$target")"

    # If target exists and is not a symlink to repo_path -> backup
    if [ -e "$target" ] || [ -L "$target" ]; then
        # If already the correct symlink, skip
        if [ -L "$target" ]; then
            resolved="$(readlink -f "$target" || true)"
            if [ "$resolved" = "$repo_path" ]; then
                echo "[OK]   File already linked: $target"
                continue
            fi
        fi

        backup_path="${target}.bak.$(timestamp)"
        echo "[BACKUP] $target -> $backup_path"
        mv "$target" "$backup_path"
    fi

    echo "[LINK] $target -> $repo_path"
    ln -s "$repo_path" "$target"
done

#############################
# DIRECTORIES
#############################
for repo_rel in "${!DIR_MAP[@]}"; do
    repo_dir="$REPO_ROOT/$repo_rel"
    target_dir="${DIR_MAP[$repo_rel]}"

    if [ ! -d "$repo_dir" ]; then
        echo "[SKIP] Repo directory missing, cannot link: $repo_dir"
        continue
    fi

    mkdir -p "$(dirname "$target_dir")"

    if [ -e "$target_dir" ] || [ -L "$target_dir" ]; then
        # If already the correct symlink, skip
        if [ -L "$target_dir" ]; then
            resolved="$(readlink -f "$target_dir" || true)"
            if [ "$resolved" = "$repo_dir" ]; then
                echo "[OK]   Directory already linked: $target_dir"
                continue
            fi
        fi

        backup_path="${target_dir}.bak.$(timestamp)"
        echo "[BACKUP] $target_dir -> $backup_path"
        mv "$target_dir" "$backup_path"
    fi

    echo "[LINK] $target_dir -> $repo_dir"
    ln -s "$repo_dir" "$target_dir"
done

echo
echo "==> Install completed. Restart your session / terminal to apply changes."
