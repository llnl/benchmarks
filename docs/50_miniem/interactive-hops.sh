#!/bin/bash
#SBATCH -A fy150069
#SBATCH -p short,batch
#SBATCH -t 1:00:00
#SBATCH -L rnfs01
#SBATCH --exclusive
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=28
#SBATCH --gpus-per-task=1
#SBATCH --gpu-bind=closest

# Resolve the repository root so this script works from per-case directories
# created by job-with-retry-hops.sh.
dir_base="$(pwd -P)"
dir_root="${dir_root:-$(git rev-parse --show-toplevel)}"
dir_miniem="${dir_miniem:-${dir_root}/docs/50_miniem}"

# Load the documented Hops CUDA environment.
pushd "${dir_miniem}" >/dev/null
. ./load-env-spack-2026-07.sh -c
popd >/dev/null

export Trilinos_ROOT="${Trilinos_ROOT:-${dir_base}/../build}"
export TPETRA_ASSUME_GPU_AWARE_MPI="${TPETRA_ASSUME_GPU_AWARE_MPI:-1}"

# Runtime switches.
export MINIEM_TAG="${MINIEM_TAG:-interactive}"
export MINIEM_ELEMENTS="${MINIEM_ELEMENTS:-128}"

# Dynamic SLURM environment.
export MINIEM_NUM_NODES="${MINIEM_NUM_NODES:-${SLURM_JOB_NUM_NODES:-1}}"
MINIEM_NUM_MPI_PROCS=$(( MINIEM_NUM_NODES * 4 ))
export MINIEM_NUM_MPI_PROCS
export MINIEM_ELEMENTS=$(awk -v foo="${MINIEM_ELEMENTS}" -v bar="${MINIEM_NUM_NODES}" 'BEGIN {
    print int(foo * exp(log(bar) / 3))
}')

app_exe="${MINIEM_APP:-${dir_base}/PanzerMiniEM_BlockPrec.exe}"

# Optional Kokkos Tools Space Time stack. The default path matches the layout
# used while collecting the Hops data; override KOKKOS_TOOLS_LIBS if needed.
export KOKKOS_TOOLS_LIBS="${KOKKOS_TOOLS_LIBS:-${dir_base}/../../kokkos-tools/profiling/space-time-stack/kp_space_time_stack.so}"

mpiexec \
    --map-by ppr:2:socket:pe=28 \
    --bind-to core \
    -np "${MINIEM_NUM_MPI_PROCS}" \
    "${dir_base}/hops-gpu-bind-with-numa.sh" \
    "${app_exe}" \
        --x-elements="${MINIEM_ELEMENTS}" \
        --y-elements="${MINIEM_ELEMENTS}" \
        --z-elements="${MINIEM_ELEMENTS}" \
        --numTimeSteps=100 \
        --workset-size=20000 \
        --inputFile="maxwell-large.xml" \
        1>"${MINIEM_TAG}.out" 2>"${MINIEM_TAG}.err"

exit 0
