#!/usr/bin/env bash

#flux: # --nodes=1
#flux: -u
#flux: --exclusive
#flux: -q pbatch
#flux: -t 20
#flux: --job-name=lammps-fcr-fy30
#flux: --setattr=thp=always
#flux: --setattr=hugepages=512GB

# e.g., to set the Lprime parameter to a different value: lammps_lprime=64.0 flux batch lammps_interactive.sh
# e.g., to turn on Kokkos Tools Space Time:             is_kokkos_tools=1  flux batch lammps_interactive.sh

# define runtime params
lammps_lprime=${lammps_lprime:-64.0}
lammps_nscale=${lammps_nscale:-1.0}
is_kokkos_tools=${is_kokkos_tools:-0}
flux_job_nodes=${flux_job_nodes:-`flux resource list -s up -no {nnodes}`}
echo "lammps_lprime=${lammps_lprime}"
echo "lammps_nscale=${lammps_nscale}"
echo "is_kokkos_tools=${is_kokkos_tools}"
echo "flux_job_nodes=${flux_job_nodes}"

# define useful locations
dir_base="` pwd -P `"
export LAMMPS_APP="${LAMMPS_APP:-${dir_base}/../lammps/_build/lmp}"

# set up environment appropriately
. lammps_env_elcapitan.sh
test ${is_kokkos_tools} -eq 1 && . kokkos_tools_env_elcapitan.sh

# run on 4 GPUs per node
flux run \
     -u \
     --exclusive \
     --verbose \
     -N ${flux_job_nodes} \
     -n $((4 * flux_job_nodes)) \
     -x \
     -c 24 \
     -o cpu-affinity=off \
     -o gpu-affinity=off \
     -o mpibind=on,smt:1,verbose:0 \
     "${LAMMPS_APP}" \
         -sf kk -k on g 1 -pk kokkos neigh half newton on \
         -in in.pace.fcr \
         -var Lprime ${lammps_lprime} \
         -var nscale ${lammps_nscale}


