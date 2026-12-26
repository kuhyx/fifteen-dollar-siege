#!/usr/bin/env bash
# The full checks of the night run on kuhy's PC (the `nightly` bullet in
# CLAUDE.md). Every check runs even when one is red; red ones are named at the end.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# A throwaway binaries store: the export checks write builds/, which in kuhy's
# store is what he plays.
binaries="$(mktemp -d)"
trap 'rm -rf "$binaries"' EXIT
export SIEGE_BINARIES="$binaries"

SKIP_HOOKS=1 ./install.sh

red=()
run() {
    echo "=== $*"
    env "$@" || red+=("$*")
}

run scripts/check.sh smoke static
run scripts/test.sh
run scripts/test_save_guard.sh
run scripts/test_mount_dev_tools.sh
run scripts/test_recording.sh
run BOT_HEADLESS=1 scripts/autodrive_all.sh
run scripts/balance_gate.sh
run BOT_HEADLESS=1 scripts/test_buffs.sh
# The web hand-off item opens the newest round; the store above starts empty.
run scripts/build_round.sh 01 "The night run"
run BOT_HEADLESS=1 scripts/test_handoff.sh
run tools/audio/check.sh
run scripts/check.sh export
run scripts/check.sh round
run scripts/test_web.sh
run bash "$HOME/src/utils/scripts/check_md_naming.sh" --all
run PYTHONPATH="$HOME/src/utils" python3 "$HOME/src/utils/md_naming/stale.py"

if ((${#red[@]})); then
    printf 'RED: %s\n' "${red[@]}"
    exit 1
fi
echo "all checks green"
