#!/usr/bin/env bash
# Sweep phold's lookahead and remote fraction, comparing every engine at each point.
# Lookahead is also part of phold's time increment, so the event count changes with
# it: compare engines within one setting, not across settings.
#
# Usage: benchmark/sweep.sh [> sweep.log]
# Override with environment variables, e.g.
#   NP=2 END=100 REPEAT=1 LOOKAHEADS="1.0 0.1" REMOTES="0.5" benchmark/sweep.sh
set -euo pipefail
cd "$(dirname "$0")/.."

NP=${NP:-4}
NLPS=${NLPS:-256}
END=${END:-1000}
REPEAT=${REPEAT:-2}
LOOKAHEADS=${LOOKAHEADS:-"1.0 0.1 0.01"}
REMOTES=${REMOTES:-"0.1 0.5 0.9"}

COMMON=(--model phold --nlps "$NLPS" --end "$END" --repeat "$REPEAT")

for la in $LOOKAHEADS; do
    for pr in $REMOTES; do
        params=(--lookahead "$la" --percent-remote "$pr")
        echo "=== $la $pr sequential"
        python -m pytimewarp.runner --engine sequential "${COMMON[@]}" "${params[@]}"
        for engine in conservative optimistic; do
            echo "=== $la $pr $engine"
            mpiexec -n "$NP" python -m pytimewarp.runner --engine "$engine" "${COMMON[@]}" "${params[@]}"
        done
    done
done
