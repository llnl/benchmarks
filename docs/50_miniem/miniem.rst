*******
Mini-EM
*******

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

This is the documentation for the benchmark Mini-EM. The content herein was
created by the following authors (in alphabetical order).

- `Anthony M. Agelastos <mailto:amagela@sandia.gov>`_
- `Zakari Echo <mailto:zeckert@sandia.gov>`_
- `James Elliott <mailto:jjellio@sandia.gov>`_
- `Christian A. Glusa <mailto:caglusa@sandia.gov>`_
- `Roger P. Pawlowski <mailto:rppawlo@sandia.gov>`_
- `Joel O. Stevenson <mailto:josteve@sandia.gov>`_

This material is based upon work supported by the Sandia National Laboratories
(SNL), a multimission laboratory managed and operated by National Technology and
Engineering Solutions of Sandia under the U.S. Department of Energy's National
Nuclear Security Administration under contract DE-NA0003525. Content herein
considered unclassified with unlimited distribution under SAND2023-01069O.


Purpose
=======

Mini-EM solves a first order formulation of Maxwell's equations of
electromagnetics. Mini-EM is the [Trilinos]_ proxy driver for the
em­electromagnetics sub-problem solved by EMPIRE and exercises the relevant
Trilinos components (i.e., Tpetra, Belos, MueLu, Ifpack2, Intrepid2, Panzer).


Problems
========

The goal is to utilize the specified version of Trilinos (see
:ref:`Mini-EMApplicationVersion`) and run the benchmark problem correctly.

For Mini-EM, the benchmark problem is driven by the Maxwell example input deck
"maxwell-large.xml" [Maxwell-Large]_. The problem describes a uniform mesh of a
3D box, which makes it well suited for scaling studies. The stock input file can
be found within the Trilinos repository at the aforementioned reference.

Useful parameters from this input deck are shown below.

.. code-block::

   <snip>
   23    <ParameterList name="Inline Mesh">
   <snip>
   28      <ParameterList name="Mesh Factory Parameter List">
   <snip>
   35        <Parameter name="X Elements" type="int" value="40" />
   36        <Parameter name="Y Elements" type="int" value="40" />
   37        <Parameter name="Z Elements" type="int" value="40" />

These parameters are described below.

``X Elements, Y Elements, Z Elements``
   This sets the size of the problem, which is the product of these three
   quantities. These parameters are set to other values in the cases shown
   herein. These values should be identical for the calculations herein.

The El Capitan weak-scaling data shown later in this document use
``X Elements = Y Elements = Z Elements = 124``.


.. _Mini-EMFigureOfMerit:

Figure of Merit
---------------

Each Mini-EM simulation writes out a Figure of Merit (FOM) block to STDOUT.
The relevant portion of this block is shown in the example below.

.. code-block::

   =================================
   FOM Calculation
   =================================
     Number of cells = 22879488
     Time for Belos Linear Solve = 26.1972 seconds
     Number of Time Steps (one linear solve per step) = 100
     FOM ( num_cells * num_steps / solver_time / 1000) = 87335.5 k-cell-steps per second
   =================================

The number of steps, specified with the ``--numTimeSteps`` command line option,
must be large enough so the time for the Belos Linear Solve is greater than 600
seconds, i.e., so the solver runs for at least 10 minutes. The figure of merit
is the bottom entry in this block, i.e., ``FOM ( num_cells * num_steps /
solver_time / 1000)``. Mini-EM reports this quantity in k-cell-steps per second;
reported ATS-6 plots convert it to G-cell-steps per second.

It is desired to capture the FOM for varying problem sizes that encompass
utilizing 35% to 75% of available memory. The ultimate goal is to maximize this
throughput FOM while utilizing at least 50% of available memory.


Source code modifications
=========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.

The authors of this benchmark invite vendors to propose algorithmic
improvements that: (1.) do not alter the current Multigrid solver approach; and
(2.) follow the advice given in previous subsections. Please email the authors
with any questions about what is or is not in scope. Some additional guidance is
provided below.

A minimum of one level of V-cycle is required for both sub-hierarchies to ensure
the Trilinos MueLu Algebraic Multigrid (AMG) code path is exercised. This
behavior is reflected in the benchmark problem and needs to be preserved with
vendor changes. In essence, the solver sets up two sub-problems, and each is
solved using AMG. Example Multigrid output that demonstrates this is below. It
is appropriate for the following characteristics of this output to be preserved.

* ``Scalar`` should be ``double`` (e.g., line 838)
* ``Number of levels`` should be at least ``2`` (e.g., line 839)
* ``Cycle type`` should be ``V`` (e.g., line 842)

.. code-block::

   835 --------------------------------------------------------------------------------
   836 ---                            Multigrid Summary RefMaxwell coarse (1,1)     ---
   837 --------------------------------------------------------------------------------
   838 Scalar              = double
   839 Number of levels    = 2
   840 Operator complexity = 1.02
   841 Smoother complexity = 1.07
   842 Cycle type          = V
   843
   844 level  rows   nnz      nnz/row  c ratio  procs
   845   0  21510  1840968  85.59                 5
   846   1  687    29525    42.98    31.31        1

Additionally, there are a couple of parameters within "solverMueLu.xml" that
should not be altered since changes will impact the Multigrid work. The
specified target size for the coarse grid problems should not be modified. These
parameters are highlighted below for reference.

.. code-block::
   :emphasize-lines: 10,12

   <ParameterList name="Linear Solver">
     <ParameterList name="Preconditioner Types">
       <ParameterList name="Teko">
         <ParameterList name="Inverse Factory Library">
           <ParameterList name="Maxwell">
             <ParameterList name="S_E Preconditioner">
               <ParameterList name="Preconditioner Types">
                 <ParameterList name="MueLuRefMaxwell">
                   <ParameterList name="refmaxwell: 11list">
                     <Parameter name="coarse: max size" type="int" value="2500"/>
                   <ParameterList name="refmaxwell: 22list">
                     <Parameter name="coarse: max size" type="int" value="2500"/>


System Information
==================

The platforms utilized for benchmarking activities are listed and described
below.

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`ElCapitanSystemDescription`)
* Commodity Technology System 2 (CTS-2) GPU system Hops (see
  :ref:`HopsSystemDescription`)


Building
========

.. _Mini-EMApplicationVersion:

Application Version
-------------------

The documented El Capitan build uses Trilinos commit
``69ba8f3fead89050a3cf7111ae741d2283d3071e``. The clone helper below records
this checkout explicitly.

Refer to [TrilinosBuild]_ for guidance on configuring, building, and installing Trilinos for Mini-EM.

Instructions will be provided on how to build Mini-EM for the following systems:

* Generic (see :ref:`Mini-EMBuildGeneric`)
* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`Mini-EMBuildATS4`)
* CTS-2 GPU system Hops (see :ref:`Mini-EMBuildHops`)


.. _Mini-EMBuildGeneric:

Generic
-------

The Trilinos Framework team maintains a set of supported CI environments in the
`Trilinos containers repository <https://github.com/trilinos/containers>`_. Each
Dockerfile is standalone, is built on top of a UBI base image, and builds up
through the Trilinos TPL stack; the containers do not build Trilinos itself.

Trilinos also provides the ``commonTools/pr_reproducer`` script, which includes
easy-to-use tools for configuring and building different Trilinos
configurations. Work is ongoing to extend this script so that the same
infrastructure can be used for arbitrary development inside the same supported
environments.

These CI environments and the ``pr_reproducer`` workflow are the recommended
starting points for generic Mini-EM builds because they provide known Trilinos
TPL configurations before site-specific system instructions are applied.


.. _Mini-EMBuildATS4:

El Capitan
----------

The El Capitan build is driven by a small wrapper script and a site-specific
ATDM environment helper. The top-level scripts are provided below for reference
and download.

The source clone helper checks out the Trilinos commit used for the documented
El Capitan build. It can be downloaded from :download:`clone--miniem.sh
<clone--miniem.sh>`.

.. literalinclude:: clone--miniem.sh
   :language: sh

The El Capitan build wrapper can be downloaded from
:download:`build--elcapitan--miniem--modern.sh
<build--elcapitan--miniem--modern.sh>`.

.. literalinclude:: build--elcapitan--miniem--modern.sh
   :language: bash

This wrapper assumes the support scripts
:download:`build-trilinos-classic2.sh <build-trilinos-classic2.sh>` and
:download:`jje_atdm2.sh <jje_atdm2.sh>` are in the same directory. The wrapper
sets the Mini-EM source tree to ``./miniem`` and the installation root to
``./install`` by default. It also creates compatibility symlinks named
``Trilinos`` and ``trilinos`` that point to the ``miniem`` checkout.

The build configuration enables HIP, uses the AMD/ROCm toolchain, targets the
GFX942 APU architecture, builds static libraries, enables the Mini-EM
example/test binaries, and installs the result. A representative successful build
used ``ROCM_VERSION=7.14.0``, produced a build directory under
``/tmp/$USER/build/<build-id>/trilinos``, installed under
``./install/<build-id>/trilinos``, and completed the configure/build/install
workflow in approximately 15 minutes.


.. _Mini-EMBuildHops:

Hops
----

The Hops build uses a Spack environment and a CUDA/Hopper Trilinos configure
script. The environment loader can use an existing ``empire-hops`` Spack
environment or build the required TPL stack when requested.

The Hops environment script can be downloaded from
:download:`load-env-spack-2026-07.sh <load-env-spack-2026-07.sh>`.

.. literalinclude:: load-env-spack-2026-07.sh
   :language: bash

For the documented Hops setup, source the environment loader with ``-b``, ``-p``,
and ``-c``. These options build the TPL stack, set Sandia proxies, and select the
CUDA path, respectively.

.. code-block:: bash

   source ./load-env-spack-2026-07.sh -b -p -c

The Hops Trilinos CUDA configure script can be downloaded from
:download:`configure-trilinos-spack-2026-07-cuda.sh
<configure-trilinos-spack-2026-07-cuda.sh>`.

.. literalinclude:: configure-trilinos-spack-2026-07-cuda.sh
   :language: bash

After the environment is active, configure, build, and install Mini-EM-enabled
Trilinos with the following commands.

.. code-block:: bash

   ./configure-trilinos-spack-2026-07-cuda.sh
   ninja -k0
   ninja install

The Hops scripts assume ``BUILD_BASE_DIR`` is the current working directory. The
source tree is expected at ``$BUILD_BASE_DIR/Trilinos``, Spack is rooted at
``$BUILD_BASE_DIR/spack``, and Trilinos installs to
``$BUILD_BASE_DIR/install-trilinos``. The configuration enables CUDA, CUSPARSE,
CUSOLVER, CUBLAS, Kokkos CUDA, Tpetra CUDA, and the Kokkos ``HOPPER90``
architecture. It also configures four GPUs per node via
``Trilinos_CUDA_NUM_GPUS=4`` and disables Tpetra's GPU-aware MPI assumption with
``TPETRA_ASSUME_GPU_AWARE_MPI=0``.

The provided environment log demonstrates this setup using GCC 12.3.0, CUDA
12.8.0, OpenMPI 4.1.6, Spack ``empire-hops``, and Spack-provided TPLs including
CMake, Ninja, HDF5, parallel NetCDF, NetCDF-C, OpenBLAS, ccache, and GoogleTest.


Kokkos Tools Memory Profiling
-----------------------------

The general Kokkos Tools memory-profiling workflow is described in
:ref:`KokkosToolsMemoryProfiling`. Mini-EM provides helper scripts to clone and
build Kokkos Tools with the Mini-EM runtime environments used for El Capitan and
Hops. Kokkos Tools should be built separately for each application environment.

The source clone helper can be downloaded from
:download:`kokkos_tools_clone.sh <kokkos_tools_clone.sh>`.

.. literalinclude:: kokkos_tools_clone.sh
   :language: sh

After cloning Kokkos Tools and before building the Space Time Stack, manually
enable MPI support in ``kokkos-tools/profiling/space-time-stack/Makefile`` as
described in :ref:`KokkosToolsMemoryProfiling`.

The El Capitan Kokkos Tools build wrapper can be downloaded from
:download:`kokkos_tools_build_elcapitan.sh <kokkos_tools_build_elcapitan.sh>`.
It sources the generated Mini-EM ``load-jje-env.sh`` runtime environment by
default; set ``MINIEM_ENV_SCRIPT`` to override that path.

.. literalinclude:: kokkos_tools_build_elcapitan.sh
   :language: bash

The Hops Kokkos Tools build wrapper can be downloaded from
:download:`kokkos_tools_build_hops.sh <kokkos_tools_build_hops.sh>`. It sources
``load-env-spack-2026-07.sh -c`` before building the Space Time Stack.

.. literalinclude:: kokkos_tools_build_hops.sh
   :language: bash

The following environment helpers set ``KOKKOS_TOOLS_LIBS`` to the Mini-EM-local
Space Time Stack build for El Capitan and Hops, respectively.

.. literalinclude:: kokkos_tools_env_elcapitan.sh
   :language: bash

.. literalinclude:: kokkos_tools_env_hops.sh
   :language: bash


Running
=======

Instructions are provided on how to run Mini-EM for the systems below (ATS-4 /
Hops).


El Capitan
----------

The El Capitan run workflow uses a small Flux-based run bundle. The key scripts
are provided below for reference and download.

The top-level sweep script submits one or more node-count jobs for one or more
base element counts. It can be downloaded from :download:`memory-sweep.sh
<memory-sweep.sh>`.

.. literalinclude:: memory-sweep.sh
   :language: bash

The Flux batch wrapper can be downloaded from :download:`job-with-retry.sh
<job-with-retry.sh>`. It creates a per-case retry directory, copies the XML
inputs and run helper into that directory, symlinks the Mini-EM executable, and
runs the case.

.. literalinclude:: job-with-retry.sh
   :language: bash

The run helper can be downloaded from :download:`interactive.sh
<interactive.sh>`. It loads the runtime environment, sets GPU-aware MPI and ROCm
runtime variables, computes the MPI rank count as four ranks per node, weak-scales
the element count by ``nodes^(1/3)``, and launches ``PanzerMiniEM_BlockPrec.exe``
with the benchmark input deck.
To collect Kokkos Tools memory data, uncomment or otherwise set the
``KOKKOS_TOOLS_LIBS`` line in this script so that it points to the Mini-EM-local
``kp_space_time_stack.so`` built using the instructions in
:ref:`KokkosToolsMemoryProfiling`.

.. literalinclude:: interactive.sh
   :language: bash

The runtime input files used by this workflow are:

* :download:`maxwell-large.xml <maxwell-large.xml>`
* :download:`solverMueLu.xml <solverMueLu.xml>`
* :download:`solverMueLuCuda.xml <solverMueLuCuda.xml>`

The run directory must also contain ``PanzerMiniEM_BlockPrec.exe`` or a symlink
to the installed executable, plus the ``load-jje-env.sh`` file generated by the
El Capitan build/install workflow. The checked-in run scripts expect
``load-jje-env.sh`` to be present in the run directory.

For the El Capitan data shown in this document, the base single-node element
count is ``124``. The run helper scales this base count for each node count so
that the global problem weak-scales with the allocation size. To submit the
1- through 384-node sweep used by the run bundle, execute the following from the
run directory.

.. code-block:: bash

   MINIEM_ELEMENTS_LIST=124 MINIEM_NODE_LIST="1 2 4 8 16 32 64 128 256 384" ./memory-sweep.sh

Each submitted job creates a directory named with the node count, base element
count, Flux job id, timestamp, and retry number, for example
``retry-N0384-E124-F<fluxid>-T00-D<timestamp>-R<random>``. The Mini-EM stdout
and stderr files in those directories contain the FOM block described in
:ref:`Mini-EMFigureOfMerit`.

After the jobs complete, extract the FOM data with
:download:`extract-fom-scaling-csv.sh <extract-fom-scaling-csv.sh>`.

.. literalinclude:: extract-fom-scaling-csv.sh
   :language: sh

.. code-block:: bash

   ./extract-fom-scaling-csv.sh miniem-scale-fom.csv

The extraction script scans ``retry-*`` directories, reads the Mini-EM FOM line,
and writes a CSV with FOM normalized to G-cell-steps per second per node.


Hops
----

The Hops run workflow uses SLURM and launches Mini-EM with ``mpiexec``. The key
scripts are provided below for reference and download.

The top-level Hops memory/performance sweep script submits one or more SLURM jobs
for one or more base element counts. It can be downloaded from
:download:`memory-sweep-hops.sh <memory-sweep-hops.sh>`.

.. literalinclude:: memory-sweep-hops.sh
   :language: bash

The SLURM retry wrapper can be downloaded from :download:`job-with-retry-hops.sh
<job-with-retry-hops.sh>`. It creates a per-case retry directory, copies the XML
inputs and run helper into that directory, symlinks the Mini-EM executable, and
runs the case.

.. literalinclude:: job-with-retry-hops.sh
   :language: bash

The Hops run helper can be downloaded from :download:`interactive-hops.sh
<interactive-hops.sh>`. It loads the documented Hops CUDA environment, sets the
MPI rank count to four ranks per node, weak-scales the element count by
``nodes^(1/3)``, and launches ``PanzerMiniEM_BlockPrec.exe`` with ``mpiexec``.
It sets ``KOKKOS_TOOLS_LIBS`` by default to the Mini-EM-local Space Time Stack
path used for the Hops memory/performance sweep; override or unset this variable
if a different Kokkos Tools build should be used.

.. literalinclude:: interactive-hops.sh
   :language: bash

The Hops run directory must contain ``PanzerMiniEM_BlockPrec.exe`` or a symlink
to the installed executable, plus the runtime XML files used by the benchmark.
The checked-in scripts expect the same XML files listed in the El Capitan run
workflow, including ``maxwell-large.xml``, ``solverMueLu.xml``, and
``solverMueLuCuda.xml``.

For the Hops single-node memory/performance sweep, run the following from the run
directory.

.. code-block:: bash

   MINIEM_ELEMENTS_LIST="64 $(seq 96 128)" MINIEM_NODE_LIST="1" ./memory-sweep-hops.sh

Each submitted job creates a directory named with the node count, base element
count, SLURM job id, timestamp, and retry number, for example
``retry-N0001-E124-S<slurmid>-T00-D<timestamp>-R<random>``. The Mini-EM stdout
and stderr files in those directories contain the FOM block described in
:ref:`Mini-EMFigureOfMerit`.


Validation
===========

Mini-EM provides a correctness check based on the Maxwell analytic solution
input deck "maxwell-analyticSolution.xml" [Maxwell-AnalyticSolution]_. This will
output analytic error values (see below for an example) and will cause the
simulation to fail, returning a non-zero exit code, if it exceeds appropriate
thresholds. This should be used to verify the build of Mini-EM upon the system
to assess both the used programming environment and any changes made to the
benchmark.

.. code-block::
   :emphasize-lines: 2

   The Belos solver "GMRES block system" of type ""Belos::BlockGmresSolMgr": {Flexible: true, Num Blocks: 10, Maximum Iterations: 10, Maximum Restarts: 20, Convergence Tolerance: 1e-08}" returned a solve status of "SOLVE_STATUS_CONVERGED" in 1 iterations with total CPU time of 0.0189103 sec
   L2 Error E maxwell - analyticSolution = 0.0566793

   * finished time step 6, t = 5e-09
   **************************************************

This case can be run by following the overall run instructions and replacing the
benchmark input file with "maxwell-analyticSolution.xml". Example output of a
failed case is provided below; note that this case exited with an exit code of
134.

.. code-block::

   what():  /path/to/trilinos/packages/panzer/mini-em/example/BlockPrec/main.cpp:690:

   Throw number = 1

   Throw test that evaluated to true: !( (std::sqrt(Thyra::get_ele(*g,0))) < (0.065) )

   Error, (std::sqrt(Thyra::get_ele(*g,0)) = 0.0819696) < (0.065 = 0.065)! FAILED!
   terminate called after throwing an instance of 'std::out_of_range'
   what():  /path/to/trilinos/packages/panzer/mini-em/example/BlockPrec/main.cpp:690:


Memory Usage
============

Mini-EM memory usage depends on the selected problem size and the Trilinos
Multigrid / solver configuration. The input-deck element counts directly
control the mesh size and therefore the amount of GPU memory consumed by the
run.


.. _Mini-EMMemoryUsageElCapitan:

El Capitan - Single Node Memory and Problem Size
------------------------------------------------

The table and figure below show single-node El Capitan memory usage as the
Mini-EM problem size is varied. The data are provided in
:download:`miniem-memory-performance.csv <miniem-memory-performance.csv>`.

.. note::

   The memory values in this section are for a single MPI rank/GPU, not for the
   whole compute node.

.. csv-table:: Mini-EM single-node memory and performance on El Capitan
   :file: miniem-memory-performance.csv
   :header-rows: 1
   :align: center

.. figure:: miniem-memory-performance.png
   :alt: Mini-EM single-rank/GPU HIP memory usage on El Capitan as elements in each dimension vary.
   :align: center
   :width: 90%

   Mini-EM single-rank/GPU HIP memory usage on El Capitan as elements in each
   dimension vary.


.. _Mini-EMMemoryUsageHops:

Hops - Single Node Memory and Problem Size
------------------------------------------

The table and figure below show single-node Hops CUDA memory usage as the Mini-EM
problem size is varied. The data are provided in
:download:`hops-memory-performance.csv <hops-memory-performance.csv>`.

.. note::

   The memory values in this section are from the Kokkos Tools ``KOKKOS CUDA
   SPACE`` report described in :ref:`KokkosToolsMemoryProfiling`, not for the
   whole compute node. Only completed ``mpiexec`` runs are included in the table.

.. csv-table:: Mini-EM single-node memory and performance on Hops
   :file: hops-memory-performance.csv
   :header-rows: 1
   :align: center

.. figure:: hops-memory-performance.png
   :alt: Mini-EM single-rank/GPU CUDA memory usage on Hops as elements in each dimension vary.
   :align: center
   :width: 90%

   Mini-EM single-rank/GPU CUDA memory usage on Hops as elements in each
   dimension vary.


Baseline on El Capitan
======================

Weak-scaling / baseline results for El Capitan will be presented here.


Compute Figure of Merit
-----------------------

As described in :ref:`Mini-EMFigureOfMerit`, Mini-EM reports the FOM in
k-cell-steps per second. For the El Capitan weak-scaling results, this value is
converted to G-cell-steps per second by dividing by 1,000,000. The plotted
quantity is FOM per node, i.e., the G-cell-steps per second value divided by the
node count.


El Capitan - Single Node
------------------------

The single-node El Capitan performance results are reported together with the
memory sweep in :ref:`Mini-EMMemoryUsageElCapitan`. That table varies the element
count in each dimension and reports both the Mini-EM FOM and the corresponding
HIP memory usage per MPI rank/GPU.


El Capitan - Many Nodes
-----------------------

.. _Mini-EMResultsElCapitanScale:

The weak-scaling data use ``X Elements = Y Elements = Z Elements = 124`` in the
Mini-EM input deck. The data are provided in
:download:`elcapitan-weakscaling.csv <elcapitan-weakscaling.csv>`.

.. csv-table:: Mini-EM weak-scaling results on El Capitan
   :file: elcapitan-weakscaling.csv
   :header-rows: 1
   :widths: 15 30 30 25

.. figure:: elcapitan-weakscaling.png
   :alt: Mini-EM weak-scaling FOM on El Capitan from 1 to 384 nodes for X, Y, and Z element counts of 124, with parallel efficiency annotations.
   :align: center
   :width: 90%

   Mini-EM weak-scaling Figure of Merit on El Capitan for ``X Elements = Y
   Elements = Z Elements = 124``. Point annotations show the corresponding
   parallel efficiency at each node count.


Supplemental Results on Hops
============================

Single-node Hops performance results are reported together with the memory sweep
in :ref:`Mini-EMMemoryUsageHops`.


Hops - Single Node
------------------

The single-node Hops performance results are reported together with the memory
sweep in :ref:`Mini-EMMemoryUsageHops`. That table varies the element count in
each dimension and reports both the Mini-EM FOM and the corresponding CUDA memory
usage per MPI rank/GPU.


Performance Projection
======================

For a target system, vendors should select the Mini-EM element count so that the
benchmark uses greater than or equal to 50% of the available memory on the
primary compute engine. On GPU systems, this target applies to GPU memory; on
CPU-only systems, this target applies to the relevant CPU memory available to the
computation.

First, scale the problem size on a single node by varying the number of elements
while keeping the ``X Elements``, ``Y Elements``, and ``Z Elements`` values equal.
Then, weak-scale from a single node to an arbitrary number of nodes by scaling the
base element count by the cube root of the node count. The run scripts implement
this scaling as follows.

.. code-block:: bash

   export MINIEM_ELEMENTS=$(awk -v foo="${MINIEM_ELEMENTS}" -v bar="${MINIEM_NUM_NODES}" 'BEGIN {
       print int(foo * exp(log(bar) / 3))
   }')

Mini-EM throughput generally improves as the problem size increases, so it is
valuable to run the largest problem that is practical. However, the selected
problem size should leave enough memory headroom for communication buffers,
solver setup, runtime variation, and scaling to the intended node counts. The
single-node memory data in :ref:`Mini-EMMemoryUsageElCapitan` should be used to
choose an initial problem size, and weak-scaling runs should then confirm that
the selected size remains stable and performant across the projected allocation
range.


References
==========

.. [Trilinos] M. A. Heroux and R. A. Bartlett and V. E. Howle and R. J. Hoekstra
              and J. J. Hu and T. G. Kolda and R. B. Lehoucq and K. R. Long
              and R. P. Pawlowski and E. T. Phipps and A. G. Salinger and H. K.
              Thornquist and R. S. Tuminaro and J. M. Willenbring and A.
              Williams and K. S. Stanley, 'An Overview of the Trilinos Project',
              2005, ACM Trans. Math. Softw., Volume 31, No. 3, ISSN 0098-3500.
.. [TrilinosBuild] R. A. Bartlett, 'Trilinos Configure, Build, Test, and Install
                   Reference Guide', 2023. [Online]. Available:
                   https://docs.trilinos.org/files/TrilinosBuildReference.html.
                   [Accessed: 26- Mar- 2023]
.. [Maxwell-Large] Trilinos developers, 'maxwell-large.xml', 2024. [Online]. Available:
                   https://github.com/trilinos/Trilinos/blob/master/packages/panzer/mini-em/example/BlockPrec/maxwell-large.xml. [Accessed: 22- Feb- 2024]
.. [Maxwell-AnalyticSolution] Trilinos developers,
                   'maxwell-analyticSolution.xml', 2024. [Online]. Available:
                   https://github.com/trilinos/Trilinos/blob/master/packages/panzer/mini-em/example/BlockPrec/maxwell-analyticSolution.xml. [Accessed: 22- Feb- 2024]
