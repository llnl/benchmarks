#!/usr/bin/env bash

set -euo pipefail

# Submit a Hops single-node memory/performance sweep. MINIEM_ELEMENTS_LIST is
# the base single-node element count; interactive-hops.sh scales it by
# nodes^(1/3) for each SLURM allocation.
MINIEM_ELEMENTS_LIST="${MINIEM_ELEMENTS_LIST:-64 $(seq 96 128)}"
MINIEM_NODE_LIST="${MINIEM_NODE_LIST:-1}"

for miel in ${MINIEM_ELEMENTS_LIST}; do
    export MINIEM_ELEMENTS="${miel}"
    for nodes in ${MINIEM_NODE_LIST}; do
        sleep 0.5
        sbatch --nodes="${nodes}" job-with-retry-hops.sh
    done
done

exit 0
