#!/usr/bin/env bash

for m_nloc in ` seq 155 10 305 ` ; do
    sleep 0.5
    export sparta_nloc=$m_nloc
    export is_kokkos_tools=1
    sbatch ./sparta_batch_hops.sh
done
