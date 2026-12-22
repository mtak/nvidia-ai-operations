# Competency matrix

Use these as acceptance tests for the [syllabus](syllabus.md). Each row requires an independent demonstration and an explanation of the observed mechanism. Record each subskill separately if results differ.

| ID | Independent test | Evidence required to pass |
|---|---|---|
| 01 | During 02 and 04, independently trace real batch and interactive jobs and diagnose a Slurm-specific fault on an SSH-reachable worker. | Correlate job/step IDs, actual process placement, task/CPU counts, I/O destinations, listener/connection direction and controller/worker state. Show fault, discriminating test, minimal fix and successful fresh job. Explain state ownership and limitations. Close all [01 gates](modules/01-architecture/05-assessment.md) before 05. |
| 02 | Deploy and independently replace one worker from a clean image (rebuild guest configuration, not necessarily hypervisor provisioning). | Cross-node authentication, registration, a job spanning both workers and an unchanged second Ansible run. Explain package and plugin compatibility, static/configless and authentication choices. |
| 03 | Maintain a busy node and resolve a registration discrepancy. | Existing work completes, new work avoids the drained node and a new constrained job succeeds after repair. |
| 04 | Compare sbatch, salloc and srun. Trace a failed step, cancellation and dependency. | Correlate job and step IDs, output and exit status. Demonstrate MPI ranks on two hosts. |
| 05 | Predict a pending reason and vary one resource or time constraint. | Explain idle capacity, show backfill without delaying the protected job and verify a reservation boundary. |
| 06 | Interrupt accounting briefly and reconcile jobs after recovery. | Match submitted IDs to historical records. Separate allocated CPU time from consumed CPU time by account. |
| 07 | Compete three accounts under normal and emergency QoS. | Explain priority factors and effective limits, demonstrate borrowing, a blocked request and the intended preemption outcome. |
| 08 | Diagnose low CPU use and trigger a bounded memory violation. | Compare requested CPUs with kernel masks, explain placement and show neighbouring work survives. Identify virtual NUMA limits. |
| 09 | Exhaust a synthetic resource and correct an inconsistent count. | Demonstrate pending, release and TRES reporting. Explain discovery, binding and checks still requiring GPUs. |
| 10 | Attempt tenant crossover and compute access with and without an allocation. | Demonstrate denial and authorized access, inspect process containment and explain shared filesystem permissions. |
| 11 | Investigate a queue delay using telemetry. | Correlate controller diagnostics with logs and metrics, test alert firing and recovery, identify an actionable cause. |
| 12 | Fail the controller, restore state and accounting independently on a clone and rehearse a supported upgrade. | Track running and pending IDs, measure downtime and data loss, verify restored records, rebuild a worker and justify rollback boundaries. |
| 13 | Run a containerized CPU collective across two nodes. | Show distinct hosts and ranks, correct reduction and diagnosis of a rendezvous fault. Explain Slurm vs Kubernetes placement and Slinky ownership. |
| 14 | Recover an unfamiliar cluster under time pressure. | Meet the examination rubric, verify fresh jobs, document root causes and prove fixes persist. |

## Certification boundary

This course targets Slurm administration in the [program brief](../../briefs/nvidia-ai-operations.md). Modules 10–13 also cover parts of storage, architecture and workload diagnosis. Track these separate follow-ups privately.

| Gap | Evidence needed before claiming practical coverage |
|---|---|
| BCM | Add a managed node, diagnose a Slurm fault through BCM and verify the change survives reconciliation. |
| Kubernetes | Deploy and diagnose a real workload. Assess Slinky deployment separately from architecture discussion. |
| GPU | Verify discovery, device isolation between jobs and hardware telemetry on physical devices. |
| Fabric | Measure real collective performance and isolate a transport bottleneck on suitable hardware. |

A synthetic resource result only establishes scheduler behaviour. The course alone cannot establish NCP-AIO readiness.
