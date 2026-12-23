#!/usr/bin/env bash
# Benchmark every engine on every model across several rank counts.
#
# Usage: benchmark/bench.sh [> bench.log]
# Override the problem size with environment variables, e.g.
#   NLPS=64 END=200 REPEAT=1 RANKS="1 2" benchmark/bench.sh
set -euo pipefail
cd "$(dirname "$0")/.."

NLPS=${NLPS:-256}
END=${END:-2000}
REPEAT=${REPEAT:-3}
RANKS=${RANKS:-"1 2 4 8"}

COMMON=(--nlps "$NLPS" --end "$END" --repeat "$REPEAT")

for model in phold airport; do
    echo "=== $model sequential np=1"
    python -m pytimewarp.runner --model "$model" --engine sequential "${COMMON[@]}"
    for engine in conservative optimistic; do
        for np in $RANKS; do
            echo "=== $model $engine np=$np"
            mpiexec -n "$np" python -m pytimewarp.runner --model "$model" --engine "$engine" "${COMMON[@]}"
        done
    done
done
