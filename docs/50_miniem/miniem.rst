*******
Mini-EM
*******

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

This is the documentation for the benchmark Mini-EM. The content herein was
created by the following authors (in alphabetical order).

- `Anthony M. Agelastos <mailto:amagela@sandia.gov>`_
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

For Mini-EM, vendor/source changes should preserve the intended Multigrid
solver approach and its integration into the Trilinos solver stack.


System Information
==================

The platforms utilized for ATS-6 benchmarking activities will be listed and
described here.

- Advanced Technology System 4 (ATS-4), also known as El Capitan (placeholder)
- CTS-2 GPU system Hops (placeholder)


Building
========

.. _Mini-EMApplicationVersion:

Application Version
-------------------

The target application version corresponds to the Git SHA that the Trilinos git
submodule at the root of this repository is set to (within ``trilinos``).

Refer to [TrilinosBuild]_ for guidance on configuring, building, and installing Trilinos for Mini-EM.


Running
=======

Instructions are provided on how to run Mini-EM for the systems below (ATS-4 /
Hops). For now, these sections contain placeholders ready to be filled with
the ATS-6 run recipes and example outputs.


El Capitan
----------

.. note:: Placeholder: add the El Capitan run instructions for Mini-EM.


Hops
----

.. note:: Placeholder: add the Hops run instructions for Mini-EM.


Validation
===========

Mini-EM provides a correctness check based on the Maxwell analytic solution
input deck "maxwell-analyticSolution.xml" [Maxwell-AnalyticSolution]_.

Validation procedure placeholder:

1. Run the analytic-solution case with the unmodified benchmark.
2. Run the analytic-solution case with the modified benchmark.
3. Compare analytic error thresholds and/or failure criteria.


Memory Usage
============

Mini-EM memory usage depends on the selected problem size and the Trilinos
Multigrid / solver configuration. The input-deck element counts directly
control the mesh size and therefore the amount of GPU memory consumed by the
run.


El Capitan - Single Node Memory and Problem Size
------------------------------------------------

The table and figure below show single-node El Capitan memory usage as the
Mini-EM problem size is varied. The data are provided in
:download:`miniem-memory-performance.csv <miniem-memory-performance.csv>`.

.. csv-table:: Mini-EM single-node memory and performance on El Capitan
   :file: miniem-memory-performance.csv
   :header-rows: 1
   :align: center

.. figure:: miniem-memory-performance.png
   :alt: Mini-EM single-node HIP memory usage on El Capitan as elements in each dimension vary.
   :align: center
   :width: 90%

   Mini-EM single-node HIP memory usage on El Capitan as elements in each
   dimension vary.


Hops - Single Node Memory and Problem Size
------------------------------------------

.. note:: Placeholder: insert single-node Hops memory and problem-size notes.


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

.. note:: Placeholder: insert representative single-node El Capitan results.


El Capitan - Many Nodes
-----------------------

.. _Mini-EMResultsElCapitanScale:

The weak-scaling data are provided in
:download:`elcapitan-weakscaling.csv <elcapitan-weakscaling.csv>`.

.. csv-table:: Mini-EM weak-scaling results on El Capitan
   :file: elcapitan-weakscaling.csv
   :header-rows: 1
   :widths: 15 30 30 25

.. figure:: elcapitan-weakscaling.png
   :alt: Mini-EM weak-scaling FOM on El Capitan from 1 to 384 nodes, with parallel efficiency annotations.
   :align: center
   :width: 90%

   Mini-EM weak-scaling Figure of Merit on El Capitan. Point annotations show
   the corresponding parallel efficiency at each node count.


Supplemental Results on Hops
============================

Performance results for Hops will be presented here.


Hops - Single Node
------------------

.. note:: Placeholder: insert single-node Hops results.


Hops - Many Nodes
-----------------

.. note:: Placeholder: insert Hops many-node / weak-scaling results.


Performance Projection
======================

.. note:: Placeholder: explain how ATS-6 Mini-EM baseline results inform
          performance projections.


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
