#!/bin/bash

# ============================================================================
# GUT unit tests, headless (no window, no sound), one capped call under 60 s.
#   scripts/test.sh                 the whole suite
#   scripts/test.sh -gselect=name   one file (any -g argument is forwarded)
#   scripts/test.sh --setup         only the setup (gut, dev tools, audio, class cache),
#                                   so a fresh checkout's first gate step stays short
#   scripts/test.sh --shard I/N     the I-th of N slices of the test files (1-based,
#                                   round-robin over the sorted list); scripts/gate_steps.sh
#                                   lists the slices so each gate step stays under 60 s
# Never hand-build a GUT command instead of this script: it is what keeps a
# test away from the real save (build-game lessons L10 and L11):
#   - user:// itself points at a throwaway folder (XDG_DATA_HOME) for the run
#   - .gutconfig.json runs tests/pre_run.gd, which moves the save root again
#   - the dev tools log into a folder this script removes
# --fixed-fps: a frame never waits for the real clock, so a test's wait costs CPU time only.
# Fail closed: green only with exit 0, no SCRIPT ERROR, no failing test, at
# least one test, and tests == passing + pending. A timeout or kill fails.
# ============================================================================

set -euo pipefail

# shellcheck source=scripts/lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
hold_build_lock "$0" "$@"
# shellcheck source=scripts/lib/launch.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/launch.sh"

readonly RUN_TIMEOUT=50
TMP=""

cleanup() {
    [[ -z "$TMP" ]] || rm -rf "$TMP"
}

# Value of a GUT totals row ("Tests 59", "Passing Tests 59"...), 0 when absent.
total_of() {
    local row="$1" out="$2"
    awk -v row="$row" '
        index($0, row) == 1 { v = $NF }
        END { print v + 0 }' <<<"$out"
}

# Prints the -gtest=... argument of shard "I/N": every N-th test file, from the I-th.
# main() pairs it with an empty -gdir= so the config's res://tests/ is not scanned too.
shard_arg() {
    local spec="$1" i n
    i="${spec%/*}"
    n="${spec#*/}"
    if ! [[ "$i" =~ ^[0-9]+$ && "$n" =~ ^[0-9]+$ ]] || ((i < 1 || i > n)); then
        echo "test: bad shard '$spec' (want I/N with 1 <= I <= N)" >&2
        return 2
    fi
    (cd "$REPO_ROOT" && find tests -name 'test_*.gd' | LC_ALL=C sort) |
        awk -v i="$i" -v n="$n" 'NR % n == i % n { printf "%sres://%s", sep, $0; sep = "," }
            END { printf "\n" }' |
        sed 's/^/-gtest=/'
}

main() {
    local shard_args=() setup_only=0
    if [[ "${1:-}" == "--setup" ]]; then
        setup_only=1
    elif [[ "${1:-}" == "--shard" ]]; then
        local tests_arg
        tests_arg="$(shard_arg "${2:?usage: test.sh --shard I/N}")"
        shard_args=(-gdir= "$tests_arg")
        shift 2
    fi
    need godot
    ensure_gut
    ensure_dev_tools
    ensure_audio
    cd "$REPO_ROOT"
    refresh_class_cache
    if ((setup_only)); then
        echo "test: setup done"
        return 0
    fi
    mkdir -p "$SCRATCH"
    TMP="$(mktemp -d "$SCRATCH/test.XXXXXX")"
    trap cleanup EXIT
    export XDG_DATA_HOME="$TMP/xdg"
    export SIEGE_FEEDBACK_DIR="$TMP/feedback"
    mkdir -p "$XDG_DATA_HOME" "$SIEGE_FEEDBACK_DIR"

    local out code=0 start="$SECONDS"
    out="$(cap timeout -k 3 "$RUN_TIMEOUT" godot --headless --audio-driver Dummy \
        --fixed-fps 60 --disable-vsync --path "$REPO_ROOT" -s addons/gut/gut_cmdln.gd -gexit "${shard_args[@]}" "$@" 2>&1)" || code=$?
    local tests passing failing pending why=""
    tests="$(total_of Tests "$out")"
    passing="$(total_of "Passing Tests" "$out")"
    failing="$(total_of "Failing Tests" "$out")"
    pending="$(total_of "Risky/Pending" "$out")"
    if [[ "$code" -eq 124 || "$code" -eq 137 || "$code" -eq 143 ]]; then
        why="timed out or killed after ${RUN_TIMEOUT}s (exit $code)"
    elif grep -qE 'SCRIPT ERROR|Failing Tests' <<<"$out" || ((failing > 0)); then
        why="failing tests or a script error"
    elif ((code != 0)); then
        why="exit code $code"
    elif ((tests == 0)); then
        why="no tests ran"
    elif ((tests != passing + pending)); then
        why="tests $tests != passing $passing + pending $pending"
    fi
    local line="$tests tests, $passing pass, $failing fail, $pending pending, $((SECONDS - start))s"
    if [[ -n "$why" ]]; then
        echo "$out" | tail -60 >&2
        echo "test: FAILED ($why; $line)" >&2
        exit 1
    fi
    echo "test: green ($line)"
}

main "$@"
