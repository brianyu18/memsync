#!/usr/bin/env bash
# Symlink-install: link entries from this repo into ~/.claude/.
# Edits to ~/.claude/<item> transparently edit the repo file.
# Idempotent: re-running is safe and won't accumulate backups.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.claude"
STAMP="$(date +%Y%m%d%H%M%S)"

mkdir -p "$DEST"

link_with_backup() {
    local src="$1" dst="$2"
    [[ -e "$src" ]] || return 0  # nothing in repo to link, skip silently

    if [[ -L "$dst" ]]; then
        # already a symlink — just re-point (no backup needed)
        ln -sfn "$src" "$dst"
        echo "  relinked: $dst"
    elif [[ -e "$dst" ]]; then
        # real file/dir already there — back up once, then symlink
        local bak="${dst}.bak.${STAMP}"
        mv "$dst" "$bak"
        ln -s "$src" "$dst"
        echo "  backed up $dst -> $bak"
        echo "  symlinked: $dst"
    else
        ln -s "$src" "$dst"
        echo "  symlinked: $dst"
    fi
}

echo "Installing Claude config from $REPO into $DEST..."

# Top-level files and directories
link_with_backup "$REPO/skills"                "$DEST/skills"
link_with_backup "$REPO/CLAUDE.md"             "$DEST/CLAUDE.md"
link_with_backup "$REPO/settings.json"         "$DEST/settings.json"
link_with_backup "$REPO/statusline-command.sh" "$DEST/statusline-command.sh"
link_with_backup "$REPO/commands"              "$DEST/commands"
link_with_backup "$REPO/agents"                "$DEST/agents"
link_with_backup "$REPO/keybindings.json"      "$DEST/keybindings.json"

# Per-project memory: $REPO/memory/<encoded>/ -> ~/.claude/projects/<encoded>/memory
if [[ -d "$REPO/memory" ]]; then
    mkdir -p "$DEST/projects"
    for project_path in "$REPO/memory"/*/; do
        [[ -d "$project_path" ]] || continue
        encoded="$(basename "$project_path")"
        mkdir -p "$DEST/projects/$encoded"
        link_with_backup "$REPO/memory/$encoded" "$DEST/projects/$encoded/memory"
    done
fi

echo ""
echo "Done."
echo "Plugins listed in settings.json auto-install on first 'claude' launch."
