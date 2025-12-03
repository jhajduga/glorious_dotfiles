#!/usr/bin/env bash
# Backup configs FROM $HOME to repo (REPO_ROOT), creating structure as needed.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/config_map.sh"

timestamp() {
    date +"%Y%m%d-%H%M%S"
}

have_rsync=1
if ! command -v rsync >/dev/null 2>&1; then
    have_rsync=0
    echo "[INFO] rsync not found, will fall back to cp -a for directories."
fi

echo "==> Backing up dotfiles from \$HOME to repo at: $REPO_ROOT"
echo

#############################
# FILES
#############################
for repo_rel in "${!FILE_MAP[@]}"; do
    target="${FILE_MAP[$repo_rel]}"
    repo_path="$REPO_ROOT/$repo_rel"

    if [ ! -e "$target" ]; then
        echo "[SKIP] File missing in HOME: $target -> not copied."
        continue
    fi

    # If target is a symlink pointing to repo, no need to copy
    if [ -L "$target" ]; then
        resolved="$(readlink -f "$target" || true)"
        if [ "$resolved" = "$repo_path" ]; then
            echo "[OK]   File already symlinked to repo, skipping copy: $target"
            continue
        fi
    fi

    mkdir -p "$(dirname "$repo_path")"

    # If repo file already exists, create a backup
    if [ -e "$repo_path" ] && [ ! -L "$repo_path" ]; then
        backup_path="${repo_path}.bak.$(timestamp)"
        echo "[WARN] Repo file exists, creating backup: $backup_path"
        mv "$repo_path" "$backup_path"
    fi

    echo "[CP]   $target -> $repo_path"
    cp -a "$target" "$repo_path"
done

#############################
# DIRECTORIES
#############################
for repo_rel in "${!DIR_MAP[@]}"; do
    target_dir="${DIR_MAP[$repo_rel]}"
    repo_dir="$REPO_ROOT/$repo_rel"

    if [ ! -d "$target_dir" ]; then
        echo "[SKIP] Directory missing in HOME: $target_dir -> not copied."
        continue
    fi

    mkdir -p "$repo_dir"

    if [ "$have_rsync" -eq 1 ]; then
        echo "[RSYNC] $target_dir/ -> $repo_dir/"
        rsync -a --delete "$target_dir"/ "$repo_dir"/
    else
        echo "[CPDIR] $target_dir/ -> $repo_dir/"
        # cp -a behaves differently (no --delete), but good enough fallback
        cp -a "$target_dir"/. "$repo_dir"/
    fi
done

echo
echo "==> Backup completed. Now you can review changes and commit them."
