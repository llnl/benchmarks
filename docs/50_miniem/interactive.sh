#!/bin/bash
#flux: --exclusive
#flux: --setattr=thp=always
#flux: --setattr=hugepages=460GB
#flux: --coral2-hugepages
#flux: --conf=resource.rediscover=true
#flux: --time=limit=120
# flux alloc -N1 --exclusive --setattr=thp=always --setattr=hugepages=460GB --coral2-hugepages --conf=resource.rediscover=true --time-limit=120

# . ./env--elcapitan--miniem.sh
# . /rnfs01/amagela/fcr/fcr30/Mini-EM-II/llnl-benchmarks/docs/50_miniem/install/amd-7.2.1_prgenv-amd_rocm-7.14beta1_mpich-9.1.0_pure-amd_hip_amd-NOinlall-NOfunc-gfx942_devtpls_opt-g_cxx20_libonly_static/trilinos/load-jje-env.sh

. load-jje-env.sh

export MPICH_GPU_SUPPORT_ENABLED=1
export MPICH_OFI_NIC_POLICY=GPU
export HSA_XNACK=1
export FI_HMEM="rocr"
export HUGETLB_MORECORE=yes
export HIP_PATH=`hipconfig -p`

# Runtime switches
export MINIEM_TAG="${MINIEM_TAG:-interactive}"
export MINIEM_ELEMENTS=${MINIEM_ELEMENTS:-128}
# export MINIEM_DT=${MINIEM_DT:-4.44e-13}

# Dynamic Flux environment
export MINIEM_NUM_NODES=${MINIEM_NUM_NODES:=`flux getattr size`}
let "MINIEM_NUM_MPI_PROCS=$MINIEM_NUM_NODES*4"
export FI_UNIVERSE_SIZE=$MINIEM_NUM_MPI_PROCS
export MINIEM_ELEMENTS=$(awk -v foo="$MINIEM_ELEMENTS" -v bar="$MINIEM_NUM_NODES" 'BEGIN {
    print int(foo * exp(log(bar) / 3))
}')

# HPE debugging
# export FI_CXI_RDZV_THRESHOLD=0
# export FI_CXI_RDZV_EAGER_SIZE=0
# export FI_LOG_LEVEL=warn

dir_base="` pwd -P `"
# app_exe="${dir_base}/../install/amd-6.4.3_prgenv-amd_rocm-6.4.3_mpich-9.0.1_pure-amd_hip_amd-NOinlall-NOfunc-gfx942_devtpls_opt-g_cxx20_libonly_static/trilinos/example/PanzerMiniEM/PanzerMiniEM_BlockPrec.exe"
# app_exe="/rlfs01/amagela/fcr/miniem/eldorado/install/amd-6.4.3_prgenv-amd_rocm-6.4.3_mpich-9.0.1_pure-amd_hip_amd-NOinlall-NOfunc-gfx942_devtpls_opt-g_cxx20_libonly_static/trilinos/example/PanzerMiniEM/PanzerMiniEM_BlockPrec.exe"
# app_exe=/rnfs01/amagela/fcr/fcr30/Mini-EM-II/llnl-benchmarks/docs/50_miniem/install/amd-7.2.1_prgenv-amd_rocm-7.14beta1_mpich-9.1.0_pure-amd_hip_amd-NOinlall-NOfunc-gfx942_devtpls_opt-g_cxx20_libonly_static/trilinos/example/PanzerMiniEM/PanzerMiniEM_BlockPrec.exe
app_exe="${dir_base}/PanzerMiniEM_BlockPrec.exe"

# export KOKKOS_TOOLS_LIBS="${dir_base}/../../kokkos-tools/profiling/space-time-stack/kp_space_time_stack.so"

flux run \
    --exclusive \
    -N $MINIEM_NUM_NODES \
    -n $MINIEM_NUM_MPI_PROCS \
    "${app_exe}" \
        --x-elements=${MINIEM_ELEMENTS} \
        --y-elements=${MINIEM_ELEMENTS} \
        --z-elements=${MINIEM_ELEMENTS} \
        --numTimeSteps=100 \
        --workset-size=20000 \
        --inputFile="maxwell-large.xml" \
        1>"${MINIEM_TAG}.out" 2>"${MINIEM_TAG}.err"

exit 0
