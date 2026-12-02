.. Numbering is intended to facilitate order from a directory listing
   perspective (e.g., section 00 comes before 31).
   Suggestion:
   00-09 :: Front matter
   10-19 :: LLNL Mini-Apps
   20-29 :: LANL Mini-Apps
   30-39 :: SNL Mini-Apps
   40-69 :: More Mini-Apps
   70-89 :: Microbenchmarks
   90-99 :: Appendices

.. note:: For any questions about ATS-6 Storage Benchmarks, please contact ATS6-Storage-Benchmarks <ats6-storage-benchmarks@llnl.gov>.

******************
Benchmark Overview
******************

.. list-table::

 * - **Benchmark**
   - **Description**
   - **Language**
   - **Parallelism**
   - **Libraries**
 * - IO500
   - | IO500-SC26
     | Benchmark using *IOR*, *MDTest* &
     | *pfind* to evaluate storage bandwidth
     | and metadata performance
   - C
   - MPI
   - Included
 * - MLPerf Storage
   - | MLPerf Storage v3.0 training & checkpointing
     | Test ability of storage to keep
     | accelerators utilized
   - Python
   - Serial, MPI
   - Included

.. _StorageRunRules:


Run Rules Synopsis
==================

Source code modification categories:

1. Baseline: “out-of-the-box” performance

  * Code modifications not permitted.
  * Compiler options can be modified .
  * Tests must successfully run to completion.
  * Storage platform must be configured in a manner safe and practicable for a *Production-level* environment.

