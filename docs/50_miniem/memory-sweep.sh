#!/usr/bin/env bash

set -euo pipefail

# Submit a weak-scaling sweep.  MINIEM_ELEMENTS_LIST is the base single-node
# element count; interactive.sh scales it by nodes^(1/3) for each Flux job.
MINIEM_ELEMENTS_LIST="${MINIEM_ELEMENTS_LIST:-124}"
MINIEM_NODE_LIST="${MINIEM_NODE_LIST:-1 2 4 8 16 32 64 128 256 384}"
MINIEM_QUEUE="${MINIEM_QUEUE:-admin}"

for miel in ${MINIEM_ELEMENTS_LIST}; do
    export MINIEM_ELEMENTS="${miel}"
    for nodes in ${MINIEM_NODE_LIST}; do
        sleep 0.5
        flux batch --queue="${MINIEM_QUEUE}" --nodes="${nodes}" job-with-retry.sh
    done
done

exit 0
