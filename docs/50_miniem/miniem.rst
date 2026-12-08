******
MiniEM
******

.. note:: For any questions about ATS-6 ModSim benchmarks, please contact ATS6-ModSim-benchmarks <ats6-modsim-benchmarks@llnl.gov>.

This is the documentation for the benchmark MiniEM. The content herein was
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

MiniEM solves a first order formulation of Maxwell's equations of
electromagnetics. MiniEM is the [Trilinos]_ proxy driver for the
em­electromagnetics sub-problem solved by EMPIRE and exercises the relevant
Trilinos components (i.e., Tpetra, Belos, MueLu, Ifpack2, Intrepid2, Panzer).


Problems
========

The goal is to utilize the specified version of Trilinos (see
:ref:`MiniEMApplicationVersion`) and run the benchmark problem correctly.

For MiniEM, the benchmark problem is driven by the Maxwell example input deck
"maxwell-large.xml" [Maxwell-Large]_.

Useful input parameters (to be filled in with the ATS-6 values) include:

- ``X Elements``
- ``Y Elements``
- ``Z Elements``


Figure of Merit
---------------

Each MiniEM simulation writes out a Figure of Merit (FOM) block to STDOUT.
The benchmark FOM is computed from the number of cells, the number of time
steps, and the time spent in the Belos linear solve.

The key quantity to track is the bottom entry in the FOM block. For
ATS-6, example values and figures will be inserted here to mimic
SPARTA's presentation.


Source code modifications
=========================

Please see :ref:`GlobalRunRules` for general guidance on allowed modifications.

For MiniEM, vendor/source changes should preserve the intended Multigrid
solver approach and its integration into the Trilinos solver stack.


System Information
==================

The platforms utilized for ATS-6 benchmarking activities will be listed and
described here (mimicking SPARTA / LAMMPS).

- Advanced Technology System 4 (ATS-4), also known as El Capitan (placeholder)
- CTS-2 GPU system Hops (placeholder)


Building
========

.. _MiniEMApplicationVersion:

Application Version
-------------------

The target application version corresponds to the Git SHA that the Trilinos git
submodule at the root of this repository is set to (within ``trilinos``).

Refer to [TrilinosBuild]_ for guidance on configuring, building, and installing Trilinos for MiniEM.


Running
=======

Instructions are provided on how to run MiniEM for the systems below (ATS-4 /
Hops). For now, these sections contain placeholders ready to be filled with
the ATS-6 run recipes and example outputs.


El Capitan
----------

.. note:: Placeholder: add the El Capitan run instructions for MiniEM (mimic SPARTA's El Capitan section).


Hops
----

.. note:: Placeholder: add the Hops run instructions for MiniEM (mimic SPARTA's Hops section).


Validation
===========

MiniEM provides a correctness check based on the Maxwell analytic solution
input deck "maxwell-analyticSolution.xml" [Maxwell-AnalyticSolution]_.

Validation procedure placeholder (to be aligned with SPARTA / LAMMPS):

1. Run the analytic-solution case with the unmodified benchmark.
2. Run the analytic-solution case with the modified benchmark.
3. Compare analytic error thresholds and/or failure criteria.


Memory Usage
============

MiniEM memory usage depends on the selected problem size and the Trilinos
Multigrid / solver configuration.

Memory-usage guidance placeholder (to be aligned with SPARTA / LAMMPS and
later filled in with ATS-6 profiling guidance).


El Capitan - Single Node Memory and Problem Size
------------------------------------------------

.. note:: Placeholder: insert single-node El Capitan memory + problem-size notes (mimic SPARTA's Memory Usage sections).


Hops - Single Node Memory and Problem Size
------------------------------------------

.. note:: Placeholder: insert single-node Hops memory + problem-size notes (mimic SPARTA's Memory Usage sections).


Baseline on El Capitan
======================

Weak-scaling / baseline results for El Capitan will be presented here.


Compute Figure of Merit
-----------------------

.. note:: Placeholder: describe how to compute/extract the MiniEM FOM for ATS-6 results (mimic SPARTA's Compute Figure of Merit subsection).


El Capitan - Single Node
------------------------

.. note:: Placeholder: insert representative single-node El Capitan results.


El Capitan - Many Nodes
-----------------------

.. _MiniEMResultsElCapitanScale:

The weak-scaling data are provided in
:download:`elcapitan-weakscaling.csv <elcapitan-weakscaling.csv>`.

.. csv-table:: MiniEM weak-scaling results on El Capitan
   :file: elcapitan-weakscaling.csv
   :header-rows: 1
   :widths: 15 30 30 25

.. figure:: elcapitan-weakscaling.png
   :alt: MiniEM weak-scaling FOM on El Capitan from 1 to 384 nodes, with parallel efficiency annotations.
   :align: center
   :width: 90%

   MiniEM weak-scaling Figure of Merit on El Capitan. Point annotations show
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

.. note:: Placeholder: explain how ATS-6 MiniEM baseline results inform
          performance projections (mimic SPARTA's Performance Projection section).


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
