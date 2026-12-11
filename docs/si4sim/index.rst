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

.. note:: For any questions about ATS-6 SI4Sim benchmarks, please contact ATS6-SI-Benchmarks <ats6-si-benchmarks@llnl.gov>.

******************
Benchmark Overview
******************

.. list-table::

 * - **Benchmark**
   - **Description**
   - **Language**
   - **Parallelism**
   - **Libraries**
 * - ScaFFold
   - | Scale-Free Fractal Benchmark,
     | Proxy for emerging models such as
     | programmatic inverse-design projects
   - Python
   - | MPI/NCCL/RCCL
     | CUDA/HIP
   - PyTorch
 * - MLPerf
   - | MLPerf Training v6.0 Llama 3.1 405B,
     | Proxy for large transformer and
     | MoE model training
   - Python
   - | NCCL+CUDA
     | (or equivalent)
   - | NVIDIA NeMo,
     | Megatron-Core

.. _AI4SIMRunRules:
.. _SI4SIMRunRules:


Run Rules Synopsis
==================

Source code modification categories:

1. Baseline: “out-of-the-box” performance

  * Code modifications not permitted
  * Compiler options can be modified, library substitutions permitted unless prohibited for a specific benchmark (see details on benchmark pages), problem decomposition may be changed
  * If provided code cannot run on the proposed architecture as-is, limited source code modifications are permitted to port and tune for the target architecture using directives or commonly used interfaces.

2. Optimized: "speed of light"

  * Aggressive code changes that enhance performance are permitted.  Optimizations that will be applicable to mission applications are of more value.
  * Algorithms fundamental to the program may not be replaced.  Wholesale algorithm changes or manual rewriting of loops that become strongly architecture specific are of less value.
  * Optimizations may not be specific to one compiler or architecture in a way that would not reasonably apply to another compiler or architecture.  For example, the following are not permitted:

    * hard-coding a hardware characteristic of the target system, such as assuming a GPU has 100 streaming multiprocessors (SMs) or compute units (CUs); and
    * setting a fixed loop unrolling count to compensate for a particular compiler unrolling too much or too little.
  * The modified code must still pass validation tests.
  * Optimizations will be reviewed by subject matter experts for applicability to the larger application portfolio and other goals such as performance portability and programmer productivity.

