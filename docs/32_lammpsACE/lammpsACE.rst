**********
LAMMPS ACE
**********

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

This is the documentation for the benchmark [LAMMPS]_, specifically
KOKKOS-LAMMPS (see [KOKKOS-LAMMPS]_). The content herein was created
by the following authors (in alphabetical order).

- `Anthony M. Agelastos <mailto:amagela@sandia.gov>`_
- `James Elliott <mailto:jjellio@sandia.gov>`_
- `Stan Moore <mailto:stamoor@sandia.gov>`_

This material is based upon work supported by the Sandia National
Laboratories (SNL), a multimission laboratory managed and operated by
National Technology and Engineering Solutions of Sandia under the
U.S. Department of Energy's National Nuclear Security Administration
under contract DE-NA0003525. Content herein considered unclassified
with unlimited distribution under SAND2023-01070O.


Purpose
=======

Heavily pulled from their [lammps-site]_:

   LAMMPS is a classical molecular dynamics code with a focus on
   materials modeling. It's an acronym for Large-scale
   Atomic/Molecular Massively Parallel Simulator. LAMMPS has
   potentials for solid-state materials (metals, semiconductors) and
   soft matter (biomolecules, polymers) and coarse-grained or
   mesoscopic systems. It can be used to model atoms or, more
   generically, as a parallel particle simulator at the atomic, meso,
   or continuum scale. LAMMPS runs on single processors or in parallel
   using message-passing techniques and a spatial-decomposition of the
   simulation domain. Many of its models have versions that provide
   accelerated performance on CPUs, GPUs, and Intel Xeon Phis. The
   code is designed to be easy to modify or extend with new
   functionality.


.. _LAMMPSProblem:

Problems
========

The goal is to utilize the specified version of LAMMPS (see
:ref:`LAMMPSApplicationVersion`) that runs the benchmark problem (see
:ref:`LAMMPSProblem`) correctly (see :ref:`LAMMPSCorrectness` if
changes are made to LAMMPS).


This problem runs an ACE (atomic cluster expansion) machine-learned
potential for a copper crystal using a face-centered cubic (fcc)
lattice at 300 K. Please refer to [pace-site]_ and [pace-article]_ for
more information.

This problem is *mostly* present within the upstream LAMMPS
repository. The components of this problem are listed below (paths
given are within LAMMPS repository). Each of these files will need to
be copied into a run directory for the simulation.

``examples/PACKAGES/pace/Cu-PBE-core-rep.ace``
   This is an input needed for the simulation.

``examples/PACKAGES/pace/in.pace.product`` This is the default input
   file that controls the simulation. Some parameters within this file
   may need to be changed depending upon what is being run (i.e.,
   these parameters control how much memory it uses). The modified
   version of this within the template directory should be preferred;
   more on this below.

A template run directory was created to help ease performing a
simulation; this directory is ``templatedir``. There are some key
files within it.

``templatedir/in.pace.fcr``
   This is a modified version of the input file with some key
   parameters changed to be more appropriate as a benchmark. It is
   designed to run for approximately 11 minutes in 2 phases of 5.5
   minutes each. LAMMPS already directly computes the FOM and outputs
   it for each of the phases. This second phase of 5.5 minutes is the
   FOM that is to be tracked.

``templatedir/lammps_ln.sh``
   This file creates symbolic links to files and folders needed for
   the simulation.

``templatedir/lammps_batch_elcapitan.sh``
   This is a batch script compatible with El Capitan. It has
   capabilities for setting key job parameters from the command line;
   more on that below.


An excerpt from this input file that has its key parameters is
provided below.

.. code-block::
   :emphasize-lines: 3,4,11,13,35,42

   # simple test of fcc Cu with ACE product
   <snip>
   variable        Lprime index 64.0
   variable        nscale index 1.0
   variable        pacechunksize index 32768
   variable        L equal ${Lprime}*(${nscale})^(1/3)
   region          box block 0 ${L} 0 ${L} 0 ${L}
   create_box      1 box
   create_atoms    1 box
   <snip>
   thermo_modify   flush yes
   <snip>
   thermo          100
   <snip>
   ##################################
   ### Benchmarking modifications ###
   ##################################

   # Add a thermostat to keep temperature from falling

   velocity        all create 300 8728 loop geom
   fix             thermostat all temp/rescale 10 300.0 300.0 0.1 1.0
   fix             integrate all nve

   # Print out the value of L for parsing ease
   print           "The value of L is $L" 
   print           " Weak scaling factor (nscale) = ${nscale}"
   print           " Baseline L (Lprime) = ${Lprime}"
   print           " Simulation cell length (L) = ${L}"
   print           " PACE Chunk Size (pacechunksize) = ${pacechunksize}"

   ### Throw out first 5 minutes for hardware equilibrium

   # Stop after 5.5 minutes
   fix             2 all halt 10 tlimit > 330.0 message no error continue
   run             10000000

   ### Run another 5 minutes for final FOM
   unfix           2

   # Stop after 5.5 minutes
   fix             3 all halt 10 tlimit > 330.0 message no
   run             10000000

These parameters are described below.

``Lprime``
   This corresponds to the **l**\ ength scale factor. This will scale
   the dimensions of the problem, i.e., increase the memory needed for
   the problem.

``nscale``
   This parameter facilitates weak scaling the problem, i.e., it
   increases the problem size based on the number of nodes. Set it to
   the number of nodes for weak scaling.

``thermo_modify flush yes``
   This enables the log output to buffer continuously. It does a flush
   on the buffer.

``thermo``
   Compute and print thermodynamic info (e.g., temperature, energy,
   pressure) on timesteps that are a multiple of this parameter and at
   the beginning and end of a simulation. In general, this produces
   file I/O that is useful for debugging. It also causes
   introspection. Ergo, this overhead can slow down the
   simulation. This value must be greater than zero and less than or
   equal to the default setting.

``fix 2 all halt 10 tlimit > 330.0 message no error continue``
   Run for 330 seconds (5.5 minutes), save state, and stop the
   simulation. This first period is meant to be discarded from a
   performance perspective.

``fix 3 all halt 10 tlimit > 330.0 message no``
   Restart and run for 330 seconds (5.5 minutes), save state, and stop
   the simulation. This is the period that is assessed from a
   performance perspective (from which the FOM is calculated).

.. note::

   First, one scales the problem size on a single node to match the
   needed memory characteristics via ``Lprime``. Then, one weak scales
   from a single node to an arbitrary number by changing
   ``nscale``. Both of these parameters are defined via ``index``, so
   they can be altered on the command line invocation of LAMMPS.

This problem exhibits different runtime characteristics whether or not
Kokkos is enabled. Specifically, there is some work that is performed
within Kokkos that helps to keep this problem as well behaved from a
throughput perspective as possible. Ergo, Kokkos must be enabled for
the simulations regardless of the hardware being used (the cases
herein have configurations that enable it for reference).

Figure of Merit
---------------

Each LAMMPS simulation writes out a file named "log.lammps". At the
end of this simulation is a block that resembles the following
example.

.. code-block::
   :emphasize-lines: 8

   Per MPI rank memory allocation (min/avg/max) = 8304 | 8305 | 8305 Mbytes
   Step          CPU           S/CPU           Temp          E_pair         TotEng         Press       v_delenergy     v_delpress
   200           0             0               300           -3804588.4     -3763926.7     73487.854   1.44355e-08     4.6566129e-10
   300           27.847235     3.5910204       300           -3834711.6     -3794049.9     61360.94    -4.1909516e-09  -2.4738256e-10
   400           55.516002     3.6141835       300           -3840621.4     -3799959.7     59468.504   -8.8475645e-09  -2.1827873e-10
   Loop time of 55.5257 on 4 procs for 200 steps with 1048576 atoms

   Performance: 0.156 ns/day, 154.238 hours/ns, 3.602 timesteps/s, 3.777 Matom-step/s

The **F**\ igure **O**\ f **M**\ erit is "Mega atom steps per second,"
which is directly computed as ``Matom-step/s`` in the example
above. This output is scaled with other prefixes (e.g., Giga) as scale
increases.

It is desired to capture the FOM for varying problem sizes that
encompass utilizing 50% to 80% of available memory (when all PEs are
utilized). The ultimate goal is to maximize this throughput FOM while
utilizing at least 50% of available memory.


Source code modifications
==========================

Please see :ref:`GlobalRunRules` for general guidance on allowed
modifications. For LAMMPS ACE, source code modifications should
satisfy the correctness criteria in :ref:`LAMMPSCorrectness` when
changes are made to LAMMPS.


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

.. _LAMMPSApplicationVersion:

Application Version
-------------------

The command to clone is provided below.

.. literalinclude:: lammps_clone.sh
   :language: sh
   :lines: 2-

The script to clone can be downloaded from :download:`lammps_clone.sh
<lammps_clone.sh>`. It can also be executed in place to clone into
``docs/32_lammpsACE/lammps``.

.. code-block:: bash

   cd docs/32_lammpsACE
   ./lammps_clone.sh


A script (``lammps_clone.sh``) is provided to clone the LAMMPS
repository within the "lammps" folder. Instructions are provided on
how to build LAMMPS for the following systems:

* Generic (see :ref:`BuildLammpsGeneric`)
* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`BuildLammpsATS4`)
* Commodity Technology System 2 (CTS-2) with 4x Nvidia H100 GPUs, also known as
  Hops (see :ref:`BuildLammpsHops`)


.. _BuildLammpsGeneric:

Generic
-------

Refer to LAMMP's [lammps-build]_ documentation for generic
instructions.


.. _BuildLammpsATS4:

El Capitan
----------

Instructions for building on El Capitan are provided below. These
instructions assume this repository has been cloned and that the
current working directory is at the top level of this repository. 

.. code-block:: bash

   cd docs/32_lammpsACE
   ./lammps_build_elcapitan.sh

The script discussed above is :download:`lammps_build_elcapitan.sh
<lammps_build_elcapitan.sh>` and is produced below for convenience and
reference.

.. literalinclude:: lammps_build_elcapitan.sh
   :language: bash


.. _BuildLammpsHops:

Hops
----

Instructions for building on Hops are provided below. These instructions assume
this repository has been cloned and that the current working directory is at the
top level of this repository.

.. code-block:: bash

   cd docs/32_lammpsACE
   ./lammps_build_hops.sh

The script discussed above is :download:`lammps_build_hops.sh
<lammps_build_hops.sh>` and is produced below for convenience and reference.

.. literalinclude:: lammps_build_hops.sh
   :language: bash


Running
=======

Instructions are provided on how to run LAMMPS for the following
systems:

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see :ref:`LAMMPSRunATS4`)
  * Profiling with Kokkos Tools on El Capitan (see :ref:`LAMMPSProfileKokkosTools`)
* Commodity Technology System 2 (CTS-2) with 4x Nvidia H100 GPUs, also known as
  Hops (see :ref:`LAMMPSRunHops`)
  * Profiling with Kokkos Tools on Hops (see :ref:`LAMMPSProfileKokkosToolsHops`)


.. _LAMMPSRunATS4:

El Capitan
----------

LAMMPS ACE runs on El Capitan use the Flux batch wrapper
:download:`templatedir/lammps_batch_elcapitan.sh
<templatedir/lammps_batch_elcapitan.sh>`. An example for performing simulations
on El Capitan is provided below.

.. code-block:: bash

   # first, copy templatedir into something useful
   cp -a templatedir useful

   # next, go into the run folder
   cd useful

   # create links to the LAMMPS executable, environment, and ACE potential
   ./lammps_ln.sh

   # submit job and set parameters on command line if desired
   #   this example sets Lprime (aka lammps_lprime) to 64
   #   this example turns on Kokkos Tools profiling (aka kokkos_tools)
   #   this example runs on 1 node (aka --nodes=1)
   lammps_lprime=64 is_kokkos_tools=1 flux batch --nodes=1 lammps_batch_elcapitan.sh


.. _LAMMPSProfileKokkosTools:

Profiling with Kokkos Tools
^^^^^^^^^^^^^^^^^^^^^^^^^^^

The general Kokkos Tools memory-profiling workflow is described in
:ref:`KokkosToolsMemoryProfiling`. LAMMPS ACE provides helper scripts to clone
and build Kokkos Tools with the LAMMPS ACE environment. The steps for
El Capitan are provided below.

.. code-block:: bash

   # go into the LAMMPS documentation folder
   cd docs/32_lammpsACE

   # clone Kokkos Tools
   ./kokkos_tools_clone.sh

   # manually enable MPI support in kokkos-tools/profiling/space-time-stack/Makefile

   # build Kokkos Tools' Space Time
   ./kokkos_tools_build_elcapitan.sh

Once built, the command line variable ``is_kokkos_tools`` can be set
to ``1`` for the batch script to turn it on. After a successful run,
it will output additional memory information in the format described in
:ref:`KokkosToolsMemoryProfiling`.

.. code-block:: text

   KOKKOS HIP SPACE:
   ===================
   MAX MEMORY ALLOCATED: 99615719.6 kB
   MPI RANK WITH MAX MEMORY: 0


.. _LAMMPSRunHops:

Hops
----

An example for performing simulations on Hops is provided below.

.. code-block:: bash

   # first, copy templatedir into something useful
   cp -a templatedir useful

   # next, go into the run folder
   cd useful

   # create links to the LAMMPS executable, Hops environment, and ACE potential
   ./lammps_ln.sh

   # submit job and set parameters on command line if desired
   #   this example sets Lprime (aka lammps_lprime) to 64
   #   this example turns on Kokkos Tools profiling (aka is_kokkos_tools)
   #   this example runs on 1 node through the script's SBATCH defaults
   lammps_lprime=64 is_kokkos_tools=1 sbatch ./lammps_interactive_hops.sh

The Hops problem-size sweep used for the Hops memory/performance data can be run
from the template directory with :download:`templatedir/memory-sweep.sh
<templatedir/memory-sweep.sh>`. By default, it sweeps ``lammps_lprime`` from 32
to 64 in steps of 2 and submits one single-node job per value.

.. code-block:: bash

   cd docs/32_lammpsACE/templatedir
   ./memory-sweep.sh

The Hops interactive run script is available at
:download:`templatedir/lammps_interactive_hops.sh
<templatedir/lammps_interactive_hops.sh>` and is shown below for reference.

.. literalinclude:: templatedir/lammps_interactive_hops.sh
   :language: bash


.. _LAMMPSProfileKokkosToolsHops:

Profiling with Kokkos Tools
^^^^^^^^^^^^^^^^^^^^^^^^^^^

The general Kokkos Tools memory-profiling workflow is described in
:ref:`KokkosToolsMemoryProfiling`. LAMMPS ACE provides helper scripts to clone
and build Kokkos Tools with the LAMMPS ACE environment. The steps for Hops are
provided below.

.. code-block:: bash

   # go into the LAMMPS documentation folder
   cd docs/32_lammpsACE

   # clone Kokkos Tools
   ./kokkos_tools_clone.sh

   # manually enable MPI support in kokkos-tools/profiling/space-time-stack/Makefile

   # build Kokkos Tools' Space Time
   ./kokkos_tools_build_hops.sh

Once built, the command line variable ``is_kokkos_tools`` can be set to ``1``
for the Hops run script to turn it on. After a successful run, it will output
additional memory information in the format described in
:ref:`KokkosToolsMemoryProfiling`.

.. code-block:: text

   KOKKOS CUDA SPACE:
   ===================
   MAX MEMORY ALLOCATED: 9019818.8 kB
   MPI RANK WITH MAX MEMORY: 0


.. _LAMMPSCorrectness:

Validation
==========

The aforementioned relevant block of output within "log.lammps" is
replicated below.

.. code-block::
   :emphasize-lines: 3,4,5

   Per MPI rank memory allocation (min/avg/max) = 8304 | 8305 | 8305 Mbytes
   Step          CPU           S/CPU           Temp          E_pair         TotEng         Press       v_delenergy     v_delpress
   200           0             0               300           -3804588.4     -3763926.7     73487.854   1.44355e-08     4.6566129e-10
   300           27.847235     3.5910204       300           -3834711.6     -3794049.9     61360.94    -4.1909516e-09  -2.4738256e-10
   400           55.516002     3.6141835       300           -3840621.4     -3799959.7     59468.504   -8.8475645e-09  -2.1827873e-10
   Loop time of 55.5257 on 4 procs for 200 steps with 1048576 atoms

   Performance: 0.156 ns/day, 154.238 hours/ns, 3.602 timesteps/s, 3.777 Matom-step/s

There are several columns of interest regarding correctness; these are
listed below.

``Step``
   This is the step number and is the first column.

``Temp``
   This tracks the temperature aspect of the simulation.

``Press``
   This tracks the pressure aspect of the simulation.

Assessing the correctness will involve comparing these quantities
across modified (henceforth denoted with "mod" subscript) and
unmodified ("unmod" subscript) LAMMPS subject to the methodology
below.

The **first** step is to adjust the ``thermo`` parameter
to a value of 1 so fine-grained output is generated; if this is
significantly slowing down computation, then it can be increased to a
value of 10. Then, produce output from LAMMPS\ :sub:`unmod` with the
same settings.

The **second** step is to compute the absolute differences between
modified and unmodified LAMMPS for ``Temp`` and ``Press`` for each
row, *i*, whose ``Step`` is relevant for the FOM for LAMMPS\
:sub:`mod`,

.. math::
   \Delta \texttt{Temp}_i &= | \texttt{Temp}_{\textrm{mod},i}-\texttt{Temp}_{\textrm{unmod},i} | \\
   \Delta \texttt{Press}_i &= | \texttt{Press}_{\textrm{mod},i}-\texttt{Press}_{\textrm{unmod},i} | \\

where

* *i* is each line whose ``CPU`` time is part of the second phase for LAMMPS\ :sub:`mod`

The **third** step is to compute the arithmetic mean of each of the
aforementioned quantities over the *n* rows,

.. math::
   \mu _{\Delta \texttt{Temp}} &= \frac{\sum_{i} \Delta \texttt{Temp}_i}{n} \\
   \mu _{\Delta \texttt{Press}} &= \frac{\sum_{i} \Delta \texttt{Press}_i}{n} \\

where

.. math::
   n = \sum_{i} 1

The **fourth** step is to compute the arithmetic mean of the *n*
matching rows of the unmodified LAMMPS,

.. math::
   \mu _{\texttt{Temp},\textrm{unmod}} &= \frac{\sum_{i} \texttt{Temp}_{\textrm{unmod},i}}{n} \\
   \mu _{\texttt{Press},\textrm{unmod}} &= \frac{\sum_{i} \texttt{Press}_{\textrm{unmod},i}}{n} \\

The **fifth** step is to normalize the differences with the baseline
values to create the error ratios,

.. math::
   \varepsilon _{\texttt{Temp}} &= \frac{\mu _{\Delta \texttt{Temp}}}{\mu _{\texttt{Temp},\textrm{unmod}}} \\
   \varepsilon _{\texttt{Press}} &= \frac{\mu _{\Delta \texttt{Press}}}{\mu _{\texttt{Press},\textrm{unmod}}} \\

The **sixth** and final step is to check over all of the error ratios
and if any of them exceed 5%, then the modifications are not approved
without discussing them with this benchmark's authors. The success
criteria are:

.. math::
   \varepsilon _{\texttt{Temp}} &\le 5\% \\
   \varepsilon _{\texttt{Press}} &\le 5\%


Memory Usage
============

LAMMPS ACE memory usage depends on the selected problem size and on the Kokkos
backend used for a given system. Memory-usage guidance is currently captured
through the Kokkos Tools profiling instructions for El Capitan and Hops in
:ref:`LAMMPSProfileKokkosTools` and :ref:`LAMMPSProfileKokkosToolsHops`.

.. _LAMMPSMemoryUsageElCapitan:

El Capitan - Single Node Memory and Problem Size
------------------------------------------------

.. note::

   This section will be updated with single-node El Capitan data showing how
   LAMMPS ACE memory usage and performance vary with problem size.


.. _LAMMPSMemoryUsageHops:

Hops - Single Node Memory and Problem Size
------------------------------------------

The table and figure below show single-node Hops CUDA memory usage as the LAMMPS
ACE ``Lprime`` problem-size parameter is varied. The data are provided in
:download:`hops-memory-performance.csv <hops-memory-performance.csv>`.

.. note::

   The memory values in this section are from the Kokkos Tools ``KOKKOS CUDA
   SPACE`` report for a single MPI rank/GPU, not for the whole compute node.

.. csv-table:: LAMMPS ACE single-node memory and performance on Hops
   :file: hops-memory-performance.csv
   :header-rows: 1
   :align: center

.. figure:: hops-memory-performance.png
   :alt: LAMMPS ACE single-rank/GPU CUDA memory usage on Hops as Lprime varies.
   :align: center
   :width: 90%

   LAMMPS ACE single-rank/GPU CUDA memory usage on Hops as ``Lprime`` varies.


.. _LAMMPSResults:

Baseline on El Capitan
======================

Additional information:

* The sub-section :ref:`LAMMPSComputeFOM` describes how to compute the
  FOM

Single-node results from LAMMPS are provided on the following systems:

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`ResultsLammpsATS4`)
* Commodity Technology System 2 (CTS-2) GPU system Hops (see
  :ref:`ResultsLammpsHops`)

Multi-node results for LAMMPS are provided on the following system:

* Advanced Technology System 4 (ATS-4), also known as El Capitan (see
  :ref:`ResultsLammpsScaleATS4`)


.. _LAMMPSComputeFOM:

Compute Figure of Merit
-----------------------

The figure of merit (FOM) is automatically computed by LAMMPS. The
benchmark run is broken into two phases; extract the FOM from the last
phase. The relevant excerpt from the "log.lammps" output is below.

.. code-block::
   :emphasize-lines: 11

   Step         CPU        Temp       E_pair       TotEng       Press      v_delenergy       v_delpress
    640   0           299.7264    -3834241     -3793616.4   62562.774   -3.7252903e-08    4.8748916e-10
    650   5.1882405   300.1416    -3834085.9   -3793405     62656.487    3.7252903e-08    2.2555469e-10
    660   10.389581   300.04536   -3834003.9   -3793336     62705.836   -1.4901161e-08    2.910383e-11
   <snip>
   1260   323.38353   300.55705   -3834187.5   -3793450.4   62842.117    9.778887e-09     1.5279511e-10
   1270   328.58739   300.25528   -3834141.7   -3793445.4   62861.607    1.0244548e-08   -5.0931703e-10
   1280   333.79045   300.1357    -3834154.7   -3793474.6   62856.262   -1.1641532e-08    1.6734703e-10
   Loop time of 333.812 on 4 procs for 640 steps with 1048576 atoms

   Performance: 0.083 ns/day, 289.767 hours/ns, 1.917 timesteps/s, 2.010 Matom-step/s
   45.1% CPU use with 4 MPI tasks x 1 OpenMP threads

The FOM is the quantity ``Matom-step/s``, which in this example is 2.010. 


.. _ResultsLammpsATS4:

El Capitan - Single Node
------------------------

.. note::

   Single-node El Capitan results showing memory and problem-size variations are
   forthcoming. See :ref:`LAMMPSMemoryUsageElCapitan`.

A single-node example is below that showcases 2.010 Mega atom
steps per second per node. The other relevant parameters are displayed
as part of the output.

.. code-block::
   :emphasize-lines: 11

   Step         CPU        Temp       E_pair       TotEng       Press      v_delenergy       v_delpress
    640   0           299.7264    -3834241     -3793616.4   62562.774   -3.7252903e-08    4.8748916e-10
    650   5.1882405   300.1416    -3834085.9   -3793405     62656.487    3.7252903e-08    2.2555469e-10
    660   10.389581   300.04536   -3834003.9   -3793336     62705.836   -1.4901161e-08    2.910383e-11
   <snip>
   1260   323.38353   300.55705   -3834187.5   -3793450.4   62842.117    9.778887e-09     1.5279511e-10
   1270   328.58739   300.25528   -3834141.7   -3793445.4   62861.607    1.0244548e-08   -5.0931703e-10
   1280   333.79045   300.1357    -3834154.7   -3793474.6   62856.262   -1.1641532e-08    1.6734703e-10
   Loop time of 333.812 on 4 procs for 640 steps with 1048576 atoms

   Performance: 0.083 ns/day, 289.767 hours/ns, 1.917 timesteps/s, 2.010 Matom-step/s
   45.1% CPU use with 4 MPI tasks x 1 OpenMP threads


.. _ResultsLammpsScaleATS4:

El Capitan - Many Nodes
-----------------------

The weak-scaling data are provided in
:download:`elcapitan-weakscaling.csv <elcapitan-weakscaling.csv>`.
These data use ``Lprime = 64`` as the single-node base problem size, set
``nscale`` equal to the number of nodes in each run, and leave
``pacechunksize`` at the benchmark input deck default.

.. csv-table:: LAMMPS ACE weak-scaling results on El Capitan
   :file: elcapitan-weakscaling.csv
   :header-rows: 1
   :widths: 15 30 30 25

.. figure:: elcapitan-weakscaling.png
   :alt: LAMMPS ACE weak-scaling FOM on El Capitan from 1 to 4096 nodes, with parallel efficiency annotations.
   :align: center
   :width: 90%

   LAMMPS ACE weak-scaling Figure of Merit on El Capitan. Point annotations show
   the corresponding parallel efficiency at each node count.

.. note::

   A statistically relevant sampling of simulations was not carried out for these
   data. Any jaggedness in the figure is therefore likely caused by run-to-run
   variability and/or slow nodes.


Supplemental Results on Hops
============================

LAMMPS ACE performance data on Hops (CTS-2 with NVIDIA H100 GPUs) is provided as
follows. Single-node Hops memory and problem-size guidance is provided in
:ref:`LAMMPSMemoryUsageHops`.

.. _ResultsLammpsHops:

Hops - Single Node
------------------

The single-node Hops performance results are reported together with the memory
sweep in :ref:`LAMMPSMemoryUsageHops`. That table varies ``Lprime`` and reports
both the LAMMPS ACE FOM and the corresponding memory usage per MPI rank/GPU.


Performance Projection
======================

Use the system-specific memory guidance and baseline results above to select
LAMMPS ACE problem sizes that use the available node memory while completing the
benchmark run successfully. The El Capitan results can be used to project ATS-4
scalable-unit performance; the Hops single-node memory/performance sweep can be
used to select CTS-2 GPU problem sizes.


References
==========

.. [LAMMPS] LAMMPS - a flexible simulation tool for particle-based
            materials modeling at the atomic, meso, and continuum scales,
            A. P. Thompson, H. M. Aktulga, R. Berger, D. S. Bolintineanu,
            W. M. Brown, P. S. Crozier, P. J. in't Veld, A. Kohlmeyer,
            S. G. Moore, T. D. Nguyen, R. Shan, M. J. Stevens, J. Tranchida,
            C. Trott, S. J. Plimpton, Comp Phys Comm, 271 (2022) 10817.
.. [lammps-site] LAMMPS Developers, 'LAMMPS Molecular Dynamics Simulator', 2026.
                 [Online]. Available: https://lammps.org. [Accessed: 15- Feb- 2026]
.. [lammps-build] LAMMPS Developers, 'LAMMPS Documentation', 2026.
                 [Online]. Available: https://docs.lammps.org/Manual.html.
                 [Accessed: 15- Feb- 2026]
.. [pace-site] LAMMPS Developers, 'pair_style pace command - LAMMPS Documentation', 2026.
               [Online]. Available: https://docs.lammps.org/pair_pace.html#description
.. [pace-article] Lysogorskiy, Y., Oord, C.v.d., Bochkarev, A. et al.,
                  Performant implementation of the atomic cluster expansion (PACE)
                  and application to copper and silicon. NPJ Comput. Mater. 7, 97 (2021). # codespell:ignore
                  https://doi.org/10.1038/s41524-021-00559-9
.. [KOKKOS-LAMMPS] Anders Johansson, Evan Weinberg, Christian Trott, Megan McCarthy, and Stan Moore.
                   2025. LAMMPS-KOKKOS: Performance Portable Molecular Dynamics Across Exascale Architectures.
                   In Proceedings of the SC '25 Workshops of the International Conference for High Performance
                   Computing, Networking, Storage and Analysis (SC Workshops '25).
                   Association for Computing Machinery, New York, NY, USA, 1217–1232.
                   https://doi.org/10.1145/3731599.3767498
