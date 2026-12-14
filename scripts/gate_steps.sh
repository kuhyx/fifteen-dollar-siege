#!/bin/bash

# ============================================================================
# The gate (scripts/test.sh) as one command per line, each under 60 s even on a
# loaded machine: the no-limit runner runs each line as its own gate step.
# The first line does the setup alone, which is slow on a fresh checkout.
# ============================================================================

set -euo pipefail

readonly SHARDS=4

echo "scripts/test.sh --setup"
for ((i = 1; i <= SHARDS; i++)); do
    echo "scripts/test.sh --shard $i/$SHARDS"
done
