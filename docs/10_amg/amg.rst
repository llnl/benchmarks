*******
AMG2023
*******

This is the documentation for Benchmark - parallel algebraic multigrid solver for 3D diffusion problems.

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

Purpose
=======

The AMG2023 benchmark consists of a driver (amg.c), a simple Makefile, and documentation. It is available at https://github.com/LLNL/AMG2023 .
It requires an installation of hypre v3.2.0 or higher.
It uses hypre's parallel algebraic multigrid (AMG) solver BoomerAMG in combination with a Krylov solver to solve
two linear systems arising from diffusion problems on a cuboid discretized by finite differences.
The problems are set up through hypre's linear-algebraic IJ interface. The problem sizes can be controlled from the command line.


Problems
========

* Problem 1 (default): The default problem is a 3D diffusion problem on a cuboid with a 27-point stencil.  It is solved with AMG-GMRES(100).

* Problem 2 (-problem 2): This problem solves a 3D Laplace problem on a cuboid with a 7-point stencil.  It is solved with AMG-PCG using one level of aggressive coarsening.

The problem sizes for both problems can be set by the user from the command line.


Figure of Merit
===============

The figure of merit (FOM) is calculated using the total number of nonzeros for all system matrices and interpolation operators on all levels of AMG (NNZ), AMG setup wall clock time (Setup_time), and AMG solve phase wall clock time (Solve_time).
Since in time dependent problems the AMG preconditioner might be used for several solves before it needs to be reevaluated, a parameter k has also been included to simulate computation of a time dependent problem that reuses the preconditioner for an average of k time steps.

The total FOM is evaluated as follows:

.. math::
   FOM = \frac{NNZ}{Setup\_time + k \times Solve\_time}.

The parameter :math:`k` is set to 1 in Problem 1 and to 3 in Problem 2.

Source code modifications
==========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.
For AMG2023, we define the following restrictions on source code modifications:

* AMG2023 uses Hypre as the solver library, available at https://github.com/hypre-space/hypre .  While source code changes to Hypre can be proposed, Hypre in AMG2023 may not be replaced with any other library.

* Solver parameters should remain unchanged (smoothers, coarsening, etc.).  AMG2023 uses the default Hypre parameters appropriate for each platform.

Building
========

Prerequisites:

* CMake 3.24.0+
* C compiler
* C++20 compiler
* MPI

These instructions install all dependencies to a user-defined ``$INSTALLDIR`` using a user-defined ``$CC`` C compiler, ``$CXX`` C++-20 compiler, ``$NVCC`` CUDA compiler (for CUDA acceleration), and ``$HIPCC`` HIP compiler (for HIP acceleration). Both ``nvcc`` and ``clang`` are supported as the CUDA compiler.

The minimum required version of each library are:

* Umpire: v2026.07.2
* Hypre: v3.2.0
* AMG2023: v20261006

To review the available Spack variants for AMG2023, use

.. code-block:: bash

    spack info amg2023

When AMG2023 is built using Spack, all the required libraries
are built automatically. When building without Spack, follow the linked build
instructions for AMG2023's required libraries: :ref:`Umpire <library-umpire>`, and
:ref:`Hypre <library-hypre>`. Additionally, :ref:`Adiak <library-adiak>` and
:ref:`Caliper <library-caliper>` are required when Caliper
instrumentation is enabled.

Example of a GPU build:

With Spack:

.. code-block:: bash

    spack install amg2023@20261006+rocm

or

.. code-block:: bash

    spack install amg2023@20261006+cuda

To enable Caliper, use the variant ``+caliper``

Without Spack:

.. code-block:: bash

    git clone --branch 20261006 --recurse-submodules https://github.com/llnl/AMG2023.git
    cd AMG2023
    cmake -S . -B build \
    -DCMAKE_C_COMPILER="${CC}" \
    -DCMAKE_CXX_COMPILER="${CXX}" \
    -DCMAKE_HIP_COMPILER="${ROCM_PATH}/llvm/bin/clang++" \
    -DCMAKE_HIP_ARCHITECTURES="${ROCM_ARCH}" \
    -DMPI_C_COMPILER="${MPICC}" \
    -DAMG_WITH_OMP=OFF \
    -DAMG_WITH_UMPIRE=ON \
    -DAMG_WITH_HIP=ON \
    -DAMG_WITH_MPI=ON \
    -DAMG_WITH_CALIPER=ON \
    -DHYPRE_PREFIX="${HYPRE_DIR}" \
    -Dumpire_DIR="${UMPIRE_DIR}/lib64/cmake/umpire" \
    -Dadiak_DIR="${ADIAK_DIR}/lib/cmake/adiak" \
    -Dcaliper_DIR="${CALIPER_DIR}/share/cmake/caliper"

    cmake --build build -j

or

.. code-block:: bash

    git clone --branch 20261006 --recurse-submodules https://github.com/llnl/AMG2023.git
    cd AMG2023
    cmake -S . -B build \
    -DCMAKE_C_COMPILER="${CC}" \
    -DCMAKE_CXX_COMPILER="${CXX}" \
    -DMPI_C_COMPILER="${MPICC}" \
    -DAMG_WITH_OMP=OFF \
    -DAMG_WITH_UMPIRE=ON \
    -DAMG_WITH_CUDA=ON \
    -DAMG_WITH_MPI=ON \
    -DAMG_WITH_CALIPER=ON \
    -DHYPRE_PREFIX="${HYPRE_DIR}" \
    -Dumpire_DIR="${UMPIRE_DIR}/lib64/cmake/umpire" \
    -Dadiak_DIR="${ADIAK_DIR}/lib/cmake/adiak" \
    -Dcaliper_DIR="${CALIPER_DIR}/share/cmake/caliper"

    cmake --build build -j

If the problem to be run is larger than 2 billion, i.e., Px*Py*Pz*nx*ny*nz is larger than 2 billion,
where Px*Py*Pz is the total number of MPI tasks and nx*ny*nz the local problem sizeper MPI task, hypre needs to be configured with

   ``-DHYPRE_ENABLE_MIXEDINT=ON``

since it requires 64-bit integers for some global variables. By default, hypre uses 32-bit integers.

Running
=======

The driver for AMG2023 is called 'amg'. Type

   ``amg -help``

to get usage information.  This prints out the following:

Usage: ./amg [<options>]

.. code-block:: bash

  -problem <ID>    : problem ID
                     1 = 27-point diffusion problem with AMG-GMRES(100) (default)
                     2 = 7-point Laplace problem with AMG-PCG
  -n <nx> <ny> <nz>: problem size per MPI process (default: nx=ny=nz=10)
  -P <px> <py> <pz>: processor topology (default: px=num_procs, py=pz=1)
  -print           : prints the system
  -printstats      : prints preconditioning and convergence stats
  -printallstats   : prints preconditioning and convergence stats
                     including residual norms for each iteration
  -dev_pool_size   : size of GPU device memory pool (in GiB)
  -um_pool_size    : size of GPU UVM memory pool (in GiB)
..

All arguments are optional.  A very important option for AMG2023 is the '-P' option.
It specifies the MPI process topology on which to run, requiring a total of  <Px>*<Py>*<Pz> MPI processes.

The '-n' option allows one to specify the local problem size per MPI process, leading to a global problem size of <Px>*<nx> x <Py>*<ny> x <Pz>*<nz>.

Validation
==========

The numerical correctness of AMG2023 is validated by checking
the convergence of the iterative solvers. For the linear system
:math:`Ax=b`, the convergence criterion is

.. math::

    \frac{\|b-Ax_k\|_2}{\|b\|_2} < \mathrm{tol},

where :math:`x_k` is the approximate solution at iteration
:math:`k` and :math:`\mathrm{tol}` is the prescribed relative
residual tolerance.

The convergence criteria for the two benchmark problems are:

* Problem 1 (AMG-GMRES(100)): :math:`\mathrm{tol}=10^{-12}`.
* Problem 2 (AMG-PCG): :math:`\mathrm{tol}=10^{-8}`.

Both solvers are limited to a maximum of 100 iterations.

For small problem sizes, numerical correctness can be validated
by running the following tests on both CPU and GPU systems:

.. code-block:: console

    mpirun -n 1 amg -problem 1 -n 100 100 100 -P 1 1 1
    mpirun -n 1 amg -problem 2 -n 100 100 100 -P 1 1 1

To validate parallel execution, the same global problem sizes
can be run using eight MPI processes:

.. code-block:: console

    mpirun -n 8 amg -problem 1 -n 50 50 50 -P 2 2 2
    mpirun -n 8 amg -problem 2 -n 50 50 50 -P 2 2 2

The output reports the number of solver iterations
(``Iterations``) and the final relative residual norm
(``Final Relative Residual Norm``).

All runs must satisfy the prescribed convergence criteria.
The iteration counts and final residual norms are not required
to match exactly across platforms or MPI process decompositions.

For full-scale runs, the same convergence criteria must be
satisfied at the target problem size and MPI process count.
The final relative residual norm must be finite and satisfy
the prescribed tolerance without modifying the solver parameters.

.. _amg2023-memory-usage:


Memory Usage
============

AMG2023's memory requirements vary with the problem size and solver
configuration. For GPU-enabled runs, the benchmark uses Umpire to manage
device memory. The ``-dev_pool_size`` runtime parameter specifies the size of
the device-memory pool allocated for each MPI rank. Its value is an integer
number of gigabytes per rank, with a minimum size of 1 GB.

The ``-printstats`` option reports *memory complexity*: the total number of
nonzeros in the system and interpolation matrices across all levels, divided
by the number of nonzeros in the original matrix. A memory complexity of
:math:`m_c` indicates that these matrices require approximately :math:`m_c`
times as much storage as the original matrix. This metric excludes memory used
for communication, vectors, and auxiliary computations. The output also
includes the high-water mark of the Umpire device-memory pool for each rank.

The tables and figure below summarize approximate node-level memory usage for
Problem 1 (AMG-GMRES with a 27-point stencil) and Problem 2 (AMG-PCG, 7pt stencil,
with 1 level aggressive coarsening) on a single El Capitan node with four AMD
MI300A GPUs. The measurements cover increasingly large cubic problems of
size :math:`n \times n \times n` per GPU.

.. csv-table:: Problem 1: El Capitan Memory Usage on 1 Node (4 GPUs), problem size/GPU n x n x n
   :header-rows: 1
   :align: center
   :file: data/amg2023_problem1_memory_usage_rocm.csv

.. csv-table:: Problem 2: El Capitan Memory Usage on 1 Node (4 GPUs), problem size/GPU n x n x n
   :header-rows: 1
   :align: center
   :file: data/amg2023_problem2_memory_usage_rocm.csv

.. image:: plots/amg2023_memory_usage_rocm.png
   :align: center

.. _amg2023-weak-scaling:

Baseline on El Capitan
======================

Weak scaling performance of AMG2023 problem 1 and problem 2 on El Capitan (AMD Epyc + AMD MI300A) is provided as follows.

Problem 1
---------

For problem 1, a grid size of 210 x 210 x 210 is weak scaled on El Capitan

.. _table-p1-weak-scaling:
.. csv-table:: Problem 1 weak-scaling results on El Capitan
   :header-rows: 1
   :align: center
   :file: data/amg2023_problem1_weak_rocm.csv

The 384-node result in the table above is the baseline FOM for one El Capitan
Scalable Unit.

.. image:: plots/amg2023_problem1_weak_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/amg2023_problem1_caliper_weak_rocm.png
   :align: center

Problem 2
---------

For problem 2, a grid size of 350 x 350 x 350 is weak scaled on El Capitan

.. _table-p2-weak-scaling:
.. csv-table:: Problem 2 weak-scaling results on El Capitan
   :header-rows: 1
   :align: center
   :file: data/amg2023_problem2_weak_rocm.csv

The 384-node result in the table above is the baseline FOM for one El Capitan
Scalable Unit.

.. image:: plots/amg2023_problem2_weak_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/amg2023_problem2_caliper_weak_rocm.png
   :align: center

Performance Projection
======================

The final rows of Tables :numref:`table-p1-weak-scaling` (Problem 1) and
:numref:`table-p2-weak-scaling` (Problem 2) provide the baseline problem sizes
and performance for one Scalable Unit (SU) of El Capitan.

To project AMG2023 performance for an SU, choose the local spatial dimensions
(``nx``, ``ny``, and ``nz``) so that :math:`nx \times ny \times nz` is the
desired problem size per GPU. Choose the corresponding processor decomposition
(``px``, ``py``, and ``pz``) to match the size of the SU. Select the per-GPU
problem size so that the benchmark uses 20% of the **GPU** memory available on each node
of the SU.

Use the El Capitan memory measurements in :ref:`amg2023-memory-usage` to choose
a problem size that meets this memory target. Then use the weak-scaling results
in :ref:`amg2023-weak-scaling` to project performance at the scale of the SU.


References
==========

All references are available at https://github.com/hypre-space/hypre/wiki/Publications :

Van Emden Henson and Ulrike Meier Yang, "BoomerAMG: A Parallel Algebraic Multigrid Solver and Preconditioner", Appl. Num. Math. 41 (2002), pp. 155-177.

Hans De Sterck, Ulrike Meier Yang and Jeffrey Heys, "Reducing Complexity in Parallel Algebraic Multigrid Preconditioners", SIAM Journal on Matrix Analysis and Applications 27 (2006), pp. 1019-1039.

Hans De Sterck, Robert D. Falgout, Josh W. Nolting and Ulrike Meier Yang, "Distance-Two Interpolation for Parallel Algebraic Multigrid", Numerical Linear Algebra with Applications 15 (2008), pp. 115-139.

Ulrike Meier Yang, "On Long Range Interpolation Operators for Aggressive Coarsening", Numerical Linear Algebra Appl.,  17 (2010), pp. 453-472.

Allison Baker, Rob Falgout, Tzanio Kolev, and Ulrike Yang, "Multigrid Smoothers for Ultraparallel Computing", SIAM J. Sci. Comput., 33 (2011), pp. 2864-2887.

Rui Peng Li, Bjorn Sjogreen, Ulrike Yang, "A New Class of AMG Interpolation Methods Based on Matrix-Matrix Multiplications", SIAM Journal on Scientific Computing, 43 (2021), pp. S540-S564, https://doi.org/10.1137/20M134931X

Rob Falgout, Rui Peng Li, Bjorn Sjogreen, Lu Wang, Ulrike Yang, "Porting hypre to Heterogeneous Computer Architectures: Strategies and Experiences", Parallel Computing, 108, (2021), a. 102840
