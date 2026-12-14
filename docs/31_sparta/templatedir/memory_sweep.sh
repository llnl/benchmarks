#!/usr/bin/env bash

dir_prefix_wrk=${dir_prefix_wrk:-"swp"}
num_retry=${num_retry:-0}

for m_retry in ` seq 0 ${num_retry} ` ; do
    for m_nloc in ` seq 155 10 305 ` ; do
        echo "app=\"SPARTA\" date=\"` date `\" nloc=\"${m_nloc}\""
        sleep 0.5

        # prepare directory
        dir_wrk="${dir_prefix_wrk}-N${m_nloc}-R${m_retry}-E`date +"%Y%m%d%H%M%S"`"
        mkdir -p "${dir_wrk}"
        cp -a ar.species "${dir_wrk}"
        cp -a ar.vss "${dir_wrk}"
        cp -a hops-gpu-bind-with-numa.sh "${dir_wrk}"
        cp -a in.collide_halt_balance "${dir_wrk}"
        cp -a sparta_batch_elcapitan.sh "${dir_wrk}"
        cp -a sparta_batch_hops.sh "${dir_wrk}"

        # submit job
        pushd "${dir_wrk}"
        export sparta_nloc=$m_nloc
        export is_kokkos_tools=1
        sbatch ./sparta_batch_hops.sh
        popd
    done
done

exit 0
