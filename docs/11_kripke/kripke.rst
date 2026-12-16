******
Kripke
******

https://github.com/LLNL/Kripke

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

Purpose
=======

Kripke is a scalable 3D Sn deterministic particle transport code.
Its primary purpose is to research how data layout, programming paradigms and architectures affect the implementation and performance of Sn transport.
A main goal of Kripke is to investigate how different data-layouts affect instruction, thread, and task level parallelism, and the implications on overall solver performance.

Kripke supports storage of angular fluxes (Psi) using all six striding orders (or "nestings") of Directions (D), Groups (G), and Zones (Z), and provides computational kernels specifically written for each of these nestings.
Most Sn transport codes are designed around one of these nestings, which is an inflexibility that leads to software engineering compromises when porting to new architectures and programming paradigms.

Early research has found that the problem dimensions (zones, groups, directions, scattering order) and the scaling (number of threads and MPI tasks), can make a profound difference in the performance of each of these nestings.
To our knowledge, this is a capability unique to Kripke, and should provide key insight into how data-layout affects Sn solver performance.
An asynchronous MPI-based parallel sweep algorithm is provided, which employs the concepts of Group Sets (GS), Zone Sets (ZS), and Direction Sets (DS), borrowed from the [Texas A&M code PDT](https://multiphysics.engr.tamu.edu/research-topics/parallel-deterministic-transport/).

As we explore new architectures and programming paradigms with Kripke, we will be able to incorporate these findings and ideas into our larger codes.
The main advantages of using Kripke for this exploration is that it's light-weight (i.e. easily refactored and modified), and it gets us closer to the real question we want answered: "What is the best way to layout and traverse data in parallel in an Sn code on a given architecture+programming-model?" instead of the more commonly asked question "What is the best way to map my existing Sn code to a given architecture+programming-model?".


Problems
========

The problem of interest for Kripke will be run with 48 energy groups, 80 angles, 80 direction-sets, and the number of zones can be varied as described in :ref:`kripke-projection`. The problem will be run with a GDZ loop ordering, which means the kernels will run the dimensions of the problem in the following order from the outer-most to the inner-most loop: energy groups, directions (angles), and zones.

Figure of Merit
===============

The figure of merit (FOM) is the grind time generated from the Kripke output. It measures the amount of time required per iteration to solve each unknown.

Source code modifications
==========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.
For Kripke, we define the following restrictions on source code modifications:

* Kripke must use RAJA as the portability library, available at https://github.com/LLNL/RAJA . While source code changes to RAJA can be proposed, RAJA and its dependencies in Kripke may not be removed or replaced with any other library.

* Kripke must use Umpire, a portable memory management library that provides memory allocation, pooling, and data transfers across CPU and GPU memory spaces, available at https://github.com/llnl/Umpire . While source code changes to Umpire can be proposed, Umpire and its dependencies in Kripke may not be removed or replaced with any other library.

* Kripke should use CHAI as a copy-hiding array abstraction to automatically migrate data between memory spaces. CHAI is available at https://github.com/llnl/chai .

* Changes cannot be made to the loop ordering defined in the problem, i.e. GDZ must stay the same. However, tiling and other loop optimizations can be made provided that the loop ordering of GDZ remains unchanged.

* Although the problem of interest requires 48 energy groups, and 80 angles, these values cannot be assumed to be constant. Compiler or code optimizations targeted at these values are not allowed.

* Although the problem of interest uses the GDZ layout, Kripke provides kernels for all six data layouts (DGZ, DZG, GDZ, GZD, ZDG, and ZGD). Optimizations should ideally generalize to all layouts. At a minimum, an optimization that targets one layout or a subset of layouts must not decrease the performance of any other layout. For example, a change that improves GDZ performance but decreases ZGD performance is not permitted. Additionally, we will only consider optimizations that improve the target problem configuration layout of GDZ.

Building
========
To review the available Spack variants for Kripke, use

.. code-block:: bash

    spack info kripke

When Kripke is built using Spack, all the required libraries
are built automatically. When building without Spack, follow the linked build
instructions for Kripke's required libraries: :ref:`RAJA <library-raja>`,
:ref:`CHAI <library-chai>`, :ref:`Umpire <library-umpire>`, and
:ref:`camp <library-camp>`. :ref:`Adiak <library-adiak>` and
:ref:`Caliper <library-caliper>` are also required when Caliper
instrumentation is enabled.

Example of a GPU build:

With Spack:

.. code-block:: bash

    spack install kripke@1.2.8+rocm

or

.. code-block:: bash

    spack install kripke@1.2.8+cuda

To enable Caliper, use the variant ``+caliper``

Without Spack:

.. code-block:: bash

    git clone --branch v1.2.8 --recurse-submodules https://github.com/LLNL/Kripke.git
    cd Kripke
    cmake -S . -B build \
        -DCMAKE_CXX_COMPILER="${MPICXX}" \
        -Dcamp_DIR="${CAMP_INSTALL_PREFIX}/lib/cmake/camp" \
        -DRAJA_DIR="${RAJA_INSTALL_PREFIX}/lib/cmake/raja" \
        -Dchai_DIR="${CHAI_INSTALL_PREFIX}/lib/cmake/chai" \
        -Dumpire_DIR="${UMPIRE_INSTALL_PREFIX}/lib64/cmake/umpire" \
        -Dadiak_DIR="${ADIAK_INSTALL_PREFIX}/lib/cmake/adiak" \
        -Dcaliper_DIR="${CALIPER_INSTALL_PREFIX}/share/cmake/caliper" \
        -DENABLE_MPI=ON -DENABLE_CALIPER=ON -DENABLE_CHAI=ON \
        -DENABLE_HIP=ON -DHIP_ROOT_DIR=${ROCM_PATH} \
        -DCMAKE_HIP_ARCHITECTURES=${ROCM_ARCH} \
        -DHIP_HIPCC_FLAGS=--amdgpu-target=${ROCM_ARCH}
    cmake --build build -j

or

.. code-block:: bash

    git clone --branch v1.2.8 --recurse-submodules https://github.com/LLNL/Kripke.git
    cd Kripke
    cmake -S . -B build \
        -DCMAKE_CXX_COMPILER="${MPICXX}" \
        -DCMAKE_CUDA_HOST_COMPILER="${MPICXX}" \
        -DCMAKE_CUDA_COMPILER="${NVCC}" \
        -Dcamp_DIR="${CAMP_INSTALL_PREFIX}/lib/cmake/camp" \
        -DRAJA_DIR="${RAJA_INSTALL_PREFIX}/lib/cmake/raja" \
        -Dchai_DIR="${CHAI_INSTALL_PREFIX}/lib/cmake/chai" \
        -Dumpire_DIR="${UMPIRE_INSTALL_PREFIX}/lib64/cmake/umpire" \
        -Dadiak_DIR="${ADIAK_INSTALL_PREFIX}/lib/cmake/adiak" \
        -Dcaliper_DIR="${CALIPER_INSTALL_PREFIX}/share/cmake/caliper" \
        -DENABLE_MPI=ON -DENABLE_CALIPER=ON -DENABLE_CHAI=ON \
        -DENABLE_CUDA=ON \
        -DCMAKE_CUDA_ARCHITECTURES=${CUDA_ARCH} \
        -DCMAKE_CUDA_FLAGS="--extended-lambda"
    cmake --build build -j

*  GPU-aware MPI build options:

   The CMake host-config files contain Kripke's standard combinations
   of build options. ``ENABLE_MPI`` is turned on in nearly all of the
   host configurations, and the following are additional MPI-related
   options.

   * ``ENABLE_GPU_AWARE_MPI``: Enable MPI communication directly
     using GPU buffers. Requires MPI support, either CUDA or HIP
     support, and an MPI installation that accepts device buffers.

   * ``ENABLE_DIRECT_UMPIRE_PLANE_STORAGE``: Allocate the three
     communication plane-field arrays (``i``, ``j``, and ``k``)
     separately from the primary Umpire memory pool. This may help
     optimize GPU-aware MPI buffering.
     Requires ``ENABLE_GPU_AWARE_MPI=ON``.


Running
=======

On a system similar to El Capitan (Cray system with AMD CPUs and MI300A GPUs), the following environment variable needs to be set:

.. code-block:: bash

        export MPICH_GPU_SUPPORT_ENABLED=1

Furthermore on a system similar to El Capitan, one of the following environment variables should be set if ``ENABLE_GPU_AWARE_MPI`` and/or ``ENABLE_DIRECT_UMPIRE_PLANE_STORAGE`` are on. Either of these may improve GPU-aware MPI performance, depending on the system being used:

.. code-block:: bash

        export MPICH_NOLOCAL=1

        export MPICH_GPU_IPC_CACHE_MAX_SIZE=1000

Run Kripke with the desired problem parameters as follows:

.. code-block:: bash

        kripke.exe --layout GDZ --groups 48 --quad 80 --dset 80 --zones 200,200,100 --procs 2,2,1 --dev_pool_size 64

Scale the problem by modifying ``--zones <nzx,nzy,nzz>`` and ``--procs <px,py,pz>``.


Validation
==========

At the end of each iteration in Kripke, a particle count is produced, along with an associated change in particle count. See the example Kripke output:

.. code-block:: bash

        Steady State Solve

        iter 0: particle count=5.499225e+07, change=1.000000e+00

        iter 1: particle count=8.223750e+07, change=3.312996e-01

        iter 2: particle count=9.569370e+07, change=1.406174e-01

        iter 3: particle count=1.023260e+08, change=6.481557e-02

        iter 4: particle count=1.055884e+08, change=3.089706e-02

        iter 5: particle count=1.071896e+08, change=1.493820e-02

        iter 6: particle count=1.079737e+08, change=7.261910e-03

        iter 7: particle count=1.083568e+08, change=3.535318e-03

        iter 8: particle count=1.085435e+08, change=1.720397e-03

        iter 9: particle count=1.086344e+08, change=8.361880e-04

        Solver terminated

The CPU results of the per-iteration particle count and change are treated as
the ground truth, correct answers. To obtain the correct answers for a problem
configuration, simply run Kripke with the inputs desired on a CPU system. 
Particle counts and change on the proposed system must match the CPU-generated 
particle counts and change for every iteration, provided that the same Kripke 
input parameters are used in both the proposed system run and the CPU-generated 
run.

.. _kripke-memory-usage:

Memory Usage
============
Kripke uses CHAI and Umpire to manage GPU memory. During initialization, it
calculates the memory required for the selected problem size and preallocates
an Umpire device-memory pool accordingly. The ``--dev_pool_size`` runtime
parameter can be used to override the calculated pool size. Its value is an
integer number of gigabytes per rank.

When Kripke is configured with
``-DENABLE_DIRECT_UMPIRE_PLANE_STORAGE=ON``, it allocates the three plane-field
arrays (``i``, ``j``, and ``k``) in a separate Umpire GPU memory allocation, instead of from the
primary Umpire pool. This optimization can improve performance for smaller problem
sizes and is disabled by default, and requires GPU-aware MPI to be enabled via ``-DENABLE_GPU_AWARE_MPI=ON``.

The output log reports the memory used by each Kripke data array, the total
memory used, and the per-rank high-water mark of the Umpire device-memory pool.
The table and figure below show Umpire memory usage for a single El Capitan
node running four ranks (px=2, py=2, pz=1).

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/kripke_memory_usage_rocm.csv

.. image:: plots/kripke_memory_usage_rocm.png
   :align: center


.. _kripke-weak-scaling:

Baseline on El Capitan
======================

Throughput Scaling
------------------

Throughput performance of Kripke on a single node of El Capitan (AMD Epyc + AMD MI300A) running four ranks (px=2, py=2, pz=1) is provided within the following table and figure.

.. _kripke-table-elcap-throughput-scaling:
.. csv-table:: Kripke Throughput Scaling on El Capitan
   :header-rows: 1
   :align: center
   :file: data/kripke_throughput_rocm.csv

.. image:: plots/kripke_throughput_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/kripke_caliper_rocm_throughput.png
   :align: center

Results on NVIDIA H100
~~~~~~~~~~~~~~~~~~~~~~

Throughput performance of Kripke on a single node - 4 GPUs - of Intel(R) Xeon(R) + NVIDIA H100 (px=2, py=2, pz=1) is provided within the following table and figure.

.. csv-table::
   :header-rows: 1
   :align: center
   :file: data/kripke_throughput_cuda.csv

.. image:: plots/kripke_throughput_cuda.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/kripke_caliper_cuda_throughput.png
   :align: center


Weak Scaling
------------

Weak scaling performance of Kripke on El Capitan (AMD Epyc + AMD MI300A) is provided as follows.

.. _kripke-table-weak-scaling:
.. csv-table:: Kripke Weak Scaling
   :header-rows: 1
   :align: center
   :file: data/kripke_weak_rocm.csv

.. image:: plots/kripke_weak_rocm.png
   :align: center

Timings were captured using Caliper and are presented below.

.. image:: plots/kripke_caliper_weak_rocm.png
   :align: center

.. _kripke-projection:

Performance Projection
======================

The last row of Table :ref:`kripke-table-weak-scaling` captures the baseline
problem size and performance on a single Scalable Unit (SU) of El Capitan.

To project Kripke performance for a Scalable Unit (SU), scale the spatial
problem dimensions (``nzx``, ``nzy``, and ``nzz``) and the corresponding
processor decomposition (``px``, ``py``, and ``pz``) to match the size of the
SU. All other configuration options, including the number of groups, angles,
and directions, must remain unchanged. Select the spatial problem size so that
Kripke uses all available GPU memory on each node of the SU, or as much as possible
while completing the full benchmark run successfully.

Use the El Capitan results in :ref:`kripke-memory-usage` to select a problem
size that meets the memory target and :ref:`kripke-weak-scaling` to project
performance at the scale of the SU.
