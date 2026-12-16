# Base directory
export BUILD_BASE_DIR="` pwd -P `"

# so that getopts works when sourcing this file
OPTIND=1

Help()
{
   # Display Help
   echo "Loads env and optionally builds TPL stack for trilinos and  empire on hops"
   echo
   echo "Syntax: . load-env.sh [-h|b|g]"
   echo "options:"
   echo "h     Print this Help."
   echo "b     Build the TPLs stack excluding (trilinos and empire)."
   echo
}

build_gcc=true
build_cuda=false
build_tpls=false
set_proxies=false

while getopts "hbpgc" option; do
   case ${option} in
      h) # display Help
         Help
         return 0;;
      b)
         build_tpls=true
         ;;
      g)
         build_gcc=true
         build_cuda=false
         ;;
      c)
         build_gcc=false
         build_cuda=true
         ;;
      p)
         set_proxies=true
         ;;
     \?) # Invalid option
         echo "Error: Invalid option"
         echo
         Help
         return 0;;
   esac
done

OPTIND=1
echo "build_gcc=$build_gcc"
echo "build_cuda=$build_cuda"
echo "build_tpls=$build_tpls"
echo "set_proxies=$set_proxies"

# Spack variables
export SPACK_ROOT=$BUILD_BASE_DIR/spack
export PATH=$SPACK_ROOT/bin:$PATH
export SPACK_DISABLE_LOCAL_CONFIG=true
export SPACK_USER_CACHE_PATH=$SPACK_ROOT/${USER}_local_cache
export SPACK_EDITOR='emacs -nw'

# needed for building with cuda, but need to unset for running with cuda profiling tools
export TMPDIR=$BUILD_BASE_DIR/tmp

if [ "$set_proxies" = true ] ; then
    echo "Setting proxies..."
    export http_proxy=http://proxy.sandia.gov:80
    export HTTP_PROXY=http://proxy.sandia.gov:80
    export https_proxy=http://proxy.sandia.gov:80
    export HTTPS_PROXY=http://proxy.sandia.gov:80
    export no_proxy=127.0.0.1,localhost,*.sandia.gov,.sandia.gov,sandia.gov,::1,10.,172.16.,172.17.,192.168.,*.local,.local,169.254/16
    export NO_PROXY=127.0.0.1,localhost,*.sandia.gov,.sandia.gov,sandia.gov,::1,10.,172.16.,172.17.,192.168.,*.local,.local,169.254/16
    export all_proxy=http://proxy.sandia.gov:80
fi

## The spack spec (with fixes to trilinos)
## spack install trilinos@develop dev_path='/ascldap/users/rppawlo/tmp/Trilinos' +cuda+miniem+zoltan cuda_arch=70 ^netcdf-c ~szip~blosc ^kokkos+cuda+wrapper cuda_arch=70

# Tools
module purge
module load aue/gcc/12.3.0
module load aue/python/3.13.2

if [ "$build_gcc" = true ] ; then
    export OMPI_CXX=g++
    export OMPI_CC=gcc
    export OMPI_FC=gfortran
    export CCACHE_DIR=$BUILD_BASE_DIR/ccache_dir_gcc
    module load aue/openmpi/4.1.6-gcc-12.3.0
fi

if [ "$build_cuda" = true ] ; then
    #hops has problems with nvcc_wrapper, don't use it on hops as the gcc compiler has cuda built in
    export OMPI_CXX=$BUILD_BASE_DIR/Trilinos/packages/kokkos/bin/nvcc_wrapper
    export OMPI_CC=gcc
    export OMPI_FC=gfortran
    export CCACHE_DIR=$BUILD_BASE_DIR/ccache_dir_cuda
    module load aue/cuda/12.8.0-gcc-12.3.0
    module load aue/openmpi/4.1.6-gcc-12.3.0-cuda-12.8.0
fi

if [ "$build_tpls" = true ] ; then
    echo "BUILDING TPLS"
    cd $BUILD_BASE_DIR
    mkdir tmp

    git clone git@github.com:spack/spack
    git clone git@github.com:trilinos/Trilinos

    pushd spack
    git checkout v1.2.1
    popd
fi

source $SPACK_ROOT/share/spack/setup-env.sh

if [ "$build_tpls" = true ] ; then
    spack env create empire-hops
fi

spack env activate empire-hops

if [ "$build_tpls" = true ] ; then
    echo "Finding compilers..."
    spack compiler find
    spack config add packages:all:compiler:[gcc@12.3.0]

    spack config add "config:installer:new"

    echo "Finding external  packages"
    spack external find curl
    spack external find openssl
    spack external find openmpi
    spack external find gettext
    spack external find ncurses
    spack external find perl
    spack external find m4

    spack add ninja
    spack add cmake
    #spack add python
    #spack add py-pyyaml
    #spack add py-numpy
    #spack add yaml-cpp
    spack add blas
    spack add lapack
    spack add hdf5@1.14: +mpi api=default
    #spack add h5hut@2.0.0rc7
    spack add parallel-netcdf
    spack add netcdf-c +mpi+parallel-netcdf~szip~blosc~zstd~dap
    spack add googletest cxxstd=20
    spack add ccache

    spack concretize -f
    spack install --no-cache
fi

unset TMPDIR

# have multiple versions of ninja.
spack load ninja
spack load cmake
spack load blas
spack load lapack
#spack load python
#spack load py-pyyaml
#spack load py-numpy
#spack load yaml-cpp
spack load hdf5
spack load parallel-netcdf
spack load netcdf-c
spack load googletest

spack load ccache
echo "Setting CCACHE_DIR=$BUILD_BASE_DIR/ccache_dir"

# spack can't build python correctly. Numpy crashes when calling opeblas.
# Turns out it is binutils (2.37 works but 2.38 generates the issue):
# https://lists.gnu.org/archive/html/bug-binutils/2022-08/msg00003.html
#module use /projects/empire/modules
#module load x86_64/empire-python/25.01

module list
spack find --loaded

#export PATH=$(spack location -i gcc@12.5)/bin:$PATH


##export Trilinos_DIR=/ascldap/users/rppawlo/hops/install-trilinos

##export LD_LIBRARY_PATH=/scratch/rppawlo/spack/opt/spack/linux-rhel7-cascadelake/gcc-10.5.0/cuda-11.8.0-wnhrbpirev7ca3vpfrg22hemiqawjbdb/lib64:$LD_LIBRARY_PATH
##export LD_LIBRARY_PATH=$(spack location -i cuda)/lib64:$LD_LIBRARY_PATH
echo "Setting CUDA_LIBS=$CUDA_HOME/lib64"
export CUDA_LIBS=$CUDA_HOME/lib64
echo "Setting LD_LIBRARY_PATH=$CUDA_LIBS:$LD_LIBRARY_PATH"
export LD_LIBRARY_PATH=$CUDA_LIBS:$LD_LIBRARY_PATH

##export LD_LIBRARY_PATH=$(spack location -i yaml-cpp)/lib64:$LD_LIBRARY_PATH
##export LD_LIBRARY_PATH=$(spack location -i hdf5)/lib64:$LD_LIBRARY_PATH

#export LD_LIBRARY_PATH=$(spack location -i netcdf-c)/lib:$LD_LIBRARY_PATH

echo "Setting TPETRA_ASSUME_GPU_AWARE_MPI=0"
export TPETRA_ASSUME_GPU_AWARE_MPI=0

# For debugging
#spack load gdb
