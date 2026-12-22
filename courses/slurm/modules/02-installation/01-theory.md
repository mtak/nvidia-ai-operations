# Read the configuration as an operating contract

Open [slurm.conf](slurm.conf). Before starting, predict what can answer while both workers are stopped. Which observation would prove that the controller has granted resources but a task has yet to start?

## Choose what you are testing

Debian 13 packages split clients, daemons and basic plugins. Their matching dependencies reduce the variables in a first deployment. The archive's 24.11.5 series predates the course upstream reference 26.11.1. Debian may backport fixes without changing that series. Check the actual revision, security tracker and support window before use. Keep this isolated lab off untrusted networks. Never infer production suitability from the exercise.

Build upstream separately to control release cadence and optional dependencies. This adds artifact signing, patch tracking, upgrade testing and dependency ownership. A configure probe can omit a feature when a development header is absent. A packaged plugin can still fail if a linked library is missing. A loadable plugin can remain unused if configuration selects another. Test all three boundaries. Protocol compatibility between releases does not grant binary compatibility for copied plugins. Keep plugins and daemons from the same build. Reimage for a package-family switch and assess state compatibility separately.

## Who trusts whom?

MUNGE authenticates requests via a local socket. The daemon obtains the caller's numeric identity, encodes it with time information and protects it with the realm key. A receiving daemon checks integrity, age and replay conditions. The user never needs key access. A successful decode says nothing about whether that UID maps to the intended account or may use the partition. Root on a realm member is a powerful trust principal. Keep separate realms for unrelated labs and production.

`AuthType` authenticates RPCs. `CredType` covers a job step credential that lets a worker validate a launch grant. Both default to MUNGE here. A valid user credential alone cannot authorize arbitrary placement. The alternative from 23.11 pairs `auth/slurm` and `cred/slurm` with protected Slurm key material and `sackd` on a standalone login host. This removes a separate MUNGE service but shifts client socket availability, key distribution and rollover to Slurm operations. Check package support for sackd and the chosen key format first. Changing authentication requires a coordinated outage with jobs finished and daemons and clients stopped. Keep this comparison on paper.

`SlurmUser=slurm` runs the controller with a dedicated identity resolvable across the cluster. `SlurmdUser=root` allows workers to launch as the requesting UID. Keep service and job IDs consistent across guests, using guest-visible IDs inside unprivileged containers. The local munge service owns its key. It is not the workload identity.

## Follow the running system

```mermaid
flowchart TD
  L[login01 client] -->|submit or request grant 6817| C[ctl01 slurmctld]
  C -->|batch launch 6818| A[batch host slurmd]
  A --> B[batch slurmstepd and shell]
  B --> S[srun on batch host]
  S -->|request step 6817| C
  S -->|launch or forward 6818| W[allocated slurmd processes]
  W --> T[per-node step supervisors]
  T -->|I/O callbacks| S
  W -->|registration 6817| C
```

Logical paths can share hosts or be forwarded. Interactive srun moves the launcher and its listeners to the invoking host. `SrunPortRange` bounds normally ephemeral srun listeners here. Allow the selected range from the required peers on both possible launcher types. It does not bound every client or application port. Inspect actual sockets for allocation callbacks too. No workload data service appears in this diagram.

| Configuration | Decision and consequence |
|---|---|
| ClusterName, SlurmctldHost | Stable cluster identity and resolvable controller. Explicit 6817/6818 match usual defaults. A second DNS record cannot replicate controller state. |
| StateSaveLocation | Dedicated persistent controller checkpoint directory instead of a generic spool. Protect job scripts and state. A worker cannot rebuild the queue. |
| SlurmdSpoolDir | Per-worker local transient state including launch artifacts. Never share between workers. Neither spool nor checkpoint is an accounting archive. |
| NodeName and topology | Short name doubles as address without NodeAddr. Declare the guest topology from slurmd -C. RealMemory in MiB is a conservative schedulable quantity. UNKNOWN awaits registration. A running service can report insufficient resources. |
| PartitionName | The cpu partition makes both hosts eligible. Default selects it when omitted, UP permits scheduling and MaxTime bounds grants. |
| select/cons_tres and CR_Core_Memory | Schedule cores and memory together. The explicit selection avoids relying on version defaults. Use explicit job memory. Allocation is distinct from kernel enforcement. |
| sched/backfill | Allows safe filling of gaps subject to scheduling constraints. No priority or accounting policy is implied. |
| proctrack/cgroup and task/affinity | Track descendants using worker cgroups and set CPU affinity. Use cgroup v2 with systemd and D-Bus. This configuration does not promise hard memory or device isolation. |

A Kubernetes node appearing Ready is a useful comparison for registration. Slurm also checks against declared capacity, grants an allocation and accepts subsequent steps within it. Unlike an independently relaunched replica, a failed rank may invalidate the whole computation. Unlike Mesos resource offers, the controller makes the placement decision here.

## Activation rules

| Change | Action and evidence |
|---|---|
| Partition time policy or a shipped comment | Distribute static files first. Run `scontrol reconfigure` and read effective policy or cache. A reconfiguration can replace processes. A PID change alone proves little. |
| Unit drop-in or daemon arguments | Reload systemd metadata, restart the affected service when safe and inspect its actual command line. |
| Enable configless serving | Restart the controller. On 24.11 explicitly reconfigure to refresh connected workers after subsequent edits. Avoid the newer reconfig_on_restart option. |
| New package, plugin library or key | Plan a maintenance boundary. Drain affected work, coordinate trust changes, restart consumers and test fresh credentials and jobs. |
| State path, cluster identity or selection model | Treat as a migration. Check the installed manual, back up consistent state, plan restoration and test on a clone. Never clear state as a generic repair. |

Use SlurmctldHost in place of historical ControlMachine examples. Avoid legacy select/cons_res and cgroup v1 recipes. Consult the installed release before using any newer option.
