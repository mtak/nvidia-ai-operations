# 01 · Follow one job across the cluster

Use this as a reference during the orientation and the live experiments in 02 and 04. Discuss the core model first; return to process, socket and state details when examining real jobs. The examples describe a future cluster, not a required simulation.

A scientist submits a two-node training run, closes the laptop and returns to an empty queue. There is no output on the login host. Did the job fail? To answer, separate four events that an orchestrator view can easily collapse into “running” — admission, resource allocation, process launch and application progress.

## What the scheduler buys you

High-throughput computing optimizes completed independent units of work over time. If 100 parameter sweeps can run independently, starting 99 now may be useful. In tightly coupled high-performance computing, a single simulation may partition a spatial domain across processes. At each iteration processes exchange boundary data. A synchronous training collective similarly depends on all participating ranks. Half a parallel job may consume expensive capacity while making no progress.

A **rank** is an application's process identifier within a communication group. A Slurm **task** is a unit of launch, usually one process that may create threads or children. One task per rank is common. A launcher that forks several ranks per task breaks that correspondence. Slurm can arrange simultaneous resource availability without guaranteeing simultaneous instruction execution, a working MPI runtime, or a functioning collective network.

Consider this future request. Read it as a trace specification. There is no scheduler installed in this lab.

```bash
#!/bin/bash
#SBATCH --partition=cpu
#SBATCH --nodes=2
#SBATCH --ntasks=4
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=2
#SBATCH --mem=2G
#SBATCH --time=00:10:00
set -eu
hostname
srun --nodes=2 --ntasks=4 --ntasks-per-node=2 --cpus-per-task=2 --label hostname
```

Assume a consumable CPU and memory configuration, one schedulable CPU per guest vCPU, four available CPUs per worker and sufficient configured memory. The **partition** names an eligible set of nodes and policy limits. Overlapping partitions can expose the same physical capacity. Summing free counts across them can double count nodes.

The **job** identifies the request over its lifecycle. The **allocation** grants two nodes with four CPUs each, 2 GiB per node and a ten-minute time limit. The limit bounds occupancy and informs scheduling. It says nothing about queue delay. If one CPU is busy on each node, six idle CPUs cannot fit eight. Even eight free CPUs split 6+2 on larger nodes cannot satisfy this shape. A different task layout might improve utilization at the cost of locality.

The **batch step** executes the script once on the batch host. Plain `hostname` gives one observation. The explicit **job step** launches four tasks, yielding four labelled observations across two hosts in unspecified order. Two CPUs per task reserve capacity. A single-threaded hostname process will not use both. Binding, enforcement and actual CPU time require separate evidence. Sequential steps can reuse the grant. Concurrent steps can contend inside it even while unrelated cluster CPUs sit idle.

## Who owns the decision?

| Component | State or action | Evidence and limits |
|---|---|---|
| Login client | Constructs requests using options, environment and local configuration | A normal successful `sbatch` return supplies an ID. The submitting terminal can disappear. |
| Active `slurmctld` | Maintains live job, partition and node records, evaluates policy and selects resources through plugins | Later compare `squeue` and `scontrol show job`. A node record reflects the controller's view and can lag local reality. |
| `slurmd` | Long-lived node agent registers resources, accepts authorized launches, forwards messages and reports status | Compare node registration with guest topology and worker journal. SSH bypasses this path. |
| `slurmstepd` | Supervises one step locally, manages task I/O and exit reporting and invokes configured plugins | Look for a process per participating node per step. Several tasks may share one supervisor. A batch host can have several supervisors. |
| `slurmdbd` and SQL, later | Persist accounting records and serve accounting queries | Historical evidence has a different lifetime from live queue entries. A missing row is inconclusive without checking configuration and delivery. |
| Application | Owns data, checkpoints and communication progress | Only workload evidence proves useful work. Scheduler state cannot reconstruct model weights. |

A controller restart needs its checkpoint files. Restoring SQL alone cannot recover the live allocation map. A worker restart instead raises questions about surviving processes and registration. Never clear a spool to see whether a symptom goes away. First preserve state and determine which records are authoritative. During a controller interruption already launched tasks may continue locally while new grants and ordinary step creation stall. Liveness of a PID establishes neither completion nor successful reconciliation.

## A batch job with a remote step

Assume static nodes, default batch placement, no external launcher and controller-managed steps. The first worker is the batch host and first node of this step. Arrows group logical exchanges. Forwarding and completion aggregation can change the packet trace.

```mermaid
sequenceDiagram
    participant L as login01 / sbatch
    participant C as ctl01 / slurmctld
    participant A as cpu01 / slurmd
    participant R as cpu01 / batch script and srun
    participant B as cpu02 / slurmd
    L->>C: Submit script and resource request
    C-->>L: Job ID
    Note over C: Pending until policy and capacity permit
    C->>A: Launch batch on allocated host
    A->>R: Batch slurmstepd starts script
    R->>C: Request step inside job
    C-->>R: Step grant and signed credential
    R->>A: Launch tasks with credential
    A->>B: Forward launch
    A->>A: Local step supervisor starts tasks
    B->>B: Local step supervisor starts tasks
    B-->>R: Remote step I/O and task status
    A-->>R: Local step I/O and task status
    Note over A,B: Step completion reported through worker hierarchy
    A-->>C: Batch completion
    C->>B: Release work and clean up
    C->>A: Release work and clean up
```

1. Submission transfers the script. Its working directory, interpreters, inputs and output parent directory must be usable on the execution hosts. In this course files remain local initially. The default `slurm-%j.out` is normally created on the batch host, with the job ID substituted. The remote task's standard output can flow back through `srun` into that file. A file opened directly by the remote application follows its own filesystem namespace.
2. The controller admits the request and later selects nodes. An invalid request can be rejected immediately. An accepted request can wait for policy, dependencies or a feasible placement. Pending time is distinct from task startup latency.
3. The script runs under the job identity. A call to `srun` within it asks for a subset of the existing grant. Authentication establishes who sent a message. The signed step credential conveys what may be launched where. Consistent numeric identities still matter when opening files and applying local permissions.
4. The launch tree distributes work without making the controller spawn every process. A failure at a forwarding node can appear as multiple missing hosts. Separate the first failed hop from downstream symptoms. The controller remains involved in scheduling and state transitions.
5. Task termination, step completion and allocation release are distinct. A script that ignores a failed command can itself exit successfully. Cleanup may leave a job completing after user processes exit. Compare script status, individual step results and expected artifacts before declaring success.

`salloc` obtains a grant for a command or shell. With a conventional local shell, invoking `srun` there puts the client on login01. A configured interactive step can change shell placement. Standalone `srun` can request both allocation and step. Always identify where the actual client process lives before interpreting a firewall trace.

## Communication contract

```mermaid
flowchart TD
    L[Submit host] -->|Job RPC| C[Controller]
    C -->|Batch launch| A[Worker A]
    B[Worker B] -->|Registration| C
    A -->|Step forwarding| B
    B -->|I/O callback| R[srun on worker A]
    R -->|Step request| C
    X[Rank on A] <-->|Application data| Y[Rank on B]
    C -->|Later accounting| D[SlurmDBD]
```

| Initiator → listener | Conventional TCP destination | Discriminating observation after deployment |
|---|---|---|
| Submission client or worker → controller | `SlurmctldPort` 6817 | A query proves a client path. Registration needs a worker-originated exchange. |
| Controller, launch client or forwarding worker → worker | `SlurmdPort` 6818 | Check the selected address, listener and receiving journal on that worker. |
| Step supervisor → actual `srun` host | Kernel-selected listeners unless `SrunPortRange` restricts them | Capture new connections during a bounded step. Established-return rules alone may miss them. |
| Controller and accounting clients → SlurmDBD | Typically 6819 | Later correlate an accounting query with an identified job. |
| Rank → rank | Runtime and fabric dependent | Test the application transport separately from a hostname step. |

These are design defaults, not instructions to expose ports. Build settings can override daemon ports. A narrow client range simplifies filtering but simultaneous launches require multiple sockets each. Plan for both login and worker clients. Match configured destinations to listeners before changing policy. A successful TCP handshake proves no application-level authorization.

### Read the future configuration like an operator

No settings are activated here. For a fresh static deployment distribute consistent configuration before starting services. Verify effective controller values with `scontrol show config` and compare node records, local files and actual sockets. Treat live endpoint or state-path changes as coordinated maintenance with drained work, backup and controlled restart. A configuration reload cannot move files or rewrite an existing client's sockets.

| Setting | Default or explicit choice | Operational consequence |
|---|---|---|
| `SlurmctldHost` | Supply ctl01 explicitly | Names the controller. A second entry alone cannot make checkpoint storage available. |
| `NodeName`, `NodeHostname`, `NodeAddr` | Configure the logical name. Hostname normally follows it and address defaults to hostname. | An explicit address can separate the transport route from the scheduler name. Verify from each sender. Static daemons cache resolved addresses until restart or reconfiguration, so a new lookup may disagree with a running daemon. |
| `StateSaveLocation` | Upstream default `/var/spool`. Choose a dedicated persistent directory | Requires controller write access and later shared access for failover. Local storage simplifies the initial deployment. |
| `SlurmdSpoolDir` | Upstream `/var/spool/slurmd` | Same path, separate local contents per worker. Sharing it confuses node-specific state. |
| `TreeWidth` | 16 in the target manual | More fan-out reduces depth but increases simultaneous sends. Two guests cannot benchmark scale. |
| `SlurmctldParameters=enable_stepmgr` | Leave unset and omit per-job `--stepmgr` | An optional extern step manager can offload frequent step management and requires `PrologFlags=contain`. Revisit the controller path if enabled. |

## Where prior models break

In a Mesos resource-offer design a framework scheduler decides how to consume offers. Chronos could express recurring work above that layer. Here site scheduling policy and placement operate in the controller. A user starts steps within a grant without implementing an offer loop. An allocation can remain charged while its script sleeps.

For a conventional Kubernetes Deployment, a controller maintains replicas and the scheduler binds individual Pods. A two-node Slurm allocation reserves a coordinated resource shape before launch. Losing one participant can invalidate the entire computation. Requeue policy may permit another attempt, but only the application can define a usable restart point. Kubernetes batch extensions can provide coordinated scheduling too. Compare the configured controller contracts before drawing conclusions.

**Prediction before live deployment.** Predict where the batch script and each explicit step execute, how many tasks and CPUs are requested, and where output appears. Revisit these predictions with actual job IDs, process trees and output in 02 and 04. For the incident, distinguish a Slurm launch or callback failure from an application collective stall using observations at both endpoints. No diagram or socket simulation is required.
