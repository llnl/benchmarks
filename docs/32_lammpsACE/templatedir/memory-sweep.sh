#!/usr/bin/env bash

set -euo pipefail

# Sweep the single-node LAMMPS ACE problem-size parameter on Hops.
# lammps_interactive_hops.sh passes this value to the input deck as Lprime.
dir_prefix_wrk=${dir_prefix_wrk:-"swp"}
num_retry=${num_retry:-0}
lammps_lprime_min=${lammps_lprime_min:-32}
lammps_lprime_max=${lammps_lprime_max:-64}
lammps_lprime_step=${lammps_lprime_step:-2}
is_kokkos_tools=${is_kokkos_tools:-1}

# Resolve the repository root once so this script can be run from templatedir.
dir_root="${dir_root:-$(git rev-parse --show-toplevel)}"
dir_template="${dir_template:-${dir_root}/docs/32_lammpsACE/templatedir}"
lammps_potential_src="${lammps_potential_src:-${dir_root}/docs/32_lammpsACE/lammps/examples/PACKAGES/pace/Cu-PBE-core-rep.ace}"

for m_retry in $(seq 0 "${num_retry}"); do
    for m_lprime in $(seq "${lammps_lprime_min}" "${lammps_lprime_step}" "${lammps_lprime_max}"); do
        m_lprime_pretty=$(printf '%03d' "${m_lprime}")
        echo "app=\"LAMMPS ACE\" date=\"$(date)\" lammps_lprime=\"${m_lprime}\" retry=\"${m_retry}\""
        sleep 0.5

        # Prepare directory.
        dir_wrk="${dir_prefix_wrk}-L${m_lprime_pretty}-R${m_retry}-E$(date +"%Y%m%d%H%M%S")"
        mkdir -p "${dir_wrk}"
        cp -a "${dir_template}/hops-gpu-bind-with-numa.sh" "${dir_wrk}"
        cp -a "${dir_template}/in.pace.fcr" "${dir_wrk}"
        cp -a "${dir_template}/in.pace.fcr_short" "${dir_wrk}"
        cp -a "${dir_template}/lammps_interactive_hops.sh" "${dir_wrk}"

        if [[ -e "${lammps_potential_src}" ]]; then
            ln -s "${lammps_potential_src}" "${dir_wrk}/Cu-PBE-core-rep.ace"
        else
            echo "WARNING: LAMMPS ACE potential not found at ${lammps_potential_src}" >&2
            echo "         Create ${dir_wrk}/Cu-PBE-core-rep.ace before the job starts." >&2
        fi

        # Submit job.
        pushd "${dir_wrk}"
        lammps_lprime=${m_lprime} \
            is_kokkos_tools=${is_kokkos_tools} \
            dir_root="${dir_root}" \
            sbatch ./lammps_interactive_hops.sh
        popd
    done
done

exit 0
