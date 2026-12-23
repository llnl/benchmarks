******
Remhos
******

Purpose
=======

**Remhos** (REMap High-Order Solver) is a miniapp that solves the pure advection equations that are used to perform monotonic and conservative discontinuous field interpolation (remap) as part of the Eulerian phase in Arbitrary Lagrangian Eulerian (ALE) simulations.
It is available at https://github.com/CEED/Remhos .

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

Characteristics
===============

Problems
--------

The sample runs of interest are listed below. Those represent a bounded high-order remap of a simple scalar finite element field between two computational meshes.

    #. **3D Quadratic** This 3D problem uses a finite element order of 1. It corresponds to the Laghos 3D Quadratic problem (:ref:`Q2Q1 <LaghosProblems>`).
    #. **3D Cubic** This 3D problem uses a finite element order of 2. It corresponds to the Laghos 3D Cubic problem (:ref:`Q3Q2 <LaghosProblems>`).

The problem sizes and partitioning scheme for both problems can be set by the user from the command line. 
The finite element order is set using the `-o` command-line option. 
See :ref:`RunningRemhos` for how to run each of the different problems.


Figure of Merit
---------------

Remhos reports several FOMs in the terminal, based on the distinct phases of an advection-based remap calculation. All FOMs are reported in ``(megaDOFs x time steps) per second``, reflecting the throughput of the calculation.

* FOM RHS: construction of the right-hand side of the system.
* FOM INV: inverting the high-order operator, which is used to obtain a high-order unbounded (HO) solution.
* FOM LO:  computation of the low-order bounded (LO) approximation of the solution.
* FOM FCT: computation of the FCT solution, combining the LO and HO solutions to obtain a bounded high-order solution.
* **FOM**: performance metric combining all the above phases.


Source code modifications
=========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.

For Remhos, we define the following additional restrictions on source code modifications:

* Remhos must use MFEM and Hypre libraries, available at https://github.com/mfem/mfem and https://github.com/hypre-space/hypre. Hypre must be built with ``HYPRE_ENABLE_MIXEDINT=ON``.
* Remhos and MFEM must be built using RAJA, available at https://github.com/llnl/raja . Depending on system configuration, RAJA can be built with "CUDA" or "HIP" device backends.
* The listed command line parameter values for Remhos shown in :ref:`RunningRemhos` must be used without modifications. Adding the appropriate options to enable GPU execution or GPU-aware MPI is ok. Users may configure MPI to launch Remhos as desired. Example: on El Capitan in order to use GPU-aware MPI the `MPICH_GPU_SUPPORT_ENABLED` environment variable must be set.
* Hypre/MFEM/Remhos must be built with Umpire (https://github.com/LLNL/Umpire). The host memory allocator may be changed to any of the ones available in mfem. The device memory allocators must use Umpire pool(s), though the allocation strategy may be changed; for example: separate Umpire pools for Hypre and MFEM, using managed memory pools, etc.
* Solver parameters should remain unchanged (smoothers, coarsening, etc.). Remhos uses the default MFEM and Hypre parameters appropriate for each platform.
* Changes to MFEM must not remove support for features in MFEM. These include:

  - The mesh and finite element spaces must remain logically unstructured, capable of handling conforming and non-conforming meshes, and adaptive mesh refinement (AMR). Some of these features are not used by Remhos.
  - Bilinear forms and their extensions must continue to support arbitrary number of integrators of different types, possibly with each applied to overlapping subset regions of the domain via markers/attributes.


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
* RAJA: v2026.07.1
* Hypre: v3.2.0
* MFEM: v4.10
* Remhos: v2.0

To review the available Spack variants for Remhos, use

.. code-block:: bash

    spack info remhos

When Remhos is built using Spack, all the required libraries
are built automatically. When building without Spack, follow the linked build
instructions for Remhos's required libraries: :ref:`Umpire <library-umpire>`,
:ref:`RAJA <library-raja>`, :ref:`Hypre <library-hypre>`, and
:ref:`MFEM <library-mfem>`. Additionally, :ref:`Adiak <library-adiak>` and
:ref:`Caliper <library-caliper>` are required when Caliper
instrumentation is enabled.

Example of a GPU build:

With Spack:

.. code-block:: bash

    spack install remhos@2.0+rocm

or

.. code-block:: bash

    spack install remhos@2.0+cuda

To enable Caliper, use the variant ``+caliper``

Without Spack:

.. code-block:: bash

    git clone --branch v2.0 --recurse-submodules https://github.com/CEED/Remhos.git
    cd Remhos
    make -j \
      MFEM_DIR="${MFEM_DIR}" \
      CONFIG_MK="${MFEM_DIR}/share/mfem/config.mk" \
      TEST_MK="${MFEM_DIR}/share/mfem/test.mk" \
      CALIPER_DIR="${CALIPER_DIR}" ADIAK_DIR="${ADIAK_DIR}"

.. _RunningRemhos:

Running
=======

The main performance-related options are the device ``(-d)``, number of tasks ``(-n)``, the elements per task ``(-epm)``, and the finite element order ``(-o)``. Appropriate mesh and partitioning are generated automatically. The product of ``(-n)`` and ``(-epm)`` determines the mesh size. The order ``(-o)`` can also be increased, resulting in more work per mesh element. For example, for weak scaling, vary ``(-n)`` and fix ``(-epm)``; for strong scaling, make sure the product of ``(-n)*(-epm)`` is constant. The ``(-epm)`` value must be equal to that used for the corresponding Laghos problem (see :ref:`running Laghos <RunningLaghos>`)

Example run commands using the Laghos ``-epm`` values are given below..
  
.. code-block:: console
                
    # 3D Quadratic
    remhos -dim 3 -o 1 -p 10 -dt -1.0 -tf 0.5 -ho 3 -lo 5 -fct 2 -vs 1 -pa -ms 100 -epm 1835008 -d raja-gpu
    # 3D Cubic
    remhos -dim 3 -o 2 -p 10 -dt -1.0 -tf 0.5 -ho 3 -lo 5 -fct 2 -vs 1 -pa -ms 100 -epm 524288 -d raja-gpu

Available Remhos options for configuring the GPU compute and MPI:

  * ``-gam`` for GPU-aware MPI
  * ``-dev-pool-size`` for specifying an initial Umpire device memory pool size.

Validation
==========

For small problem sizes, code correctness is validated by running the following tests and comparing the final solution mass.
The following quantities must agree between the CPU and GPU runs:

.. code-block:: console
                
                mpirun -n 8 remhos -dim 3 -epm 512 -o 1 -p 10 -dt -1.0 -tf 0.5 -ho 3 -lo 5 -fct 2 -vs 1 -ms 5 -no-vis -pa
                Final mass u:  0.1160139998
                mpirun -n 8 remhos -dim 3 -epm 512 -o 2 -p 10 -dt -1.0 -tf 0.5 -ho 3 -lo 5 -fct 2 -vs 1 -ms 5 -no-vis -pa
                Final mass u:  0.1160152387

For full-scale runs, add ``-vn`` (``--verify-numerics``) to the command line.
For ``-ho 3 -lo 5 -fct 2``, this checks the HO mass-solve residual, checks the HO and LO solutions for NaNs and infinities,
and checks that the FCT correction is finite and preserves the LO element mass.
After each accepted time step, it checks that the solution is finite and does not overshoot the initial global maximum.
These checks execute on the GPU. Enabling -vn adds computational overhead.
Run it at the target scale for validation, and collect performance timings from otherwise identical runs without it.

A successful run prints ``Numerics verification: PASS``.
A failed check terminates the run with a nonzero exit status.
Full-scale runs are not required to match the small-problem reference masses above.

Memory Usage
============
For each task, the memory usage is determined by the number of elements per task ``(-n)`` and the finite-element order ``(-o)``.
The dominant contributors are the mesh data structures and the finite-element operator storage.

Let ``d`` denote the spatial dimension and ``r`` the number of uniform refinements in one dimension (``r ≈ (n)^(1/d)``).
The number of elements per task then scales as ``O(r^d)``. The storage required per element (mesh plus operators) depends on the polynomial order ``o``.
Because Remhos employs partial assembly, the per-element operator storage is optimal, scaling as ``O(o^d)``. Consequently, the total memory consumption per task scales as ``O(r^d o^d) = O((r o)^d)``.

Remhos uses Umpire to manage GPU memory. The ``--dev_pool_size`` runtime can be used to specify the device memory pool size. Its value is an integer number of gigabytes per rank.

The output log reports the per-rank high-water mark of the Umpire device-memory pool.
The table and figure below show Umpire memory usage for both problems of interest on a single El Capitan
node running four ranks.

3D Quadratic
------------

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/remhos_d3o1_memory_usage_rocm.csv

3D Cubic
--------

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/remhos_d3o2_memory_usage_rocm.csv


.. image:: plots/remhos_memory_usage_rocm.png
   :align: center


Baseline on El Capitan
==========================

Weak scaling performance of Remhos on El Capitan (AMD Epyc + AMD MI300A) for each order is provided as follows.

3D Quadratic
------------

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/remhos_d3o1_weak_rocm.csv

.. image:: plots/remhos_d3o1_weak_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/remhos_caliper_d3o1_weak_rocm.png
   :align: center

3D Cubic
--------

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/remhos_d3o2_weak_rocm.csv

.. image:: plots/remhos_d3o2_weak_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/remhos_caliper_d3o2_weak_rocm.png
   :align: center

Performance Projection
======================

The last row of each table in the above baselines captures the performance on a single Scalable Unit (SU) of El Capitan (384 nodes, 1536 GPUs).

To project Remhos performance for a Scalable Unit (SU), scale the number of MPI ranks to match the number of GPUs in the SU. Options related to problem/solver type and configurations must not be changed.

The `-epm` value used must be the same as that used for the Laghos benchmark. See :ref:`running Laghos <RunningLaghos>` for recommendations for selecting an appropriate `-epm` value.

References
==========

Remhos combines discretization methods described in the following articles:

R. Anderson, V. Dobrev, Tz. Kolev and R. Rieben,
Monotonicity in high-order curvilinear finite element arbitrary Lagrangian-Eulerian remap
(https://doi.org/10.1002/fld.3965),
International Journal for Numerical Methods in Fluids 77(5), 2015, pp. 249-273.

R. Anderson, V. Dobrev, Tz. Kolev, D. Kuzmin, M. Quezada de Luna, R. Rieben and V. Tomov,
High-order local maximum principle preserving (MPP) discontinuous Galerkin finite element method for the transport equation
(https://doi.org/10.1016/j.jcp.2016.12.031),
Journal of Computational Physics 334, 2017, pp. 102-124.

R. Anderson, V. Dobrev, Tz. Kolev, R. Rieben and V. Tomov,
High-order multi-material ALE hydrodynamics
(https://doi.org/10.1137/17M1116453),
SIAM Journal on Scientific Computing 40(1), 2018, pp. B32-B58.

H. Hajduk, D. Kuzmin, Tz. Kolev and R. Abgrall,
Matrix-free subcell residual distribution for Bernstein finite element discretizations of linear advection equations
(https://doi.org/10.1016/j.cma.2019.112658),
Computer Methods in Applied Mechanics and Engineering 359, 2020.

H. Hajduk, D. Kuzmin, Tz. Kolev, V. Tomov, I. Tomas and J. Shadid,
Matrix-free subcell residual distribution for Bernstein finite elements: Monolithic limiting
(https://doi.org/10.1016/j.compfluid.2020.104451),
Computers and Fluids 200, 2020.
