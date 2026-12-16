******
SPARTA
******

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

This is the documentation for the benchmark [SPARTA]_. The content
herein was created by the following authors (in alphabetical order).

- `Anthony M. Agelastos <mailto:amagela@sandia.gov>`_
- `James Elliott <mailto:jjellio@sandia.gov>`_
- `Michael A. Gallis <mailto:magalli@sandia.gov>`_
- `Stan Moore <mailto:stamoor@sandia.gov>`_

This material is based upon work supported by the Sandia National
Laboratories (SNL), a multimission laboratory managed and operated by
National Technology and Engineering Solutions of Sandia under the
U.S. Department of Energy's National Nuclear Security Administration
under contract DE-NA0003525. Content herein considered unclassified
with unlimited distribution under SAND2023-01070O.


Purpose
=======

Heavily pulled from their [site]_:

   SPARTA is an acronym for **S**\ tochastic **PA**\ rallel **R**\
   arefied-gas **T**\ ime-accurate **A**\ nalyzer. SPARTA is a
   parallel Direct Simulation Monte Carlo (DSMC) code for performing
   simulations of low-density gases in 2d or 3d. Particles advect
   through a hierarchical Cartesian grid that overlays the simulation
   box. The grid is used to group particles by grid cell for purposes
   of performing collisions and chemistry. Physical objects with
   triangulated surfaces can be embedded in the grid, creating cut and
   split grid cells. The grid is also used to efficiently find
   particle/surface collisions. SPARTA runs on single processors or in
   parallel using message-passing techniques and a
   spatial-decomposition of the simulation domain. The code is
   designed to be easy to modify or extend with new
   functionality. Running SPARTA and the input command syntax is very
   similar to the LAMMPS molecular dynamics code (but SPARTA and
   LAMMPS use different underlying algorithms).


.. _SPARTAProblem:

Problems
========


The goal is to utilize the specified version of SPARTA (see
:ref:`SPARTAApplicationVersion`) that runs the benchmark problem (see
:ref:`SPARTAProblem`) correctly (see :ref:`SPARTACorrectness` if
changes are made to SPARTA).


This input sets up a SPARTA simulation of argon gas particles moving
through a 3-D box. The particles collide with each other using a
gas-physics collision model, so it represents collisional flow rather
than free molecular flow. The gas starts at a temperature of 273.15 K
with no overall flow velocity.
 
This benchmark is relevant to production because it exercises the main
costs of a DSMC simulation: particle movement, particle sorting into
cells, and particle collisions. It has good weak-scaling
characteristics, so it is useful for testing how well SPARTA performs
as the problem size and processor count grow on large supercomputers.
Although it has no surfaces, that still represents important
production-style physics problems, such as Taylor–Green turbulent flow
or Rayleigh–Taylor mixing, where the dominant work is in the
gas-particle dynamics rather than surface interactions. Surface-heavy
problems are often harder to use as clean benchmarks because load
imbalance can grow as processor domains get smaller, making it
difficult to separate algorithmic performance from geometry-induced
imbalance.

This problem is a modified version of an existing benchmark problem
within the SPARTA repository. Adding it formally is being actively
discussed. The components of this problem are listed below (paths
given are within SPARTA repository). Each of these files will need to
be copied into a run directory for the simulation.

``in.collide_halt_balance``
   This is the default input file that controls the simulation. Some
   parameters within this file may need to be changed depending upon
   what is being run (e.g., these parameters control how much memory
   it uses). 


An excerpt from this input file that has its key parameters is
provided below.

.. code-block::
   :emphasize-lines: 18,32,35,38,39,48,49,55,56

   # advect particles via VSS collisional flow on a uniform grid
   # particles reflect off global box boundaries
   #
   # Balanced weak-scaling version.
   #
   # Assumptions:
   #   nscale = number of nodes
   #   4 MPI ranks / GPUs per node
   #   total MPI ranks = 4*nscale
   #   nscale must be a power of 2
   #
   # Goal:
   #   Every MPI rank owns a cubic local grid:
   #     nloc x nloc x nloc
   #
   # The global domain may be non-cubic.

   variable            nscale index 1
   variable            ppc index 10

   global              optmove yes particle/reorder 10
   # Help debug slow nodes...
   # global              timer/rank yes timer/file timings.txt

   # -------------------------------------------------------------------------
   # Local grid size per MPI rank
   #
   # 305^3 = 28,372,625 cells/rank
   # with ppc=10 -> 283,726,250 particles/rank
   # -------------------------------------------------------------------------

   variable            nloc index 305
   <snip>
   stats_style         step cpu spcpu np nattempt ncoll
   stats               10
   stats_modify        flush yes
   <snip>
   timestep            7.00E-8
   run                 30
   <snip>
   ###################################
   # Output
   ###################################

   stats               0

   # Stop after 5.5 minutes
   fix             1 halt 10 tlimit > 330.0 message no error continue
   run             1000000

   unfix           1
   reset_timestep 0

   # Stop after 5.5 minutes
   fix             2 halt 10 tlimit > 330.0 message no
   run             1000000

   These parameters are described below.

``nloc``
   This corresponds to the number of cells in a single dimension,
   e.g., if you double ``nloc``, you will have increased the problem
   size by a factor of 8. This is the parameter that is used to size
   the problem on a single node.

``nscale``
   This parameter facilitates weak scaling the problem, i.e., it
   increases the problem size based on the number of nodes. Set it to
   the number of nodes for weak scaling.

``stats``
   Compute and print statistical info (e.g., temperature, number of
   collisions) on timesteps that are a multiple of this parameter and
   at the beginning and end of a simulation. In general, this produces
   file I/O that is useful for debugging. It also causes
   introspection. Ergo, this overhead can slow down the
   simulation. This value must be greater than zero and less than or
   equal to the default setting.

``stats_modify flush yes``
   This enables the log output to buffer continuously. It does a flush
   on the buffer.

``run 30``
   This sets the first sub-job to run for 30 steps at a large timestep
   to unsort the particle array.

``fix 1 halt 10 tlimit > 330.0 message no error continue``
   This sets the second sub-job termination to 330.0 seconds of wall
   time by checking on progress up to every 10 steps. This is the
   transient period whose performance will be discarded.

``fix 2 halt 10 tlimit > 330.0 message no``
   This sets the third sub-job termination to 330.0 seconds of wall
   time by checking on progress up to every 10 steps. This is the
   period whose performance will be evaluated. The simulation will
   stop afterwards.

.. note::

   First, one scales the problem size on a single node to match the
   needed memory characteristics via ``nloc``. Then, one weak scales
   from a single node to an arbitrary number by changing
   ``nscale``. Both of these parameters are defined via ``index``, so
   they can be altered on the command line invocation of SPARTA.

Due to differences in how memory is allocated, Kokkos must be enabled
for the simulation regardless of the hardware being used. If Kokkos is
enabled, the following excerpts should be found within the log file.

.. code-block::
   :emphasize-lines: 2,6
   
   SPARTA (dd mmm yyyy)
   KOKKOS mode is enabled (/path/to/kokkos.cpp:40)
     requested 1 GPU(s) per node
     requested 1 thread(s) per MPI task
   Running on 4 MPI task(s)
   package kokkos


.. _SPARTAFigureOfMerit:

Figure of Merit
---------------

Each SPARTA simulation writes out a file named "log.sparta". At the
end of this simulation is a block that resembles the following
example.

.. code-block::

       Step          CPU        S/CPU         Np      Natt     Ncoll
          0            0            0 9079240000 903884280 641603306
        200    24.009253    8.3301203 9079240000 903879874 641591530
   Loop time of 24.3716 on 32 procs for 200 steps with 9079240000 particles
   Performance: 8.206 timesteps/s, 74.507 Gparticle-step/s

The Figure of Merit (**FOM**) is "Gparticle-step/s", which can be
directly extracted from the last line of the 3rd sub-job's performance
output (which resembles the block above). Sometimes it is useful to
normalize the FOM by the number of nodes. The ultimate goal is to
maximize this throughput FOM while utilizing at least 50% of available
memory.


Source code modifications
==========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.
For SPARTA, source code modifications should satisfy the correctness criteria in
:ref:`SPARTACorrectness` when changes are made to SPARTA.


System Information
==================

The platforms utilized for benchmarking activities are listed and
described below.

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`ElCapitanSystemDescription`)
* Commodity Technology System 2 (CTS-2) GPU system Hops (see
  :ref:`HopsSystemDescription`)


Building
========

.. _SPARTAApplicationVersion:

Application Version
-------------------

The command to clone is provided below.

.. literalinclude:: sparta_clone.sh
   :language: sh
   :lines: 2-

.. note::
   This version of SPARTA has been updated to include the full
   inclusion of Kokkos 5 and the CMake build along with at-scale
   performance enhancements.

The script to clone can be downloaded from :download:`sparta_clone.sh
<sparta_clone.sh>`. It can also be executed in place to clone into
``docs/31_sparta/sparta``.
 
.. code-block:: bash

   cd docs/31_sparta
   ./sparta_clone.sh


A script (``sparta_clone.sh``) is provided to clone the SPARTA
repository within the "sparta" folder. Instructions are provided on
how to build SPARTA for the following systems:

* Generic (see :ref:`BuildSpartaGeneric`)
* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`BuildSpartaATS4`)
* Commodity Technology System 2 (CTS-2) with 4x Nvidia H100 GPUs, also
  known as Hops (see :ref:`BuildSpartaCTS2GPU`)


.. _BuildSpartaGeneric:

Generic
-------

Refer to SPARTA's [sparta-build]_ documentation for generic
instructions.


.. _BuildSpartaATS4:

El Capitan
----------

Instructions for building on El Capitan are provided below. These
instructions assume this repository has been cloned and that the
current working directory is at the top level of this repository. 

.. code-block:: bash

   cd docs/31_sparta
   ./sparta_build_elcapitan.sh

The script discussed above is :download:`sparta_build_elcapitan.sh
<sparta_build_elcapitan.sh>` and is produced below for convenience and
reference.

.. literalinclude:: sparta_build_elcapitan.sh
   :language: bash


.. _BuildSpartaCTS2GPU:

Hops
----

Instructions for building on Hops are provided below. These
instructions assume this repository has been cloned and that the
current working directory is at the top level of this repository.

.. code-block:: bash

   cd docs/31_sparta
   ./sparta_build_hops.sh

The script discussed above is :download:`sparta_build_hops.sh
<sparta_build_hops.sh>` and is produced below for convenience and
reference.

.. literalinclude:: sparta_build_hops.sh
   :language: bash


Running
=======

Instructions are provided on how to run SPARTA for the following
systems:

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`SPARTARunATS4`)
  * Profiling with Kokkos Tools on El Capitan (see :ref:`SPARTAProfileKokkosToolsElCapitan`)
* Commodity Technology System 2 (CTS-2) with 4x Nvidia H100 GPUs, also
  known as Hops (see :ref:`SpartaRunCTS2GPU`)
  * Profiling with Kokkos Tools on Hops (see :ref:`SPARTAProfileKokkosToolsHops`)


.. _SPARTARunATS4:

El Capitan
----------

SPARTA runs on El Capitan use the Flux batch wrapper
:download:`templatedir/sparta_batch_elcapitan.sh
<templatedir/sparta_batch_elcapitan.sh>`. An example for performing simulations
on El Capitan is provided below.

.. code-block:: bash

   # first, copy templatedir into something useful
   cp -a templatedir useful

   # next, go into the run folder
   cd useful

   # submit job and set parameters on command line if desired
   #   this example sets nloc (aka sparta_nloc) to 305
   #   this example turns on Kokkos Tools profiling (aka kokkos_tools)
   #   this example runs on 1 node (aka --nodes=1)
   sparta_nloc=305 is_kokkos_tools=1 flux batch --nodes=1 sparta_batch_elcapitan.sh


.. _KokkosToolsMemoryProfiling:

Kokkos Tools Memory Profiling
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

SPARTA, LAMMPS ACE, and Mini-EM use the Kokkos Tools Space Time Stack to
collect GPU memory high-water marks for memory/performance sweeps. Kokkos Tools
must be built in the environment used by the target application so that the tool
is ABI-compatible with the application, MPI, and GPU backend.

The Space Time Stack is built as a shared object named
``kp_space_time_stack.so``. At runtime, Kokkos loads it through the
``KOKKOS_TOOLS_LIBS`` environment variable. The benchmark run scripts provide an
``is_kokkos_tools`` switch where applicable; when set to ``1``, the script
sources the corresponding ``kokkos_tools_env_*.sh`` helper, which sets
``KOKKOS_TOOLS_LIBS`` to the application-local Space Time Stack build.

After cloning Kokkos Tools and before building the Space Time Stack, manually
enable MPI support in ``kokkos-tools/profiling/space-time-stack/Makefile`` by
setting the MPI flag as follows.

.. code-block:: make

   CXXFLAGS += -DUSE_MPI=1

This allows the memory report to reduce across MPI ranks and print the rank with
the maximum allocation. The value reported as ``MAX MEMORY ALLOCATED`` is the
maximum allocation observed for one MPI rank/GPU in that Kokkos memory space; it
is not the sum across all ranks and is not whole-node memory.

Example output for HIP and CUDA runs is shown below. Use the ``KOKKOS HIP
SPACE`` value for El Capitan and the ``KOKKOS CUDA SPACE`` value for Hops.

.. code-block:: text

   KOKKOS HIP SPACE:
   ===================
   MAX MEMORY ALLOCATED: 82222221.9 kB
   MPI RANK WITH MAX MEMORY: 0

.. code-block:: text

   KOKKOS CUDA SPACE:
   ===================
   MAX MEMORY ALLOCATED: 82222221.9 kB
   MPI RANK WITH MAX MEMORY: 0


.. _SPARTAProfileKokkosToolsElCapitan:

Profiling with Kokkos Tools
^^^^^^^^^^^^^^^^^^^^^^^^^^^

The general memory-profiling workflow is described in
:ref:`KokkosToolsMemoryProfiling`. SPARTA provides helper scripts to clone and
build Kokkos Tools with the SPARTA environment. The steps for El Capitan are
provided below.

.. code-block:: bash

   # go into the SPARTA documentation folder
   cd docs/31_sparta

   # clone Kokkos Tools
   ./kokkos_tools_clone.sh

   # manually enable MPI support in kokkos-tools/profiling/space-time-stack/Makefile

   # build Kokkos Tools' Space Time
   ./kokkos_tools_build_elcapitan.sh

Once built, the command line variable ``is_kokkos_tools`` can be set
to ``1`` for the batch script to turn it on. After a successful run,
it will output additional memory information. An example of the Kokkos Tools
memory report format on El Capitan is provided below.

.. code-block:: text

   KOKKOS HIP SPACE:
   ===================
   MAX MEMORY ALLOCATED: 82222221.9 kB
   MPI RANK WITH MAX MEMORY: 0


.. _SPARTARunCTS2GPU:

Hops
----

An example for performing simulations on Hops is provided below.

.. code-block:: bash

   # first, copy templatedir into something useful
   cp -a templatedir useful

   # next, go into the run folder
   cd useful

   # submit job and set parameters on command line if desired
   #   this example sets nloc (aka sparta_nloc) to 305
   #   this example turns on Kokkos Tools profiling (aka kokkos_tools)
   #   this example runs on 1 node (aka --nodes=1)
   sparta_nloc=305 is_kokkos_tools=1 sbatch --nodes=1 sparta_batch_hops.sh


.. _SPARTAProfileKokkosToolsHops:

Profiling with Kokkos Tools
^^^^^^^^^^^^^^^^^^^^^^^^^^^

The general memory-profiling workflow is described in
:ref:`KokkosToolsMemoryProfiling`. SPARTA provides helper scripts to clone and
build Kokkos Tools with the SPARTA environment. The steps for Hops are provided
below.

.. code-block:: bash

   # go into the SPARTA documentation folder
   cd docs/31_sparta

   # clone Kokkos Tools
   ./kokkos_tools_clone.sh

   # manually enable MPI support in kokkos-tools/profiling/space-time-stack/Makefile

   # build Kokkos Tools' Space Time
   ./kokkos_tools_build_hops.sh

Once built, the command line variable ``is_kokkos_tools`` can be set
to ``1`` for the batch script to turn it on. After a successful run,
it will output additional memory information. An example of the Kokkos Tools
memory report format on Hops is provided below.

.. code-block:: text

   KOKKOS CUDA SPACE:
   ===================
   MAX MEMORY ALLOCATED: 82222221.9 kB
   MPI RANK WITH MAX MEMORY: 0


.. _SPARTACorrectness:

Validation
==========


The aforementioned relevant block of output within "log.sparta" is
replicated below.

.. code-block::

       Step          CPU        S/CPU         Np      Natt     Ncoll
          0            0            0 9079240000 903884280 641603306
        200    24.009253    8.3301203 9079240000 903879874 641591530
   Loop time of 24.3716 on 32 procs for 200 steps with 9079240000 particles
   Performance: 8.206 timesteps/s, 74.507 Gparticle-step/s

There are several columns of interest regarding correctness; these are
listed below.

``Step``
   This is the step number and is the first column.

``CPU``
   This is the elapsed time and is the second column.

``S/CPU``
   This is the number of steps per CPU. It is a simulation rate that
   allows one to view relative performance across different output
   steps.

``Np``
   This is the number of particles and is the third column.

``Natt``
   This is the number of attempts and is the fourth column.

``Ncoll``
   This is the number of collisions and is the fifth column.

Assessing the correctness will involve comparing these quantities
across modified (henceforth denoted with "mod" subscript) and
unmodified ("unmod" subscript) SPARTA subject to the methodology
below.

The **first** step is to adjust the ``run`` input file parameter so
that SPARTA\ :sub:`mod` has ``CPU`` output that exceeds 600 seconds
(per :ref:`SPARTAFigureOfMerit`). Also, adjust the ``stats`` parameter
to a value of 1 so fine-grained output is generated; if this is
significantly slowing down computation, then it can be increased to a
value of 10. Then, produce output from SPARTA\ :sub:`unmod` with the
same ``run`` and ``stats`` settings.

The **second** step is to compute the absolute differences between
modified and unmodified SPARTA for ``Np``, ``Natt``, and ``Ncoll`` for
each row, *i*, whose ``Step`` is relevant for the FOM for SPARTA\
:sub:`mod`,

.. math::
   \Delta \texttt{Np}_i &= | \texttt{Np}_{\textrm{mod},i}-\texttt{Np}_{\textrm{unmod},i} | \\
   \Delta \texttt{Natt}_i &= | \texttt{Natt}_{\textrm{mod},i}-\texttt{Natt}_{\textrm{unmod},i} | \\
   \Delta \texttt{Ncoll}_i &= | \texttt{Ncoll}_{\textrm{mod},i}-\texttt{Ncoll}_{\textrm{unmod},i} |

where

* *i* is each line whose ``CPU`` time is between 300 and 600 seconds for SPARTA\ :sub:`mod`

The **third** step is to compute the arithmetic mean of each of the
aforementioned quantities over the *n* rows,

.. math::
   \mu _{\Delta \texttt{Np}} &= \frac{\sum_{i} \Delta \texttt{Np}_i}{n} \\
   \mu _{\Delta \texttt{Natt}} &= \frac{\sum_{i} \Delta \texttt{Natt}_i}{n} \\
   \mu _{\Delta \texttt{Ncoll}} &= \frac{\sum_{i} \Delta \texttt{Ncoll}_i}{n}

where

.. math::
   n = \sum_{i} 1

The **fourth** step is to compute the arithmetic mean of the *n*
matching rows of the unmodified SPARTA,

.. math::
   \mu _{\texttt{Np},\textrm{unmod}} &= \frac{\sum_{i} \texttt{Np}_{\textrm{unmod},i}}{n} \\
   \mu _{\texttt{Natt},\textrm{unmod}} &= \frac{\sum_{i} \texttt{Natt}_{\textrm{unmod},i}}{n} \\
   \mu _{\texttt{Ncoll},\textrm{unmod}} &= \frac{\sum_{i} \texttt{Ncoll}_{\textrm{unmod},i}}{n}

The **fifth** step is to normalize the differences with the baseline
values to create the error ratios,

.. math::
   \varepsilon _{\texttt{Np}} &= \frac{\mu _{\Delta \texttt{Np}}}{\mu _{\texttt{Np},\textrm{unmod}}} \\
   \varepsilon _{\texttt{Natt}} &= \frac{\mu _{\Delta \texttt{Natt}}}{\mu _{\texttt{Natt},\textrm{unmod}}} \\
   \varepsilon _{\texttt{Ncoll}} &= \frac{\mu _{\Delta \texttt{Ncoll}}}{\mu _{\texttt{Ncoll},\textrm{unmod}}}

The **sixth** and final step is to check over all of the error ratios
and if any of them exceed 25%, then the modifications are not approved
without discussing them with this benchmark's authors. This is the
same criteria that SPARTA uses for its own testing. The success
criteria are:

.. math::
   \varepsilon _{\texttt{Np}} &\le 25\% \\
   \varepsilon _{\texttt{Natt}} &\le 25\% \\
   \varepsilon _{\texttt{Ncoll}} &\le 25\%


Memory Usage
============

SPARTA memory usage depends on the selected problem size and on the Kokkos
backend used for a given system. Memory-usage guidance is currently captured
through the Kokkos Tools profiling instructions for El Capitan and Hops in
:ref:`SPARTAProfileKokkosToolsElCapitan` and :ref:`SPARTAProfileKokkosToolsHops`.

.. _SPARTAMemoryUsageElCapitan:

El Capitan - Single Node Memory and Problem Size
------------------------------------------------

.. note::

   This section will be updated with single-node El Capitan data showing how
   SPARTA memory usage and performance vary with problem size.


.. _SPARTAMemoryUsageHops:

Hops - Single Node Memory and Problem Size
------------------------------------------

The table and figure below show single-node Hops CUDA memory usage as the SPARTA
problem size is varied. The data are provided in
:download:`hops-memory-performance.csv <hops-memory-performance.csv>`.

.. note::

   The memory values in this section are for a single MPI rank/GPU, not for the
   whole compute node.

.. csv-table:: SPARTA single-node memory and performance on Hops
   :file: hops-memory-performance.csv
   :header-rows: 1
   :align: center

.. figure:: hops-memory-performance.png
   :alt: SPARTA single-rank/GPU CUDA memory usage on Hops as nloc varies.
   :align: center
   :width: 90%

   SPARTA single-rank/GPU CUDA memory usage on Hops as ``nloc`` varies.


.. _SPARTAResults:

Baseline on El Capitan
======================

SPARTA weak scaling performance on El Capitan (AMD Epyc + AMD MI300A) is
provided as follows.


.. _SPARTAComputeFOM:

Compute Figure of Merit
-----------------------

As stated in :ref:`SPARTAFigureOfMerit`, the FOM is the QOI directly
extracted from the SPARTA log file divided by the number of nodes.


.. _ResultsSpartaATS4:

El Capitan - Single Node
------------------------

.. note::

   Single-node El Capitan results showing memory and problem-size variations are
   forthcoming. See :ref:`SPARTAMemoryUsageElCapitan`.


.. _ResultsSpartaScaleATS4:

El Capitan - Many Nodes
-----------------------

The weak-scaling data are provided in
:download:`elcapitan-weakscaling.csv <elcapitan-weakscaling.csv>`.
These data use ``nloc = 305`` as the fixed local problem size, set
``nscale`` equal to the number of nodes in each run, and leave ``ppc`` at the
benchmark input deck default.

.. csv-table:: SPARTA weak-scaling results on El Capitan
   :file: elcapitan-weakscaling.csv
   :header-rows: 1
   :widths: 15 30 30 25

.. figure:: elcapitan-weakscaling.png
   :alt: SPARTA weak-scaling FOM on El Capitan from 1 to 4096 nodes, with parallel efficiency annotations.
   :align: center
   :width: 90%

   SPARTA weak-scaling Figure of Merit on El Capitan. Point annotations show
   the corresponding parallel efficiency at each node count.


Supplemental Results on Hops
============================

SPARTA performance data on Hops (CTS-2 with Nvidia H100 GPUs) is provided as
follows. Single-node Hops memory and problem-size guidance is provided in
:ref:`SPARTAMemoryUsageHops`.

.. _ResultsSpartaCTS2GPU:

Hops - Single Node
------------------

The single-node Hops performance results are reported together with the memory
sweep in :ref:`SPARTAMemoryUsageHops`. That table varies ``nloc`` and reports
both the SPARTA FOM and the corresponding CUDA memory usage per MPI rank/GPU.


Performance Projection
======================

Use the system-specific memory guidance and baseline weak-scaling results above
to select SPARTA problem sizes that use the available memory while completing the
benchmark run successfully. For the final at-scale runs, SPARTA should use
greater than or equal to 50% of the available memory on the primary compute
resource. On GPU systems,
this target applies to GPU memory; on CPU-only systems, this target applies to
the relevant CPU memory available to the computation.

First, scale the problem size on a single node to match the desired memory
characteristics via ``nloc``. Then, weak-scale from a single node to an arbitrary
number of nodes by changing ``nscale``. Both of these parameters are defined via
``index`` in the input deck, so they can be altered on the command line
invocation of SPARTA. The El Capitan results can be used to project ATS-4
scalable-unit performance; the Hops single-node memory/performance sweep can be
used to select CTS-2 GPU problem sizes.


References
==========

.. [SPARTA] S. J. Plimpton and S. G. Moore and A. Borner and A. K. Stagg
            and T. P. Koehler and J. R. Torczynski and M. A. Gallis, 'Direct
            Simulation Monte Carlo on petaflop supercomputers and beyond',
            2019, Physics of Fluids, 31, 086101.
.. [site] M. Gallis and S. Plimpton and S. Moore, 'SPARTA Direct Simulation
          Monte Carlo Simulator', 2023. [Online]. Available:
          https://sparta.github.io. [Accessed: 22- Feb- 2023]
.. [sparta-build] M. Gallis and S. Plimpton and S. Moore, 'SPARTA Documentation Getting
                  Started', 2023. [Online]. Available:
                  https://sparta.github.io/doc/Section_start.html#start_2. [Accessed:
                  26- Mar- 2023]
