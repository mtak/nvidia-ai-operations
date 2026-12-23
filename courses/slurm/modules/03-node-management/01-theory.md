# Which component can make this worker usable?

Read each section just before its experiment. Keep [slurm.conf](slurm.conf) open.

## A–B · A declaration and a report

On startup slurmd discovers the topology visible inside its OS and registers with slurmctld. On a worker, `sudo slurmd -C` prints a local hardware proposal without changing the running service. Compare the proposal with the static file and the controller's `scontrol show node cpu03`. The latter describes Slurm's resource model. It cannot independently verify the VM settings.

A board groups sockets. Each socket contains physical cores, each core exposes one or more hardware threads. In a VM these are guest abstractions. A guest socket gives no assurance of host NUMA locality or dedicated hardware. For this full-thread layout Sockets is the total socket count across boards, CoresPerSocket describes each package and ThreadsPerCore counts siblings. CPUs counts the exposed logical processors here. Do not copy a host's SMT layout into a guest. With select/cons_tres and CR_Core_Memory the controller tracks cores and memory as consumables. SMT siblings on a core would complicate CPU accounting. Here one logical CPU maps to one guest core.

RealMemory is the configured MB budget. Compare it with detected RealMemory, leaving space for the OS, daemons and workload overhead. FreeMem fluctuates with Linux activity. AllocMem tracks reservations. A request can fit the former and fail the latter. Neither scheduling nor task/affinity proves a hard memory limit. Enforcement belongs in 08.

The controller validates the registration against its node definition. Too little reported memory can invalidate an otherwise reachable host. Extra RAM does not automatically enlarge the configured budget. Check registration tolerances and overrides before interpreting discrepancies. Never suppress validation to admit a bad worker. Predict which observation changes first if a VM boots with less memory while every copy of the file stays identical.

## C–D · Filter first, then choose

A partition names a set of nodes and applies admission and run policy. Default=YES selects cpu when the submitter omits a partition. MaxTime limits requested wall time. Check EnforcePartLimits before assuming an excessive request will be rejected instead of waiting. A node in two partitions has one resource ledger. Think of two queues pointing at the same machines. Unlike a Kubernetes namespace, partition membership directly limits candidate machines.

| Partition State | Accept new submissions here | Start queued work here |
|---|---|---|
| UP (default) | Yes | Yes |
| DOWN | Yes | No |
| DRAIN | No | Yes |
| INACTIVE | No | No |

Assume no Alternate partition. Changing admission does not evict running jobs. A partition drain can still dispatch queued work, so it cannot fence a worker.

Feature defines available labels. ActiveFeatures describes the current set. With static labels and no changeable feature plugin expect matching sets. A plugin can change modes, sometimes through reboot. Weight defaults to 1. Smaller weights favor available eligible nodes, subject to resource fit, selection policy and scheduler decisions. Weight neither reserves a host nor overrides a constraint. A future accelerated pool might prefer general nodes for CPU jobs and constrain on fabric type. A feature cannot allocate a GPU or enforce device access.

Predict where a three-core task in short can run and what happens if that worker is exclusively occupied via cpu.

## E–F · Read state in layers

Use long controller output for base state and flags. Compare the compact queue view before acting.

| Observation | Operational meaning |
|---|---|
| UNKNOWN | Initial state pending contact. State=UNKNOWN in a file does not reset recovered controller history. |
| IDLE, MIXED, ALLOCATED | No allocation, partial use, or allocated capacity. Read CPUAlloc, AllocMem and job requirements to decide whether another task fits. |
| COMPLETING or +COMPLETING | Cleanup can outlive user processes. Wait for epilog and resource release. |
| DRAIN flag | Blocks new allocations on this node across partitions. Work can continue inside existing allocations, including new steps. |
| DRAINING → DRAINED | Display changes as the final job and cleanup leave. A base IDLE plus DRAIN is still fenced. |
| * suffix or NOT_RESPONDING | Controller has lost responses. Check SlurmdTimeout, connectivity, daemon and auth before assuming failure. Prolonged loss can produce DOWN. |
| DOWN | Unavailable. Forcing it can terminate running jobs. Job requeue depends on policy. |
| INVAL / INVALID_REG | Registration rejected. Correct the resource discrepancy and get a fresh valid registration. Other flags may coexist. |

A drain resembles cordoning. Kubernetes drain usually requests evictions. Slurm DRAIN waits for natural completion. A Reason with author and time explains an event and may remain visible after recovery. An idle worker with an old maintenance reason deserves a state and launch check. Preserve incident history. A reason alone neither blocks placement nor authorizes clearing a flag.

ReturnToService controls automatic recovery from DOWN. Default 0 requires operator action, 1 permits valid registration after nonresponse, 2 permits it after any DOWN cause. This lab pins 0. None substitutes for repairing invalid registration or releasing an administrative drain. UNDRAIN removes the drain while preserving the base state. RESUME requests a broader transition, typically IDLE with NoResp until registration. Use it only after confirming ownership and health. Predict what UNDRAIN leaves on a DOWN+DRAIN worker.
