#!/usr/bin/env bash

#SBATCH --time=1:00:00
#SBATCH --ntasks=4
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=28
#SBATCH --gpus-per-task=1
#SBATCH --gpu-bind=closest
#SBATCH --account=fy150069
#SBATCH --license=rnfs01
#SBATCH --partition=short,batch

# Example allocation:
# salloc -N 1 -n 4 --ntasks-per-node=4 --cpus-per-task=28 --gpus-per-task=1 \
#   --gpu-bind=closest -A fy150069 --time=1:00:00 -p short,batch --license=rnfs01

# Define runtime parameters.
lammps_lprime=${lammps_lprime:-64.0}
lammps_nscale=${lammps_nscale:-1.0}
is_kokkos_tools=${is_kokkos_tools:-0}
slurm_job_nodes=${SLURM_JOB_NUM_NODES:-1}
slurm_job_ranks=$(( slurm_job_nodes * 4 ))

echo "lammps_lprime=${lammps_lprime}"
echo "lammps_nscale=${lammps_nscale}"
echo "is_kokkos_tools=${is_kokkos_tools}"
echo "slurm_job_nodes=${slurm_job_nodes}"
echo "slurm_job_ranks=${slurm_job_ranks}"

# Define useful locations.  dir_root can be passed in by memory-sweep.sh; when
# running manually from inside the repo, discover it with git.
dir_base="$(pwd -P)"
dir_root="${dir_root:-$(git rev-parse --show-toplevel)}"
export LAMMPS_APP="${LAMMPS_APP:-${dir_root}/docs/32_lammpsACE/lammps/_build/lmp}"

# Set up environment appropriately.
. "${dir_root}/docs/32_lammpsACE/lammps_env_hops.sh"
test "${is_kokkos_tools}" -eq 1 && . "${dir_root}/docs/32_lammpsACE/kokkos_tools_env_hops.sh"

# Run on 4 GPUs per node.
mpirun \
    --map-by ppr:2:socket:pe=28 \
    --bind-to core \
    -np "${slurm_job_ranks}" \
    "${dir_base}/hops-gpu-bind-with-numa.sh" \
    "${LAMMPS_APP}" \
        -sf kk -k on g 1 -pk kokkos neigh half newton on \
        -in in.pace.fcr_short \
        -var Lprime "${lammps_lprime}" \
        -var nscale "${lammps_nscale}"
