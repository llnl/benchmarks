rm -rf CMake*
cmake \
-D Teuchos_ENABLE_DEBUG_RCP_NODE_TRACING=OFF \
-G Ninja \
-DCMAKE_C_COMPILER_LAUNCHER=ccache \
-DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
-D Trilinos_ENABLE_Fortran:BOOL=OFF \
-D PYTHON_EXECUTABLE:FILEPATH=python3 \
-D CMAKE_INSTALL_PREFIX="$BUILD_BASE_DIR/install-trilinos" \
-D Trilinos_ENABLE_EXPLICIT_INSTANTIATION:BOOL=ON \
-D CMAKE_CXX_STANDARD="20" \
-D Trilinos_ENABLE_CHECKED_STL:BOOL=OFF \
-D Trilinos_ENABLE_TEUCHOS_TIME_MONITOR:BOOL=ON \
-D Panzer_ENABLE_TEUCHOS_TIME_MONITOR:BOOL=ON \
-D NOX_ENABLE_TEUCHOS_TIME_MONITOR:BOOL=ON \
-D NOX_BUILD_PRERELEASE=ON \
\
-D NOX_ENABLE_TESTS=OFF \
-D NOX_ENABLE_EXAMPLES=OFF \
\
-D Trilinos_ENABLE_INSTALL_CMAKE_CONFIG_FILES:BOOL=ON \
-D Trilinos_ENABLE_ALL_PACKAGES:BOOL=OFF \
-D Trilinos_ENABLE_ALL_OPTIONAL_PACKAGES:BOOL=OFF \
-D Trilinos_ENABLE_EXAMPLES:BOOL=OFF \
-D Trilinos_ENABLE_TESTS:BOOL=OFF \
-D EpetraExt_ENABLE_HDF5:BOOL=OFF \
-D Teuchos_ENABLE_FLOAT:BOOL=OFF \
-D Teuchos_ENABLE_COMPLEX:BOOL=OFF \
-D Teuchos_KOKKOS_PROFILING:BOOL=ON \
-D Kokkos_ENABLE_PROFILING:BOOL=ON \
-D Tpetra_INST_FLOAT:BOOL=OFF \
-D Tpetra_INST_COMPLEX_FLOAT:BOOL=OFF \
-D Tpetra_INST_COMPLEX_DOUBLE:BOOL=OFF \
-D Tpetra_INST_INT_INT:BOOL=OFF \
-D Xpetra_ENABLE_Epetra:BOOL=OFF \
-D MueLu_ENABLE_Epetra:BOOL=OFF \
-D Piro_ENABLE_MueLu:BOOL=OFF \
-D SEACASExodus_ENABLE_MPI:BOOL=OFF \
-D Trilinos_ENABLE_SEACASExodiff=ON \
-D Trilinos_ENABLE_SEACASEpu=ON \
-D Trilinos_ENABLE_SEACASNemspread=ON \
-D Trilinos_ENABLE_SEACASNemslice=ON \
-D Trilinos_ENABLE_SEACASAprepro:BOOL=ON \
-D Trilinos_ENABLE_KokkosCore:BOOL=ON \
-D Trilinos_ENABLE_KokkosAlgorithms:BOOL=ON \
-D Trilinos_ENABLE_Tempus:BOOL=OFF \
-D Trilinos_ENABLE_Zoltan2:BOOL=ON \
-D Trilinos_ENABLE_Xpetra=ON \
-D Trilinos_ENABLE_MueLu:BOOL=ON \
-D MueLu_ENABLE_Kokkos_Refactor:BOOL=ON \
-D Xpetra_ENABLE_Kokkos_Refactor:BOOL=ON \
-D MueLu_ENABLE_Kokkos_Refactor_Use_By_Default:BOOL=ON \
-D Trilinos_ENABLE_Ifpack2:BOOL=ON \
-D Trilinos_ENABLE_Amesos2:BOOL=ON \
-D Amesos2_ENABLE_LAPACK:BOOL=ON \
-D Amesos2_ENABLE_KLU2:BOOL=ON \
-D Trilinos_ENABLE_Pamgen:BOOL=ON \
-D Intrepid2_ENABLE_TESTS=OFF \
-D Phalanx_SHOW_DEPRECATED_WARNINGS:BOOL=ON \
-D Phalanx_ENABLE_DEVICE_DAG=OFF \
-D Phalanx_ENABLE_TESTS=OFF \
-D Trilinos_ENABLE_Panzer:BOOL=ON \
-D Panzer_FADTYPE="Sacado::Fad::SLFad<double,256>" \
-D Trilinos_ENABLE_PanzerExprEval=ON \
-D Sacado_ENABLE_HIERARCHICAL_DFAD=ON \
-D Panzer_ENABLE_HESSIAN_SUPPORT:BOOL=OFF \
-D Panzer_ENABLE_TESTS:BOOL=ON \
-D Panzer_ENABLE_EXAMPLES:BOOL=ON \
-D Trilinos_ENABLE_Percept=ON \
-D Trilinos_ENABLE_SECONDARY_TESTED_CODE:BOOL=ON \
-D Trilinos_ENABLE_TriKota:BOOL=OFF \
-D Trilinos_ENABLE_magistrate=ON \
-D TPL_ENABLE_MPI:BOOL=ON \
-D MPI_EXEC_POST_NUMPROCS_FLAGS="-bind-to;None" \
-D TPL_ENABLE_Boost:BOOL=OFF \
-D TPL_ENABLE_HDF5:BOOL=ON \
-D HDF5_INCLUDE_DIRS="$(spack location -i hdf5)/include" \
-D HDF5_LIBRARY_DIRS="$(spack location -i hdf5)/lib64" \
-D TPL_ENABLE_Zlib:BOOL=ON \
-D TPL_ENABLE_Netcdf:BOOL=ON \
-DTPL_ENABLE_Matio=OFF \
-DTPL_ENABLE_X11=OFF \
-D CMAKE_CXX_COMPILER:FILEPATH="mpicxx" \
-D CMAKE_C_COMPILER:FILEPATH="mpicc" \
-D CMAKE_Fortran_COMPILER:FILEPATH="mpifort" \
-D CMAKE_CXX_FLAGS:STRING="-Wshadow -Wall -fdiagnostics-color=always -Wno-deprecated-declarations" \
-D CMAKE_EXE_LINKER_FLAGS:STRING="-lgfortran" \
-D CMAKE_VERBOSE_MAKEFILE:BOOL=OFF \
-D Trilinos_VERBOSE_CONFIGURE:BOOL=OFF \
-D CMAKE_BUILD_TYPE:STRING=Release \
-D Trilinos_ENABLE_DEBUG=OFF \
-D Trilinos_ENABLE_DEBUG_SYMBOLS:BOOL=OFF \
-D Kokkos_ENABLE_DEBUG:BOOL=OFF \
-D Phalanx_ENABLE_DEBUG=OFF \
-D BUILD_SHARED_LIBS:BOOL=OFF \
-D Trilinos_ENABLE_COVERAGE_TESTING:BOOL=OFF \
-D Trilinos_ENABLE_OpenMP:BOOL=OFF \
-D Tpetra_ENABLE_CUDA=ON \
-D Tpetra_INST_CUDA=ON \
-D Tpetra_INST_SERIAL=ON \
-D TPL_ENABLE_CUDA=ON \
-D TPL_ENABLE_CUSPARSE=ON \
-D TPL_ENABLE_CUSOLVER=ON \
-D TPL_ENABLE_CUBLAS=ON \
-D CUDA_cublas_LIBRARY=${CUDA_LIBS}/libcublas.so \
-D CUDA_cusparse_LIBRARY=${CUDA_LIBS}/libcusparse.so \
-D CUDA_cusolver_LIBRARY=${CUDA_LIBS}/libcusolver.so \
-D CUDA_cufft_LIBRARY=${CUDA_LIBS}/libcufft.so \
-D Kokkos_ENABLE_CUDA=ON \
-D Kokkos_ENABLE_DEBUG_BOUNDS_CHECK=OFF \
-D Kokkos_ENABLE_CUDA_RELOCATABLE_DEVICE_CODE=ON \
-D Kokkos_ARCH_HOPPER90=ON \
\
-D Trilinos_PARALLEL_LINK_JOBS_LIMIT=12 \
\
-D TPL_ENABLE_HDF5=ON \
-D TPL_ENABLE_Netcdf:BOOL=ON \
\
-D Trilinos_AUTOGENERATE_TEST_RESOURCE_FILE=ON \
-D Trilinos_CUDA_NUM_GPUS=4 \
-D Trilinos_CUDA_SLOTS_PER_GPU=3 \
\
-D Panzer_ADD_EXPENSIVE_CUDA_TESTS=ON \
\
$BUILD_BASE_DIR/Trilinos

## Prevents re-configure after a new configure.
touch build.ninja rules.ninja


#-D CUDA_cublas_LIBRARY=$(spack location -i nvhpc)/Linux_x86_64/26.5/math_libs/lib64/libcublas.so \
#-D CUDA_cusparse_LIBRARY=$(spack location -i nvhpc)/Linux_x86_64/26.5/math_libs/lib64/libcusparse.so \
#-D CUDA_cusolver_LIBRARY=$(spack location -i nvhpc)/Linux_x86_64/26.5/math_libs/lib64/libcusolver.so \
#-D CUDA_cufft_LIBRARY=${CUDA_LIBS}/libcufft.so \

#-D HDF5_INCLUDE_DIRS="/scratch/rppawlo/junk/spack/opt/spack/linux-rhel7-cascadelake/gcc-11.2.0/hdf5-1.14.3-xxjlniq6izxwovcgnjwhmeh7fnnz4u5n/incldue" \
#-D HDF5_LIBRARY_DIRS="/scratch/rppawlo/junk/spack/opt/spack/linux-rhel7-cascadelake/gcc-11.2.0/hdf5-1.14.3-xxjlniq6izxwovcgnjwhmeh7fnnz4u5n/lib" \
#-D Netcdf_INCLUDE_DIRS:FILEPATH="/scratch/rppawlo/junk/spack/opt/spack/linux-rhel7-cascadelake/gcc-11.2.0/netcdf-c-4.9.2-auzviwnnd6my4crhthaq7ycghwgglfni/include" \
#-D Netcdf_LIBRARY_DIRS:FILEPATH="/scratch/rppawlo/junk/spack/opt/spack/linux-rhel7-cascadelake/gcc-11.2.0/netcdf-c-4.9.2-auzviwnnd6my4crhthaq7ycghwgglfni/lib" \

##-D TPL_BLAS_LIBRARIES:PATH="/scratch/rppawlo/spack2/opt/spack/linux-rhel7-cascadelake/gcc-10.4.0/openblas-0.3.21-75brnhsx2dxmujyqultchhxdouykgqq2/lib/libopenblas.a" \
##-D TPL_LAPACK_LIBRARIES:PATH="/scratch/rppawlo/spack2/opt/spack/linux-rhel7-cascadelake/gcc-10.4.0/openblas-0.3.21-75brnhsx2dxmujyqultchhxdouykgqq2/lib/libopenblas.a" \

##-D Trilinos_EXTRA_REPOSITORIES="DrekarBase" \
##-D Trilinos_CONFIGURE_OPTIONS_FILE=/home/rppawlo/Trilinos/cmake/tribits/core/utils/UseCcacheIfExists.cmake \

##-D Panzer_ENABLE_FADTYPE:STRING="Sacado::Fad::DFad<RealType>" \
##-D Panzer_ENABLE_FADTYPE:STRING="Sacado::Fad::SLFad<double,64>" \

##-D KOKKOS_ENABLE_DEBUG_BOUNDS_CHECK=ON \

##-D TPL_ENABLE_HWLOC:BOOL=ON \
##-D HWLOC_INCLUDE_DIRS:FILEPATH="$ROGER_HWLOC_INCLUDE_PATH" \
##-D HWLOC_LIBRARY_DIRS:FILEPATH="$ROGER_HWLOC_LIBRARY_PATH" \

##-D Kokkos_ENABLE_Pthread:BOOL=ON \
##-D Tpetra_INST_PTHREAD:BOOL=ON \

##-D CMAKE_CXX_FLAGS:STRING="-g -Wall -fdiagnostics-color=always -ansi -pedantic -Wno-unknown-pragmas -Wno-narrowing -Wno-pragmas -Wno-delete-non-virtual-dtor" \
##-D Intrepid2_ENABLE_KokkosDynRankView:BOOL=ON \

##-D MPI_EXEC_POST_NUMPROCS_FLAGS="-bind-to;core;-map-by;core" \

##      -D CMAKE_EXE_LINKER_FLAGS:STRING="-Wl,-fuse-ld=gold" \

##      -D TPL_ENABLE_HWLOC:BOOL=OFF \
##      -D HWLOC_INCLUDE_DIRS:FILEPATH="$ROGER_HWLOC_INCLUDE_PATH" \
##      -D HWLOC_LIBRARY_DIRS:FILEPATH="$ROGER_HWLOC_LIBRARY_PATH" \

###-D MPI_EXEC_POST_NUMPROCS_FLAGS="-bind-to;socket;-map-by;socket" \
###      -D CMAKE_EXE_LINKER_FLAGS:STRING="-Wl,-fuse-ld=gold -L/usr/lib -lgfortran" \
###      -D CMAKE_CXX_FLAGS:STRING="-DKOKKOS_USING_EXPERIMENTAL_VIEW -g -Wno-unused-local-typedefs -Wno-sign-compare" \

##      -D CMAKE_Fortran_COMPILER:FILEPATH="mpifort" \
##      -D CMAKE_Fortran_FLAGS:STRING="-g" \
##      -D CMAKE_EXE_LINKER_FLAGS:STRING="-Wl,-fuse-ld=gold -L/usr/lib -lgfortran" \
##      -D CMAKE_CXX_FLAGS:STRING="-g -Wno-unused-local-typedefs -Wno-sign-compare -DBOOST_SYSTEM_NO_DEPRECATED -DBOOST_NO_AUTO_PTR -D_GLIBCXX_USE_DEPRECATED=0" \
