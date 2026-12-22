*********************
MPI: SMB Message Rate
*********************

https://github.com/sandialabs/SMB

Purpose
=======

Sandia Microbenchmarks Message Rate (``msgrate``) is a multi-node MPI
point-to-point benchmark designed to measure sustained message rate under
communication patterns that are closer to production HPC applications than
single-peer latency or bandwidth tests. The benchmark stresses multi-peer,
nonblocking communication with many outstanding MPI requests, explicit cache
invalidation between iterations, and both host-resident and
accelerator-resident communication buffers.

SMB implements four point-to-point communication patterns. They share the same
basic controls for peer count, messages per peer, message size, cache
invalidation, and processes per node, but they differ in how receives and
sends are posted and synchronized.

.. figure:: figures/figure-2-1-communication-patterns.png
   :align: center
   :alt: Four SMB communication patterns named single direction, pair-based, pre-post, and all-start.

   Conceptual diagrams of the four SMB communication patterns. The requested
   run documented on this page selects only the ``pre-post`` pattern.

Problems
========

The SMB source implements the following test names for ``-t`` / ``--tests``
selection:

* ``single-direction``
* ``pair-based``
* ``pre-post``
* ``all-start``
* ``all``

The value is a comma-separated list. ``all`` must appear by itself, duplicate
names are ignored, repeated ``-t`` / ``--tests`` options use the last
occurrence, and selected tests always execute in the benchmark's canonical
order: ``single direction``, ``pair-based``, ``pre-post``, and ``all-start``.
For the requested benchmark run, ``-t pre-post`` selects only the ``pre-post``
test.

The problem of interest for this page is an 8-peer ``pre-post`` sweep launched
on 9 nodes with 72 MPI ranks total and 8 ranks per node. Message sizes are
swept over powers of two from 8 bytes through 8 MiB inclusive. The benchmark
uses ``-n`` both to describe the processes-per-node setting and as the stride
used for peer selection, so peer offsets land on ranks with the same
node-local position on neighboring nodes.

.. figure:: figures/figure-3-2-peer-selection-even-peers.png
   :align: center
   :alt: SMB peer selection example for an even number of peers, using offsets that are multiples of processes per node.

   SMB peer selection for an even number of peers. Peer offsets are multiples
   of the processes-per-node value, and the zero offset is skipped.

In the ``pre-post`` test, receives are posted ahead of the timed send phase,
followed by a barrier, a burst of sends, and a wait for completion before
receives for the next iteration are posted. This pattern is intended to reduce
unexpected-message behavior relative to ``all-start``.

.. figure:: figures/r-avail-posted-receive-availability.png
   :align: center
   :alt: Posted-receive application availability plotted against message size for several systems.

   Posted-receive application availability versus message size for several
   systems, as provided in the SMB documentation assets. This figure
   illustrates why the ``pre-post`` test remains a useful communication pattern
   to report separately.

Figure of Merit
===============

The figure of merit for this SMB page is the aggregate message rate, reported
in messages per second, for the ``pre-post`` communication pattern across the
requested message-size sweep.

For the multi-peer tests (``pair-based``, ``pre-post``, and ``all-start``),
the implementation reports the total rate of sends plus receives across the
selected job size. Comparisons must therefore keep the test selection, peer
count, process count, processes per node, message count, cache setting, and
memory-budget mode fixed.

Source code modifications
=========================

Vendors must not modify the SMB benchmark source code.

Building
========

The SMB source tree provides the ``msgrate`` benchmark in ``src/msgrate/``.
The upstream ``README`` and verified Makefile support the following build
command from that directory:

.. code-block:: bash

   make

Optional accelerator builds supported by the same Makefile are:

.. code-block:: bash

   make CUDA=1
   make HIP=1

When CUDA or HIP buffers are used, the MPI implementation must support
GPU-aware communication because ``msgrate`` passes device pointers directly to
``MPI_Isend`` and ``MPI_Irecv``.

Running
=======

Preparation
-----------

Create the output directory before launching the sweep so the shell
redirections in the run script have a valid destination:

.. code-block:: bash

   mkdir -p msgrate-results

Requested benchmark run
-----------------------

The following is the requested benchmark run sequence:

.. code-block:: bash

   for size in $(seq 3 23); do
   bytes=$((1 << size))
   flux run -N 9 -n 72 -o cpu-affinity=per-task \
   ./msgrate \
   -n 8 \
   -p 8 \
   -t pre-post \
   -i 100 \
   -m 64 \
   -s "$bytes" \
   -c 67108864 \
   -B 8589934592 \
   -o \
   > "msgrate-results/pre-post-${bytes}B.out" \
   2> "msgrate-results/pre-post-${bytes}B.err"
   done

This run has the following verified meaning in the current SMB source:

* ``flux run -N 9 -n 72 -o cpu-affinity=per-task`` launches 72 tasks across 9
  nodes with per-task CPU affinity.
* ``for size in $(seq 3 23)`` with ``bytes=$((1 << size))`` sweeps powers of
  two from 8 bytes through 8 MiB inclusive.
* ``-t pre-post`` selects only the ``pre-post`` test.
* ``-n 8`` sets eight processes per node and also sets the peer-selection
  stride used by SMB when constructing peer lists.
* ``-p 8`` selects eight communication peers.
* ``-i 100`` sets 100 iterations for the selected test.
* ``-m 64`` requests 64 messages per peer per iteration.
* ``-s "$bytes"`` sets the message size in bytes for each sweep point.
* ``-c 67108864`` sets the cache-invalidation buffer to 67,108,864 bytes
  (64 MiB) per rank.
* ``-B 8589934592`` sets a per-node memory budget of 8,589,934,592 bytes
  (8 GiB) for benchmark-controlled allocations.
* ``-o`` requests machine-readable output.
* Standard output and standard error are redirected separately for each message
  size to ``msgrate-results/pre-post-${bytes}B.out`` and
  ``msgrate-results/pre-post-${bytes}B.err``.

Validation
==========

SMB provides optional message-content verification with ``-v``. When
verification is enabled, the benchmark initializes send buffers with a
deterministic byte pattern, checks the received data after each selected test,
and prints:

.. code-block:: text

   verification: PASSED

That line is printed only when all selected tests pass on all ranks. On a
mismatch, the benchmark reports the failing test name, rank, receive slot,
message index, byte index, observed value, expected value, and expected source
rank, then aborts the MPI job.

Memory Usage
============

The SMB source implements ``-B <bytes>`` / ``--memory-budget <bytes>`` as a
positive integer byte count. In the requested run,
``-B 8589934592`` therefore sets an 8 GiB per-node memory budget.

This budget is not a per-rank limit, not a cap on total process memory, and
not a cap on total node memory or RSS. The implementation describes it as a
per-node limit on benchmark-controlled allocations only. The memory estimate is
derived from the benchmark's own allocations, including:

* peer arrays for the multi-peer tests,
* the cache-invalidation buffer selected by ``-c``,
* send and receive payload buffers,
* the ``MPI_Request`` array sized for the peak outstanding request count,
* an additional verification staging buffer when ``-v`` is enabled,
* temporary root debug-gather buffers in GPU builds when ``--debug`` is used
  without ``-o``.

The implementation detects the actual number of local ranks on each node at
runtime and chooses a message count that is safe for the worst-case node
occupancy. When ``-B`` is enabled, ``-m`` is no longer a fixed count: it
becomes an upper bound. SMB selects the largest positive effective message
count that does not exceed the requested ``-m`` and whose estimated peak
benchmark-controlled memory fits within the per-node budget. If even one
message per peer per iteration would exceed the budget, the run fails.

In non-machine-readable output, SMB reports both the requested and effective
message counts when ``-B`` is active. With ``-o``, it appends a comment line
reporting the per-node budget and the effective ``nmsgs`` that was selected.

.. _smb-baseline-eldorado:

Baseline on Eldorado
====================

Pre-post message-rate sweep
---------------------------

The following figures present the checked-in SMB ``pre-post`` sweep graphs for
a 9-node, 72-rank, 8-ranks/node, 8-peer, 100-iteration run with a 64 MiB
cache-clear buffer per rank and an 8 GiB per-node memory budget.

.. figure:: pre-post-sweep-graph.png
   :align: center
   :alt: CPU pre-post message-rate sweep with the effective message count shown in a lower panel.

   CPU ``pre-post`` sweep. The lower panel shows the effective ``nmsgs``
   selected under the 8 GiB per-node memory budget; orange markers identify
   sizes where the budget reduced the message count below the requested value
   of 64.

.. figure:: hip-pre-post-sweep-graph.png
   :align: center
   :alt: HIP pre-post message-rate sweep on Eldorado MI300A with the effective message count shown in a lower panel.

   HIP ``pre-post`` sweep on Eldorado MI300A for the same 9-node, 72-rank
   configuration. As in the CPU sweep, the lower panel shows the effective
   ``nmsgs`` selected by the per-node memory budget.

.. figure:: pre-post-cpu-vs-hip-comparison.png
   :align: center
   :alt: Comparison plot of CPU reference and MI300A HIP pre-post message rates with shared effective message counts.

   CPU-reference versus MI300A-HIP comparison for the same ``pre-post`` sweep.
   The lower panel shows the shared effective ``nmsgs`` for this configuration,
   illustrating where the per-node memory budget reduced the requested message
   count.
