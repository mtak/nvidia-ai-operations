# Slurm administration course brief

Part of the [NVIDIA AI Operations learning plan](nvidia-ai-operations.md).

## Outcome

Build, operate and recover a multi-node Slurm cluster independently. Explain why a job is pending, where it ran, which resources it used and how to prove a fix worked. Assume strong Linux, networking, automation and distributed systems skills. Introduce HPC concepts from first principles, using comparisons with Mesos and Kubernetes where useful.

## Lab and pacing

Plan 34 hours 30 minutes with approximately 71% hands-on work. Use isolated Debian or Ubuntu VMs on Proxmox with a controller, accounting service and three compute nodes. Start with CPU-only workloads and no dependency on NVIDIA Base Command Manager. Use Ansible with either the Terraform scaffold or a documented manual guest lifecycle. Keep hardware-dependent validation separate from simulations.

## Proposed sequence

| Topic | Practical evidence |
|---|---|
| Architecture and deployment | Trace a request through the daemons, configure identity and MUNGE, register nodes and run a test job. |
| Node operations | Drain a node, perform maintenance and return it to service without interrupting running work. |
| Job lifecycle | Compare `sbatch`, `salloc` and `srun`. Trace job steps, output, exit codes and cancellation. |
| Scheduling | Create partitions and reservations. Reproduce a pending job and explain priority and backfill decisions. |
| Accounting and policy | Configure MariaDB and SlurmDBD. Verify usage, associations, fair-share, QoS limits and preemption with competing jobs. |
| Resource isolation | Test CPU affinity, NUMA placement and memory enforcement with cgroups. |
| HPC and GPU workloads | Run a multi-node MPI job and a container workload. Model GRES and TRES allocation. Reserve GPU isolation and performance checks for real hardware. |
| Reliability | Monitor queue and node health, test controller failover, restore state and demonstrate a repeatable rebuild. |

## Teaching and assessment

For each module, provide objectives, time estimate, version-matched [SchedMD documentation](https://slurm.schedmd.com/), a guided lab, an independent assignment, a fault to diagnose and explicit pass criteria. Review commands, logs and reasoning before presenting a solution. Track completion, evidence, remaining gaps and retest results.

Finish with a broken-cluster practical exam. Supply symptoms without revealing the faults. Require the learner to diagnose root causes, restore service, demonstrate correct scheduling and accounting with fresh jobs, and document prevention. Retest any failed competency on a different scenario.

Publish reusable automation, sanitized examples and troubleshooting runbooks. Keep private logs, credentials and learner records out of Git.
