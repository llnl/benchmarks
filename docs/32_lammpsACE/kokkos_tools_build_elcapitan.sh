#!/usr/bin/env bash

# set top-level script parameters
umask 022
set -e
set -x

# create vars for common directories and files
dir_root="`git rev-parse --show-toplevel`"
dir_pwd="` pwd -P `"
dir_src="${dir_pwd}/kokkos-tools/profiling/space-time-stack"
dir_build="${dir_pwd}/kokkos-tools/profiling/space-time-stack"
file_log="${dir_pwd}/kokkos-tools-build.log"

# redirect STDOUT and STDERR through tee
exec &> >(tee >(ts '[%Y-%m-%d %H:%M:%S]' > "${file_log}"))

# let's turn on verbosity now
set -v

# output for posterity
hostname
uptime
lscpu

# clean source but preserve the manual Space Time Stack Makefile MPI edit
pushd "${dir_src}"
git clean -fdx
popd

# create build directory
# test -d "${dir_build}" && rm -rf "${dir_build}"
# mkdir -p "${dir_build}"

# build
# list current environment
module list
# alter environment
. lammps_env_elcapitan.sh
# list current environment
module list
pushd "${dir_build}"
/usr/bin/time --verbose -- \
    nice -n 1 \
        gmake CXX=CC
popd

# gracefully exit
exit 0
