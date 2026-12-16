############################################
 MLPerf Inference Datacenter: GPT-OSS-120B
############################################

`MLPerf Inference: Datacenter <https://mlcommons.org/benchmarks/inference-datacenter/>`_
is the MLCommons industry benchmark suite for serving trained machine learning models in
a datacenter, under fixed accuracy targets and, in some scenarios, latency limits. This
benchmark uses the GPT-OSS-120B text generation benchmark from MLPerf Inference v6.1.
Published results are in the `MLPerf Inference v6.1 results repository
<https://github.com/mlcommons/inference_results_v6.1>`__ and on the MLCommons results
site.

.. note:: For any questions about ATS-6 SI4Sim benchmarks, please contact ATS6-SI-Benchmarks <ats6-si-benchmarks@llnl.gov>.

*********
 Purpose
*********

This benchmark measures how well a system serves a large mixture-of-experts (MoE)
reasoning model at scale. Generating long reasoning outputs for many concurrent requests
exercises:

* High-bandwidth memory bandwidth, which bounds token generation (decode) because each
  step reads the active expert weights and the key-value (KV) cache.
* High-bandwidth memory capacity, which bounds how many concurrent requests fit in the
  KV cache.
* Low-precision matrix multiplication (MXFP4 and FP8 formats) for prompt processing
  (prefill) and for batched decode.
* The software stack (serving engine, attention and MoE kernels, scheduling, and graph
  capture) that integrates these components.
* Request distribution across nodes, for systems that serve the model from many
  accelerators.

Because MLPerf is an industry benchmark, the reference result comes from a published
MLPerf submission rather than from El Capitan. See :ref:`mlperf-inference-reference-result`.

*********
 Problem
*********

The benchmark serves OpenAI's open-weight GPT-OSS-120B model, revision ``b5c939d`` on
Hugging Face, on prompts from three reasoning datasets. The model is used as released,
with its MXFP4 expert weights; no retraining is allowed.

.. list-table:: Model
    :header-rows: 1

    - - Property
      - Value
    - - Parameters
      - 116.8 billion total and 5.1 billion active per token
    - - Layers
      - 36, alternating sliding-window (128 tokens) and full attention
    - - Model dimension
      - 2,880
    - - Experts
      - 128 per layer, 4 active per token
    - - Attention
      - Grouped-query attention, 64 heads, 8 key/value heads, head dimension 64
    - - Positional embedding
      - RoPE with YaRN scaling (131,072-token maximum context)
    - - Released weight format
      - MXFP4 for the MoE expert weights; BF16 for attention, router, embedding, and
        output layers (65.2 GB checkpoint)
    - - Tokenizer
      - ``o200k_harmony`` (vocabulary size 201,088)

.. list-table:: Datasets and quality target
    :header-rows: 1

    - - Property
      - Value
    - - Performance dataset
      - 6,396 prompts from AIME25, GPQA Diamond, and LiveCodeBench v6
    - - Accuracy dataset
      - 4,395 samples: AIME25 (30 problems × 8 repeats = 240), GPQA Diamond
        (198 × 5 = 990), and LiveCodeBench v6 (1,055 × 3 = 3,165)
    - - Quality metric
      - Exact match, with each dataset's correct count divided by its number of repeats
    - - Quality target
      - 99% of the reference score of 83.13%, that is 82.30% or higher
    - - Sampling
      - Temperature 1.0, top-p 1.0, top-k disabled
    - - Maximum output length
      - 32,768 tokens with high reasoning effort in accuracy runs; 10,240 tokens with low
        reasoning effort in performance runs (the rules table lists 10,000)

The datasets are distributed by MLCommons; see the `reference implementation README
<https://github.com/mlcommons/inference/tree/d8230cdd2b375f462a7ddca830a4a9b348e5da65/language/gpt-oss-120b>`__.

.. _mlperf-inference-scenarios:

Scenarios
---------

The MLPerf load generator (LoadGen) issues queries to the system under test (SUT). For
GPT-OSS-120B in the Datacenter suite, the Offline scenario and either the Server or the
Interactive scenario are required.

.. list-table::
    :header-rows: 1

    - - Scenario
      - Query pattern
      - Latency limits (99th percentile)
    - - Offline
      - All samples are sent at the start in one query.
      - None
    - - Server
      - Queries arrive one sample at a time, following a Poisson distribution at a
        target rate.
      - Time to first token (TTFT) 3,000 ms; time per output token (TPOT) 80 ms
    - - Interactive
      - Same as Server, with tighter limits.
      - TTFT 2,000 ms; TPOT 20 ms

TTFT is the time from when a query is issued to when its first token is returned. TPOT
is the average interval between the tokens after the first. Each run must last at least
600 seconds.

*****************
 Figure of Merit
*****************

There are two figures of merit (FOMs), one for each required scenario. Both are measured
in completed output tokens per second; higher is better.

* **Offline FOM:** output token throughput when all samples are available at once.
* **Server FOM:** output token throughput at the highest Poisson arrival rate for which
  the 99th-percentile TTFT and TPOT stay within the limits above.

A result counts only if LoadGen reports it as ``VALID`` (minimum duration met and the
early-stopping latency checks passed) and the accuracy and compliance runs pass (see
`Validation`_). See :ref:`mlperf-inference-timing` for what is measured.

***************************
 Source code modifications
***************************

This benchmark is governed only by the `MLPerf Inference v6.1 rules`_; the general ATS-6
run rules do not apply. The required projection must follow the closed-division rules.
In summary:

* The model, datasets, preprocessing, postprocessing, sampling settings, and maximum
  output lengths are fixed. Retraining is not allowed.
* Quantization is allowed, using the MLCommons calibration dataset under the MLPerf
  quantization rules. The reference result uses MXFP4 weights and activations and an
  FP8 KV cache.
* The serving engine, kernels, batching and scheduling, parallelization, and the number
  of model replicas may be changed, provided the accuracy and compliance runs pass.
* Speculative decoding is not allowed in the Server scenario. It is allowed only in the
  Interactive scenario, with the EAGLE3 configuration that the rules specify.
* Techniques that improve performance only by creating batches of identical samples,
  and sorting samples beyond the boundary of the dataset, are not allowed.

An open-division result may be reported in addition to the closed result. See
:ref:`mlperf-inference-open-division`.

**********
 Building
**********

Any implementation that meets the closed-division rules may be used. Two starting points
are recommended:

* The `MLCommons reference implementation
  <https://github.com/mlcommons/inference/tree/d8230cdd2b375f462a7ddca830a4a9b348e5da65/language/gpt-oss-120b>`__,
  based on SGLang. Commit ``d8230cdd2b375f462a7ddca830a4a9b348e5da65`` of the
  ``mlcommons/inference`` repository is the LoadGen version used by the reference
  result.
* The implementation used for the reference result, in the `AMD submission
  <https://github.com/mlcommons/inference_results_v6.1/tree/main/closed/AMD>`__ of
  ``mlcommons/inference_results_v6.1``. The setup scripts are in
  ``setup/gpt-oss-120b/`` (container build, dataset download, and model download), and
  the harness and configurations are in ``src/gpt-oss-120b/``. AMD also publishes the
  container image ``rocm/amd-mlperf:mi355x_gptoss_120b_inference_6.1``.

The reference result used the following software stack:

.. list-table:: Reference result software stack
    :header-rows: 1

    - - Component
      - Version
    - - Serving engine
      - vLLM 0.22.1.dev0 (``0b3ba88f1``)
    - - Framework
      - PyTorch 2.10.0 (``8514f05``)
    - - GPU software
      - ROCm 7.2.2, AITER, hipBLASLt
    - - Quantization
      - AMD Quark
    - - LoadGen
      - 6.0.16 (``d8230cdd2b``)
    - - Operating system
      - Ubuntu 22.04.2 LTS, Linux 5.15.0-70-generic

*********
 Running
*********

The steps below follow the reference result's implementation. Other implementations
must use the same datasets, model, and generation settings.

#. Download the datasets and the model with the scripts in ``setup/gpt-oss-120b/``, or
   with the MLCommons download commands in the reference implementation README.

#. Start a worker on each node. Each worker runs one vLLM engine per GPU and receives
   requests from the head node over ZMQ. The Server scenario uses
   ``harness_llm/backends/vllm/zmq/distributed_async_server.py`` and the Offline
   scenario uses ``distributed_sync_offline.py``.

#. Start the harness on the head node. It runs LoadGen and sends queries to the workers.
   Following AMD's README, the Server run is started with:

   ::

       bash run_harness.sh --config-path gpt-oss-120b --config-name server_mi355x_mn \
           --backend zmq harness_config.device_count=72

.. list-table::
    :header-rows: 1

    - - Argument
      - Meaning
    - - ``--config-name server_mi355x_mn``
      - Harness configuration for the scenario and system. ``offline_mi355x_mn``
        selects the Offline scenario.
    - - ``--backend zmq``
      - Sends requests to the worker nodes over ZMQ.
    - - ``harness_config.device_count=72``
      - Total number of GPUs across all workers.

Each run writes LoadGen logs (``mlperf_log_summary.txt`` and ``mlperf_log_detail.txt``),
and accuracy runs also write ``mlperf_log_accuracy.json``. These logs are the input to
the accuracy script and the submission checker (see `Validation`_).

.. _mlperf-inference-run-parameters:

Runtime parameters
------------------

The following parameters determine how the work is divided:

Model replicas and tensor parallelism
    The reference result runs one model replica per GPU (``tensor_parallel_size: 1``),
    so 72 replicas serve requests independently. Larger tensor-parallel sizes reduce the
    weight memory per GPU but add communication.

``max_num_seqs``
    Maximum concurrent requests per engine: 1,024 in the Server configuration and
    1,792 in the Offline configuration.

``max_num_batched_tokens`` and ``max_model_len``
    Maximum tokens processed per engine step (65,536) and maximum sequence length
    (32,768).

``gpu_memory_utilization``
    Fraction of GPU memory the engine may use (0.95 for Server and 0.96 for Offline).
    Memory not used by the weights holds the KV cache.

``target_qps``
    The query rate LoadGen targets. In the Server scenario it sets the Poisson arrival
    rate; in the Offline scenario it sets how many samples are sent. The reference
    result's logs show 747 for Server and 738 for Offline. The ``user_mi355x_mn.conf``
    file in the submission has different values (705 and 820), so take the values from
    the logs.

************
 Validation
************

A result is valid if:

* An accuracy run scores 82.30% or higher, using the accuracy dataset and the accuracy
  generation settings.
* LoadGen reports each performance run as ``VALID``.
* The compliance tests pass:

  * TEST07 checks accuracy in performance mode on GPQA (threshold 60.698%), with the
    performance generation settings and high reasoning effort.
  * TEST09 checks that the mean output length in performance mode is within ±10% of the
    reference (1,278.20 tokens).

* The submission passes the MLPerf submission checker in the ``mlcommons/inference``
  repository.

**************
 Memory usage
**************

The released checkpoint is 65.2 GB, so one replica fits on one accelerator with 288 GB
of HBM. The rest of the memory holds the KV cache, which bounds the number of concurrent
requests. With an FP8 KV cache, each token held by the 18 full-attention layers takes
about 18 KB (18 layers × 8 key/value heads × 64 × 2 bytes for keys and values); the
sliding-window layers hold only the last 128 tokens. This is an estimate, not a
measurement; how much of the cache a serving engine can use depends on its allocator.

.. _mlperf-inference-reference-result:

**********************************************
 Reference result: MLPerf v6.1 entry 6.1-0004
**********************************************

The reference result is MLPerf Inference v6.1 Datacenter entry 6.1-0004, a
closed-division submission by AMD on 72 GPUs. There is no El Capitan baseline for this
benchmark.

.. list-table:: Reference system
    :header-rows: 1

    - - Property
      - Value
    - - System
      - 9x8xMI355X_2xEPYC_9575F
    - - Availability
      - Available
    - - Nodes
      - 9
    - - Accelerators
      - 72 AMD Instinct MI355X (gfx950), 8 per node
    - - Accelerator memory
      - 288 GB HBM3E per GPU
    - - Accelerator interconnect
      - AMD Infinity Fabric, all-to-all within a node
    - - Host processors
      - 2 AMD EPYC 9575F (64 cores each) per node
    - - Host memory
      - 3 TB (24 × 128 GB DDR5-6000) per node
    - - Network between nodes
      - Ethernet; the head node sends requests to the workers over ZMQ and TCP. AMD's
        technical write-up lists AMD Pensando Pollara 400 AI NICs.
    - - Local storage
      - 3.5 TB NVMe SSD per node

.. list-table:: Reference run configuration
    :header-rows: 1

    - - Parameter
      - Value
    - - Replicas
      - 72 vLLM engines, one per GPU (tensor-parallel size 1)
    - - Numeric formats
      - MXFP4 weights and activations (W4A4), FP8 KV cache
    - - Concurrent requests per engine
      - 1,024 (Server) and 1,792 (Offline)
    - - Other engine settings
      - Chunked prefill and prefix caching off; full and piecewise graph capture
    - - LoadGen settings
      - ``target_qps`` 747 (Server) and 738 (Offline); 600-second minimum duration

.. list-table:: Reference result
    :header-rows: 1

    - - Scenario
      - Throughput (tokens/s)
      - Per GPU (tokens/s)
      - 99th-percentile TTFT
      - 99th-percentile TPOT
      - Accuracy
    - - Offline
      - **1,039,900**
      - 14,443
      - n/a
      - n/a
      - 83.230%
    - - Server
      - **964,468**
      - 13,395
      - 1.76 s (limit 3 s)
      - 70.3 ms (limit 80 ms)
      - 83.446%

Both runs are ``VALID``. The Server run issued 454,116 queries; its mean TTFT was 1.06 s
and its mean TPOT was 60.1 ms. The Offline run sent 487,080 samples in one query and
processed 762 samples/s. The per-GPU values are the throughput divided by 72; they
are not MLPerf metrics.

.. _mlperf-inference-performance-projections:

*************************
 Performance projections
*************************

Project the Offline and Server FOMs (output tokens per second) of GPT-OSS-120B on the
proposed system, following the closed-division rules.

.. _mlperf-inference-required-parameters:

Required parameters
-------------------

.. list-table::
    :header-rows: 1

    - - Parameter
      - Required value
    - - Model
      - ``openai/gpt-oss-120b`` revision ``b5c939d``, with quantization only
    - - Datasets
      - The MLCommons performance (6,396 prompts) and accuracy (4,395 samples) datasets
    - - Sampling
      - Temperature 1.0, top-p 1.0, top-k disabled
    - - Maximum output length and reasoning effort
      - 10,240 tokens and low effort for performance; 32,768 tokens and high effort for
        accuracy
    - - Accuracy
      - 82.30% or higher
    - - Server latency limits
      - 99th-percentile TTFT 3,000 ms and TPOT 80 ms
    - - Minimum run duration
      - 600 seconds

System scale
------------

The projection must use at least as many accelerators as the reference result: 72. The
reference result's 9 nodes are given for context only; the number of accelerators per
node may differ on the proposed system. The number of nodes, accelerators per node,
replicas, and tensor parallelism may be chosen freely.

An Interactive scenario result (TTFT 2,000 ms and TPOT 20 ms) may be reported in
addition to the Server result. It does not replace the Server result.

.. _mlperf-inference-open-division:

Optional open-division result
-----------------------------

An open-division result may be reported as a secondary, optimized result. It does not
replace the closed-division projection. For each open-division result, describe every
difference from the closed-division rules, such as model changes, retraining,
speculative decoding outside the Interactive scenario, or different generation settings.

Reporting
---------

For each projection, report:

* The Offline and Server throughputs, and the 99th-percentile TTFT and TPOT of the Server
  run.
* The accuracy score and the TEST07 and TEST09 results.
* The node and accelerator counts, the number of replicas, and the parallelism of each
  replica.
* The numeric formats used for weights, activations, and the KV cache.
* The hardware, system software, serving engine, framework, and kernel library versions,
  and build options.
* The LoadGen settings (``target_qps`` and duration).
* Any source code modifications and how they comply with the `MLPerf Inference v6.1
  rules`_.

Identify the measurements used to support each projection and describe the extrapolation
method and its assumptions. When comparing with the reference result, state how the
proposed system's configuration differs from it.

.. _mlperf-inference-appendix:

**********
 Appendix
**********

.. _mlperf-inference-timing:

LoadGen timing details
----------------------

LoadGen measures the run from when it issues the first query until the last response is
complete, and it records the TTFT and total latency of every sample.

.. list-table:: Work included in the FOM
    :header-rows: 1

    - - Included work
      - What it involves
    - - Request handling
      - Receiving queries from LoadGen, queuing, scheduling, and batching requests, and
        distributing them to replicas or nodes.
    - - Prefill
      - Processing the prompt tokens of each request.
    - - Decode
      - Generating output tokens, including MoE routing, attention over the KV cache,
        and sampling.
    - - Responses
      - Returning first tokens and completed outputs to LoadGen.
    - - Other in-run overhead
      - Memory allocation, compilation, and synchronization that occur during the run.

.. list-table:: Work excluded from the FOM
    :header-rows: 1

    - - Excluded work
      - What it involves
    - - Setup
      - Starting containers, engines, and workers, and loading the model weights.
    - - Warmup
      - Running requests before LoadGen starts the timed run, to compile kernels and
        capture graphs.
    - - Data preparation
      - Downloading the datasets and model, and calibrating the quantized model.
    - - Accuracy evaluation
      - Scoring the accuracy run's outputs.

************
 References
************

* `MLPerf Inference v6.1 rules`_ (``mlcommons/inference_policies`` at commit
  ``ff7edba545fded369e7e7e3d5a2f0bab4a95eece``, the latest revision for v6.1)
* `MLCommons GPT-OSS-120B reference implementation
  <https://github.com/mlcommons/inference/tree/d8230cdd2b375f462a7ddca830a4a9b348e5da65/language/gpt-oss-120b>`__
* `MLPerf Inference v6.1 results repository <https://github.com/mlcommons/inference_results_v6.1>`__
* `AMD 72-GPU result logs
  <https://github.com/mlcommons/inference_results_v6.1/tree/main/closed/AMD/results/9x8xMI355X_2xEPYC_9575F/gpt-oss-120b>`__
* `Technical Dive into AMD MLPerf Inference v6.1 Submission
  <https://rocm.blogs.amd.com/artificial-intelligence/mlperf-inf-v6.1/README.html>`__
* `gpt-oss-120b on Hugging Face <https://huggingface.co/openai/gpt-oss-120b>`__
* OpenAI, "gpt-oss-120b & gpt-oss-20b Model Card," 2025,
  `arXiv:2508.10925 <https://arxiv.org/abs/2508.10925>`__

.. _MLPerf Inference v6.1 rules: https://github.com/mlcommons/inference_policies/blob/ff7edba545fded369e7e7e3d5a2f0bab4a95eece/inference_rules.adoc
