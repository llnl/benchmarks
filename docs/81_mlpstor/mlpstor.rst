##############
MLPerf Storage
##############

`MLPerf Storage <https://github.com/mlcommons/storage/blob/main/docs/README.md>`_ is a benchmark suite developed to test storage performance under artificial or super intelligence (SI) related workloads. MLPerf Storage is part of the standard ML Commons consortium and is built around the `DLIO <https://github.com/argonne-lcf/dlio_benchmark>`_ deep learning benchmark.

.. note:: For any questions about ATS-6 Storage Benchmarks, please contact ATS6-Storage-Benchmarks <ats6-storage-benchmarks@llnl.gov>.

Purpose
*******
Standard parallel high-performance storage benchmarks were written to test HPC workloads, including streaming sequential or random data. MLPerf Storage models I/O patterns representative of modern SI *training* and *checkpointing* workloads, including how contemporary accelerators might be impacted by a particular storage solution.

.. _characteristics:

Characteristics
***************

MLPerf Storage tests `Training <https://github.com/mlcommons/storage/blob/main/training/README.md>`_, `Checkpointing <https://github.com/mlcommons/storage/blob/main/checkpointing/README.md>`_ and other workloads for a given computer vision model, RetinaNet or UNet3D, across one or more client nodes using a specified number of *simulated* accelerators (GPUs) and a given I/O interface. The general benchmark command syntax is:

.. code-block:: none

   mlpstorage <closed|open|whatif> <benchmark> <model|algorithm> <command> <file|object> ...

        - The first argument is the *mode*: <open|closed>, allowing or disallowing customizations, respectively. All required ATS-6 submissions will be *closed* runs.
        - The second argument is the workload benchmark to run: <checkpointing|training>
        - The third argument specifies the synthetic model to use, RetinaNet or UNet3D
        - The fourth argument denotes the benchmark action to perform: <datasize|datagen|run|configview>
        - The fifth argument specifies the I/O interface to use: <file|s3>
        - Additional parameters are supported to simulate different accelerators types and quantities, file/object counts, and more.

Training
========

Training workloads simulate the training of a model across a given number of compute nodes with a specified number of simulated accelerators, e.g. an Nvidia B200, per node. The benchmark measures how busy it is able to keep those simulated accelerators while performing I/O. Results show the achieved utilization, throughput of the training session and throughput to the storage system.

Checkpointing
=============

Checkpointing workloads measure how quickly a specified model can store (write) and load (read) a checkpoint to/from the provided storage system. Unlike the Training runs, the aggregate number of simulated accelerators used for the benchmark run is fixed according to which model is chosen. The number of MPI processes must match that number of accelerators. The choices of models for checkpointing tests, with the associated number of accelerators are:

* Llama-3 8B:   8 accelerators
* Llama-3 70B:  64 accelerators
* Llama-3 405B: 512 accelerators
* Llama-3 1T:   1024 accelerators

.. _foms:

Figures of Merit
================

Figures of Merit (FoMs) are printed in the *dlio.log* files in each run's results directory. Those FoMs are identified by the preceding text, "[METRIC]", as shown below.

* Training: For training runs, there are a total of 5 FoMs that all must be reported:

  * The specified number of simulated accelerators for the run
  * Utilization of the accelerators: :math:`AU\% = (compute\_time_{total}/benchmark\_running\_time_{total}) * 100`.
  * Training throughput
  * Training I/O Throughput
  * Whether the run meets performance expectations

.. code-block::

    [METRIC] Number of Simulated Accelerators: 4
    [METRIC] Training Accelerator Utilization [AU] (%): 94.4286 (0.4908)
    [METRIC] Training Throughput (samples/second): 1903.7393 (9.8968)
    [METRIC] Training I/O Throughput (MiB/second): 586.3437 (3.0482)
    [METRIC] train_au_meet_expectation: success
..

* Checkpointing: For each of the three checkpointing model sizes (70B, 405B, 1T) and for each data access protocol (POSIX, S3), the following FoMs must be reported

  * Duration: Maximum time across all processes
  * Throughput: Minimum throughput across all processes

.. code-block::

    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint save duration (seconds): 19.6279 (0.8521)
    [METRIC] Checkpoint save I/O Throughput (GiB/second): 5.3436 (0.2093)
    [METRIC] ==========================================================
    ...
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint load duration (seconds): 9.9284 (0.3288)
    [METRIC] Checkpoint load I/O Throughput (GiB/second): 10.5570 (0.3337)
    [METRIC] ==========================================================
..

.. _problems:

Problems
********

Training
========

MLPerf Storage Training submissions require two sets of results for each data access protocol (POSIX, S3):
#. A measured run across one SSU using the maximum number of nodes, with 4 simulated Nvidia B200 accelerators per node, that the SSU can sustain at 85% or higher utilization .
#. A projected maximum number of nodes, with 4 Nvidia B200s per node, that a 100PiB storage solution could sustain at 85% or higher utilization. 

Respondents are required to perform and submit results for an unmodified *Closed* run for each benchmark.

    1) Training - RetinaNet - File
        - Mode: closed
        - Model: RetinaNet
        - Number of (hosts:accelerators): <Max sustainable as determined by respondent>
        - Accelerator type: b200
        - I/O interface: file
        - Num files: <specified by *datasize* command>
    2) Training - RetinaNet - Object
        - Mode: closed
        - Model: RetinaNet
        - Number of (hosts:accelerators): <Max sustainable as determined by respondent>
        - Accelerator type: b200
        - I/O interface: object (s3)
        - Num objects: <specified by *datasize* command>

Checkpointing
=============

MLPerf Storage Checkpointing submissions require three sets of results for each data access protocol (POSIX, S3):
#. A measured run across one SSU using the *Llama-3 70B* model with 64 simulated B200 accelerators.
#. A measured run across one SSU using the *Llama-3 405B* model with 512 simulated B200 accelerators.
#. A measured run across one SSU using the *Llama-3 1T* model with 1024 simulated B200 accelerators.

Respondents are required to perform and submit results for an unmodified *Closed* run for each benchmark.

    1) Checkpointing - RetinaNet - File
        - Mode: closed
        - Model: Llama3-[70B,405B,1T]
        - Number of (processes): [64,512,1024]
        - Accelerator type: b200
        - I/O interface: file
    2) Checkpointing - RetinaNet - Object
        - Mode: closed
        - Model: Llama3-[70B,405B,1T]
        - Number of (hosts:processes): [64,512,1024]
        - Accelerator type: b200
        - I/O interface: object (s3)

Source code modifications
*************************

Please see :ref:`StorageRunRules` for general guidance on allowed modifications. *Baseline* runs are equivalent to MLPerf Storage's *Closed* run mode and do not permit code modifications.

.. _installation:

Installation
************

Installation of MLPerf Storage can be done by following the `Installation Instructions <https://github.com/mlcommons/storage#installation>`_.

MLPerf Storage is dependent on a working MPI environment and numerous Python package dependencies. The Python dependencies can generally be automatically installed with the included `setup_env.sh` script. Quick Install directions are:

.. code-block:: bash

  $ git clone https://github.com/mlcommons/storage.git mlp_storage && cd mlp_storage
  $ ./setup_env.sh && source .venv/bin/activate
  $ (mlpstorage) $

Submissions will use version 3.0.46 or later of the MLPerf Storage code:

.. code-block:: bash

   $ (mlpstorage) $ version
   3.0.46
.. _running:

Running
*******

`Detailed documentation on command line options <https://github.com/mlcommons/storage/blob/main/README.md#cli-structure>` provides information on the various options to the `mlperf_storage` binary; however, sample command lines for the different benchmarks are provided below.

Sample tests provided here were performed under the following software environment:
  * TOSS 4.8 (RHEL 8.10) x86_64
    * kernel v4.18.0-553.144.1
  * Python v3.13.2
  * OpenMPI 4.1.8
  * Flux resource scheduler

.. _chkpointing:

Checkpointing
=============

Suggested instructions to setup and execute the steps for the the Training run are:

    1. Create and initialize a folder for mlpstorage test results that lies outside the mlpstorage code directory. (Only performed once for all benchmarks)
        1. :code:`mkdir -p ${results_dir}`
        2. :code:`mlpstorage init <orgname> ${results_dir}`
    2. Define and create a folder or bucket for checkpoint data I/O.
        1. :code:`mkdir -p ${chkpt_dir}`
    3. Run `mlpstorage` with the pre-defined destinations and parameter values from the :ref:`Problems <problems>` section, along with the amount of system memory on the machine running the test.

*Important*: Caches should be flushed on all nodes between Write and Read phases of the checkpoint benchmark with :code:`echo 3 > /proc/sys/vm/drop_caches`. If the Checkpointing run is unable to automatically flush the caches, the write and read phases can be run separately to allow a manual clearing. To split phases, specify the :code:`--num-checkpoints-read=0` option for the Write phase and :code:`--num-checkpoints-write=0` for the Read phase.

Sample POSIX File I/O-based Checkpoint test across 8 nodes with split phases:
-----------------------------------------------------------------------------

.. code-block:: bash

    # Set up mlpstorage run environment
    (mlpstorage) $ systemname=$(hostname)-file
    (mlpstorage) $ chkpt_dir=/path/to/file system/checkpointing
    (mlpstorage) $ results_dir=$HOME/mlperf_storage_results/ # Different f/s from $datadir
    (mlpstorage) $ mkdir -p ${chkpt_dir}
    (mlpstorage) $ mkdir -p ${results_dir}
    (mlpstorage) $ mlpstorage init $(hostname -d) ${results_dir} # If not done previously

    # Write phase
    (mlpstorage) $ TMPDIR=${chkpt_dir} mlpstorage closed checkpointing run file \
                   --systemname ${systemname} \
                   --client-host-memory-in-gb 502 \
                   --model llama3-8b \
                   --hosts node1 node2 node node4 node5 node6 node7 node8 \
                   --num-processes 8 \
                   --checkpoint-folder ${chkpt_dir} \
                   --results-dir ${results_dir} \
                   --num-checkpoints-read=0

    # Clear the cache (This might require admin access to the system)
    (mlpstorage) $ sudo clush -b -w node[1-8] 'echo 3 > /proc/sys/vm/drop_caches'

    # Read phase
    (mlpstorage) $ TMPDIR=${chkpt_dir} mlpstorage closed checkpointing run file \
                   --systemname ${systemname} \
                   --client-host-memory-in-gb 502 \
                   --model llama3-8b \
                   --hosts node1 node2 node node4 node5 node6 node7 node8 \
                   --num-processes 8 \
                   --checkpoint-folder ${chkpt_dir} \
                   --results-dir ${results_dir} \
                   --num-checkpoints-write=0

..

Sample S3 Object I/O-based Checkpoint test on one node with split phases:
-------------------------------------------------------------------------

.. code-block:: bash

    # Set up AWS environment and pre-create bucket (if necessary)
    (mlpstorage) $ AWS_ACCESS_KEY_ID=<access key id>
    (mlpstorage) $ AWS_SECRET_ACCESS_KEY==<secret access key>
    (mlpstorage) $ AWS_ENDPOINT_URL=https://<s3.domain>
    (mlpstorage) $ BUCKET=mlp-storage
    (mlpstorage) $ STORAGE_LIBRARY=s3dlio
    (mlpstorage) $ STORAGE_URI_SCHEME=s3
    (mlpstorage) $ BUCKET=mlp-storage
    (mlpstorage) $ aws s3api create-bucket --bucket ${BUCKET}

    # Set up mlpstorage run environment
    (mlpstorage) $ systemname=$(hostname)-s3
    (mlpstorage) $ chkpt_bkt="s3://${BUCKET}" # s3:// prefix is necessary
    (mlpstorage) $ results_dir=$HOME/mlperf_storage_results/ # Different f/s from $datadir
    (mlpstorage) $ mkdir -p ${results_dir}
    (mlpstorage) $ mlpstorage init $(hostname -d) ${results_dir} # If not done previously

    # Write phase
    (mlpstorage) $ mlpstorage closed checkpointing run object \
                   --systemname ${systemname} \
                   --client-host-memory-in-gb 502 \
                   --model llama3-8b \
                   --hosts 127.0.0.1 \
                   --num-processes 8 \
                   --checkpoint-folder ${chkpt_bkt} \
                   --results-dir ${results_dir} \
                   --num-checkpoints-read=0

    # Clear the cache (This might require admin access to the system)
    (mlpstorage) $ sudo echo 3 > /proc/sys/vm/drop_caches

    # Read phase
    (mlpstorage) $ mlpstorage closed checkpointing run object \
                   --systemname ${systemname} \
                   --client-host-memory-in-gb 502 \
                   --model llama3-8b \
                   --hosts 127.0.0.1 \
                   --num-processes 8 \
                   --checkpoint-folder ${chkpt_bkt} \
                   --results-dir ${results_dir} \
                   --num-checkpoints-write=0

..

.. _training:

Training
========

Running the Training benchmark is a 3-stage process, with each stage requiring a sub-command with certain parameters. Those sub-commands are:
    * `datasize`: Determine the problem size
    * `datagen`: Generate the training data
    * `run`: Simulate training the data on accelerators

Once the appropriate dataset is sized and generated for a particular configuration, it is generally not necessary to re-run the *datasize* and *datagen* subcommands.

Suggested instructions to setup and execute the steps for the the Training run are:

    1. Define and create a folder or bucket for the training dataset.
    2. Create and initialize a folder for mlpstorage test results that lies outside the mlpstorage code directory. (Only performed once for all benchmarks)
    3. Run the *mlpstorage ... training ... datasize ...* command with number of host clients (1), client RAM in GB, number of simulated accelerators (4) and accelerator type (b200)
        * Note the number of training files and the suggested commandline near the end to generate the dataset.
    4. Run the suggested `mlpstorage ... training ... datagen ...` command from step 3.
    5. Run the `mlpstorage ... training ... run` command to run the training benchmark on the data.


Sample POSIX File I/O-based Training run on one node:
-----------------------------------------------------

.. code-block:: bash

    # Set up mlpstorage run environment
    (mlpstorage) $ systemname=$(hostname)-file
    (mlpstorage) $ data_dir=/path/to/file system/training
    (mlpstorage) $ results_dir=$HOME/mlperf_storage_results/ # Different f/s from $datadir
    (mlpstorage) $ mkdir -p ${data_dir}
    (mlpstorage) $ mkdir -p ${results_dir}
    (mlpstorage) $ mlpstorage init $(hostname -d) ${results_dir} # If not done previously

    # Run datasize command to determine size of dataset to generate
    (mlpstorage) $ mlpstorage closed training retinanet datasize \
                   --hosts 127.0.0.1 \
                   --client-host-memory-in-gb 252 \
                   --num-client-hosts 1 \
                   --max-accelerators 4 \
                   --accelerator-type b200 \
                   --systemname ${systemname} \
                   --results-dir ${results_dir}

    # Capture suggested *datagen* command with dataset size information

        ...
        2026-08-24 09:31:12|RESULT: Minimum file count dictated by dataset size to memory size ratio.
        2026-08-24 09:31:12|RESULT: Number of training files: 4189149
        2026-08-24 09:31:12|RESULT: Number of training subfolders: 0
        2026-08-24 09:31:12|RESULT: Total disk space required for training: 1260.00GiB
        2026-08-24 09:31:12|RESULT: Run the following command to generate data:
        mlpstorage closed training retinanet datagen file --hosts 127.0.0.1 --exec-type=mpi --num-processes=4 --results-dir=${results_dir} --data-dir=<INSERT_DATA_DIR> --systemname=${systemname} --params dataset.num_files_train=4189149 dataset.num_subfolders_train=0 dataset.total_disk_bytes=1352914993593 dataset.skip_listing=True dataset.listing_validation_interval=1000
        ...

    # Run suggested datagen command to generate dataset
    (mlpstorage) $ mlpstorage closed training retinanet datagen file \
                   --hosts 127.0.0.1 \
                   --num-processes 4 \
                   --results-dir ${results_dir} \
                   --data-dir ${data_dir} \
                   --systemname ${systemname} \
                   --params dataset.num_files_train=4189149 \
                     dataset.num_subfolders_train=0 \
                     dataset.total_disk_bytes=1352914993593 \
                     dataset.skip_listing=True \
                     dataset.listing_validation_interval=1000

    # Clear the cache (This might require admin access to the system)
    (mlpstorage) $ sudo echo 3 > /proc/sys/vm/drop_caches

    # Execute the training run
    (mlpstorage) $ mlpstorage closed training retinanet run file \
                   --hosts 127.0.0.1 \
                   --num-accelerators 4 \
                   --accelerator-type b200 \
                   --results-dir ${results_dir} \
                   --data-dir ${data_dir} \
                   --client-host-memory-in-gb 252 \
                   --systemname ${systemname} \
                   --params dataset.num_files_train=4189149

..

Sample S3 Object I/O-based Training run on 10 nodes:
----------------------------------------------------

.. code-block:: bash

    # Set up *mlpstorate* run environment to include AWS S3
    # and pre-create bucket (if necessary)
    (mlpstorage) $ AWS_ACCESS_KEY_ID=<access key id>
    (mlpstorage) $ AWS_SECRET_ACCESS_KEY==<secret access key>
    (mlpstorage) $ AWS_ENDPOINT_URL=https://<s3.domain>
    (mlpstorage) $ BUCKET=mlp-storage
    (mlpstorage) $ STORAGE_LIBRARY=s3dlio
    (mlpstorage) $ STORAGE_URI_SCHEME=s3
    (mlpstorage) $ systemname=$(hostname)-s3
    (mlpstorage) $ data_dir="s3://${BUCKET}"
    (mlpstorage) $ results_dir=$HOME/mlperf_storage_results/
    (mlpstorage) $ mkdir -p ${results_dir}
    (mlpstorage) $ mlpstorage init $(hostname -d) ${results_dir} # If not done previously
    (mlpstorage) $ aws s3api create-bucket --bucket ${BUCKET} # If ${BUCKET} doesn't exist

    # Run datasize command to determine size of dataset to generate
    # The option to provide a bucket location with --data-dir appears invalid
    (mlpstorage) $ mlpstorage closed training retinanet datasize \
                   --hosts node1 node2 node3 node4 node5 node6 node7 node8 node9 node10 \
                   --client-host-memory-in-gb 252 \
                   --num-client-hosts 10 \
                   --max-accelerators 40 \
                   --accelerator-type b200 \
                   --systemname ${systemname} \
                   --results-dir ${results_dir}

    # Capture suggested *datagen* command with dataset size information
    # Note that objects will be created, rather than files

        ...
        2026-09-17 20:55:11|RESULT: Minimum file count dictated by dataset size to memory size ratio.
        2026-09-17 20:55:11|RESULT: Number of training files: 41891481
        2026-09-17 20:55:11|RESULT: Number of training subfolders: 0
        2026-09-17 20:55:11|RESULT: Total disk space required for training: 12600.00GiB
        2026-09-17 20:55:11|RESULT: Run the following command to generate data:
        mlpstorage closed training retinanet datagen file --hosts node1 node2 node3 node4 node5 node6 node7 node8 node9 node10 --exec-type=mpi --num-processes=40 --results-dir=${results_dir} --data-dir=<INSERT_DATA_DIR> --systemname=${systemname} --params dataset.num_files_train=41891481 dataset.num_subfolders_train=0 dataset.total_disk_bytes=13529147029317 dataset.skip_listing=True dataset.listing_validation_interval=10000
        ...

    # Run suggested datagen command to generate dataset
    (mlpstorage) $ mlpstorage closed training retinanet datagen object \
                   --hosts node1 node2 node3 node4 node5 node6 node7 node8 node9 node10 \
                   --num-processes 40 \
                   --results-dir ${results_dir} \
                   --data-dir ${data_dir} \
                   --systemname ${systemname} \
                   --params dataset.num_files_train=41891481 \
                     dataset.num_subfolders_train=0 \
                     dataset.total_disk_bytes=13529147029317 \
                     dataset.skip_listing=True \
                     dataset.listing_validation_interval=10000

    # Clear the cache (This might require admin access to the system)
    (mlpstorage) $ sudo clush -b -w node[1-8] 'echo 3 > /proc/sys/vm/drop_caches'

    # Execute the training run
    (mlpstorage) $ mlpstorage closed training retinanet run object \
                   --hosts node1 node2 node3 node4 node5 node6 node7 node8 node9 node10 \
                   --num-accelerators 40 \
                   --accelerator-type b200 \
                   --results-dir ${results_dir} \
                   --data-dir ${data_dir} \
                   --client-host-memory-in-gb 252 \
                   --systemname ${systemname} \
                   --params dataset.num_files_train=41891481

..

Validation & Reporting
**********************

Valid runs show the Figures of Merit for Checkpointing and Training runs, and will have Training results show :code:`train_au_meet_expectation: success`.

For each submission, the following artifacts should be submitted to report the achieved results:
  * A table showing the the achieved Figures of Merit for each benchmark
  * A TAR archive of the results directory that has been cleaned of any non-relevant benchmark runs

Example Results
***************

As presented in the :ref:`Figures of Merit <foms>` section, results are prefixed in the log files with :code:`[METRIC]`. Such results from various Checkpointing and Training runs are presented here as examples, based on the back-end storage used.

Lustre
======

.. code-block:: bash

    * Tuolumne - NVMe-based Lustre (Rabbit)
      * 1x HPE/Cray EX255a
      * CPU: AMD MI300a
      * Memory: 512GB HBM
      * F/S Lustre w/ 1 MDT + 1 OST on 2 Rabbit Modules

    # Checkpoint Write
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint save duration (seconds): 47.7386 (0.9589)
    [METRIC] Checkpoint save I/O Throughput (GiB/second): 2.1942 (0.0441)
    [METRIC] ==========================================================

    # Checkpoint Load
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint load duration (seconds): 40.8838 (1.0364)
    [METRIC] Checkpoint load I/O Throughput (GiB/second): 2.5627 (0.0675)
    [METRIC] ==========================================================

    # Training Run
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 4
    [METRIC] Training Accelerator Utilization [AU] (%): 94.4286 (0.4908)
    [METRIC] Training Throughput (samples/second): 1903.7393 (9.8968)
    [METRIC] Training I/O Throughput (MiB/second): 586.3437 (3.0482)
    [METRIC] train_au_meet_expectation: success
    [METRIC] ==========================================================

..

Local XFS
=========

.. code-block:: bash

    * Tuolumne - NVMe-based local XFS (Rabbit)
      * 1x HPE/Cray EX255a
      * CPU: AMD MI300a
      * Memory: 512GB HBM
      * 12 TB XFS volume on 1 Rabbit Module

    # Checkpoint Write
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint save duration (seconds): 19.5647 (3.3145)
    [METRIC] Checkpoint save I/O Throughput (GiB/second): 5.5173 (0.9801)
    [METRIC] ==========================================================

    # Checkpoint Load
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint load duration (seconds): 15.8956 (0.4074)
    [METRIC] Checkpoint load I/O Throughput (GiB/second): 6.5915 (0.1728)
    [METRIC] ==========================================================

    # Training Run
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 4
    [METRIC] Training Accelerator Utilization [AU] (%): 95.0721 (0.2162)
    [METRIC] Training Throughput (samples/second): 1916.8112 (4.3558)
    [METRIC] Training I/O Throughput (MiB/second): 590.3698 (1.3416)
    [METRIC] train_au_meet_expectation: success
    [METRIC] ==========================================================

..

S3 on VAST
==========

.. code-block:: bash

    * Corona - S3 on VAST Appliance
      * 1x Supermicro AS4124GS-TNR
      * CPU: AMD Epyc 7402 24c 2.8 GHz
      * Memory: 256GB DDR4-3200

    # Checkpoint Write
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint save duration (seconds): 40.4392 (6.0167)
    [METRIC] Checkpoint save I/O Throughput (GiB/second): 2.6416 (0.3558)
    [METRIC] ==========================================================

    # Checkpoint Load
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 8
    [METRIC] Checkpoint load duration (seconds): 24.4076 (0.4545)
    [METRIC] Checkpoint load I/O Throughput (GiB/second): 4.2913 (0.0798)
    [METRIC] ==========================================================

    # Training Run
    [METRIC] ==========================================================
    [METRIC] Number of Simulated Accelerators: 4
    [METRIC] Training Accelerator Utilization [AU] (%): 97.9049 (0.0229)
    [METRIC] Training Throughput (samples/second): 1973.7753 (0.4797)
    [METRIC] Training I/O Throughput (MiB/second): 607.9145 (0.1478)
    [METRIC] train_au_meet_expectation: success
    [METRIC] ==========================================================

..
