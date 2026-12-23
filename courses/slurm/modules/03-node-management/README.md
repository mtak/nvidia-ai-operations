# 03 · Node management, partitions and cluster health

**240 minutes including 180 practical** · [Competency 03](../../competency-matrix.md) · [Validation limits](references.md)

A worker answers SSH and runs slurmd. Can it accept this job? Build an answer from the guest hardware, registration, partition policy, remaining capacity and a real launch. Then take capacity away without losing an existing job.

Start from the [02 checkpoint](../02-installation/README.md). Require a healthy static Debian 13 / Slurm 24.11.5 cluster, ctl01, login01, cpu01 and cpu02, existing private inventory, realm key, matching package source, sudo, Ansible, console recovery and an isolated change window. Retain the controller checkpoint. No shared home, accounting or GPUs required. Verify identity, registration and actual remote task placement during expansion. Leave unrelated open 01/02 competencies ungraded.

## Prepare before study

Manually provision **cpu03** on PVE 9 from a clean Debian 13 VM image with one socket, two cores, one thread per core, fixed 4096 MiB RAM, 24 GiB disk and no ballooning. Match the existing workers' network and boot model with unique host identity, host keys and machine ID. Require mutual name resolution, synchronized time, SSH, Python and sudo. Take a powered-off recovery snapshot. The two-core shape excludes a three-core task while keeping the memory budget constant. A smaller memory VM would confound this comparison. Keep the existing guests.

| Route | Minutes | Hands-on | Outcome |
|---|---:|---:|---|
| [Read the model](01-theory.md) alongside [A–B](02-guided-lab.md#a-expand-once) | 60 | 45 | Admit a worker, distinguish invalid registration from poor reachability and repair it |
| [C–D](02-guided-lab.md#c-one-pool-two-queues) | 40 | 35 | Explain shared capacity and separate hard requirements from preference |
| [E–F](02-guided-lab.md#e-protect-a-running-job) and [runbook](runbook.md) | 50 | 40 | Prove non-disruption, automatic quarantine and controlled recovery |
| [Independent change](03-assignment.md) | 40 | 35 | Maintain a worker with overlapping obligations |
| [Unseen incident](04-troubleshooting.md) | 30 | 25 | Restore unavailable capacity |
| [Formal review](05-assessment.md) | 20 | 0 | Defend decisions with evidence |

The original two hours left no room for a second independent change and diagnosis after guided recovery. Guest provisioning and retests are extra. Guided study stands alone at 150 minutes. Finish with the [04 handoff](02-guided-lab.md#handoff) even if deferring assessment. Passing remains a separate decision.
