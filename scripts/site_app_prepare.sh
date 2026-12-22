#!/bin/bash

# What this game needs before its site export (scripts/build_site_app.sh): the
# rendered audio and the credit addon, both missing from a fresh checkout.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT

"$ROOT/tools/audio/build.sh"
"$ROOT/scripts/mount_credit.sh"
