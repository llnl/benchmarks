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

# Runtime switches.
export MINIEM_OUTER_TAG="${MINIEM_OUTER_TAG:-retry}"
export MINIEM_RETRY="${MINIEM_RETRY:-1}"
export MINIEM_TAG="${MINIEM_TAG:-interactive}"
export MINIEM_ELEMENTS="${MINIEM_ELEMENTS:-128}"

# Dynamic SLURM environment.
export SLURM_JOB_ID="${SLURM_JOB_ID:-424242}"
export MINIEM_NUM_NODES="${MINIEM_NUM_NODES:-${SLURM_JOB_NUM_NODES:-1}}"
export MINIEM_PRETTY_NUM_NODES="$(printf '%04d\n' "${MINIEM_NUM_NODES}")"
export MINIEM_PRETTY_ELEMENTS="$(printf '%03d\n' "${MINIEM_ELEMENTS}")"
export DIR_CASE="${MINIEM_OUTER_TAG}-N${MINIEM_PRETTY_NUM_NODES}-E${MINIEM_PRETTY_ELEMENTS}-S${SLURM_JOB_ID}"

for (( i=0; i<${MINIEM_RETRY}; i++ )); do
    miniem_pretty_try="$(printf '%02d\n' "${i}")"
    secstamp="$(date '+%Y%m%d-%H%M%S')"
    m_tag="${DIR_CASE}-T${miniem_pretty_try}-D${secstamp}-R${RANDOM}"
    mkdir -p "${m_tag}"
    cp -a *.xml "${m_tag}"
    cp -a interactive-hops.sh "${m_tag}"
    cp -a hops-gpu-bind-with-numa.sh "${m_tag}"
    pushd "${m_tag}"
    ln -s ../PanzerMiniEM_BlockPrec.exe
    MINIEM_TAG="${m_tag}" \
        MINIEM_ELEMENTS="${MINIEM_ELEMENTS}" \
        ./interactive-hops.sh
    popd
done

exit 0
