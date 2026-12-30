#!/bin/bash

# ============================================================================
# The browser version for kuhy.duckdns.org/apps, into build/site. Nothing here
# knows the game: any Godot repo can copy this file, web/site/ and the "Site"
# preset (export_presets.cfg).
#   index.html  web/site/index.html: a frame that holds game.html and turns it
#               on a portrait phone
#   game.html   the export, in the shell web/site/shell.html
# A repo's own steps go in these optional scripts:
#   scripts/site_app_prepare.sh        before the export (render, mount)
#   scripts/site_app_post.sh <dir>     after it (rework the output)
# ============================================================================

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT
readonly OUT="$ROOT/build/site"
readonly LOG="$ROOT/build/site_export.log"

# One place in the board's build queue for the whole build, so the timeouts
# below count only godot's own time and never the wait (scripts/lib/common.sh).
if [[ -r "$ROOT/scripts/lib/common.sh" ]]; then
    # shellcheck source=scripts/lib/common.sh
    source "$ROOT/scripts/lib/common.sh"
    hold_build_lock "$0" "$@"
fi

export_site() {
    # Import in its own call first: an export of an un-imported tree lies with exit 0.
    timeout 300 godot --headless --path "$ROOT" --import >/dev/null 2>&1 || true
    timeout 300 godot --headless --path "$ROOT" \
        --export-release Site "$OUT/game.html" >"$LOG" 2>&1 || true
    if grep -qE '^(ERROR|SCRIPT ERROR)' "$LOG" || [[ ! -s "$OUT/game.pck" ]]; then
        grep -E '^(ERROR|SCRIPT ERROR)' "$LOG" | head -5 >&2 || true
        echo "build_site_app: export failed (log $LOG)" >&2
        exit 1
    fi
}

# The frame page, titled after the project, and the loading picture.
add_pages() {
    local title
    title="$(sed -n 's/^config\/name="\(.*\)"$/\1/p' "$ROOT/project.godot")"
    sed "s|__TITLE__|${title//|/ }|g" "$ROOT/web/site/index.html" >"$OUT/index.html"
    cp "$ROOT/web/site/loading.svg" "$OUT/loading.svg"
}

main() {
    command -v godot >/dev/null || {
        echo "build_site_app: godot not found" >&2
        exit 1
    }
    rm -rf "$OUT"
    mkdir -p "$OUT"
    : >"$ROOT/build/.gdignore"
    if [[ -x "$ROOT/scripts/site_app_prepare.sh" ]]; then
        "$ROOT/scripts/site_app_prepare.sh"
    fi
    export_site
    add_pages
    if [[ -x "$ROOT/scripts/site_app_post.sh" ]]; then
        "$ROOT/scripts/site_app_post.sh" "$OUT"
    fi
    du -cb "$OUT"/* | tail -1
}

main "$@"
