# Slurm administration syllabus

For experienced Linux and platform engineers new to HPC. The goal is to explain scheduling decisions, operate a shared cluster and recover service independently. Prioritize administration over submission syntax.

**34 hours 30 minutes including 24 hours 40 minutes of practical work (71%).** Minutes include review and assessment. Allow extra time for host preparation, unattended builds, remediation and portfolio polish. Follow the rows in order. Each ID maps to an [assessment](competency-matrix.md).

| ID | Topic and scope | Total min | Lab min | Handoff |
|---|---|---:|---:|---|
| [01](modules/01-architecture/README.md) | Architecture, RPC paths, state ownership, Mesos and Kubernetes comparisons | 120 | 85 | Four guests, inventory and communication diagram |
| [02](modules/02-installation/README.md) | Debian deployment, MUNGE, two launch paths, configless, native auth review and separate upstream build | 360 | 300 | Static Ansible cluster, independent worker replacement and incident evidence |
| [03](modules/03-node-management/README.md) | Registration, topology, partition overlap, features, weights, drain and health checks | 240 | 180 | Third worker and maintenance runbook |
| 04 | Allocations, steps, arrays, dependencies, signals, requeue, MPI and PMIx | 90 | 60 | Reusable workloads and process trace |
| 05 | Main scheduler, backfill, consumable TRES, fragmentation, reservations and time limits | 120 | 75 | Before/after scheduling experiment |
| 06 | MariaDB, SlurmDBD, associations, enforcement, reporting, buffering and retention | 120 | 75 | Accounting service and usage report |
| 07 | Multifactor priority, Fair Tree, decay, billing, QoS limits and preemption | 150 | 90 | Three-tenant policy and contention tests |
| 08 | cgroup v2, process tracking, affinity, SMT, NUMA, OOM and efficiency | 120 | 75 | Isolation tests and placement measurements |
| 09 | GRES, TRES, GPU types, discovery, binding, MIG and MPS | 120 | 75 | Synthetic resource tests and GPU validation plan |
| 10 | Identity, NFS, scratch, PAM adoption, hooks, privilege and API trust boundaries | 120 | 75 | Tenant access tests and storage runbook |
| 11 | Scheduler cycles, RPCs, logs, Prometheus, Grafana and alerts | 120 | 90 | Dashboard, alert test and incident timeline |
| 12 | Backup controller, shared state, database recovery, upgrades and rollback limits | 150 | 90 | Failover evidence and timed recovery runbook |
| 13 | Distributed PyTorch, containers, rendezvous, NCCL concepts, BCM and Slinky | 60 | 30 | Two-rank CPU collective and platform decision |
| 14 | Unfamiliar broken-cluster examination | 180 | 180 | Verified recovery and prevention report |

## Delivery decisions

Module 01 includes [PVE 9 scaffolding](modules/01-architecture/infra/) and allows 30 extra minutes for independent verification and diagnosis compared with the initial pilot estimate. Module 02 adds four hours for live traces, configuration experiments, automation and independent recovery. Use the supplied isolated builder script. Module 03 adds two hours for controlled registration failure, maintenance and independent recovery. Supply prepared recovery fixtures for 12 and a pinned CPU container for 13. If these are unavailable, budget preparation separately. Module 13 combines container execution and distributed training in one exercise. Extend it if troubleshooting needs more time.

## Practical examination

Use an isolated clone with a different inventory, tenant policy and original faults. Provide symptoms, service constraints and access only. Allow documentation. Keep examiner setup private.

| Activity | Minutes | Points |
|---|---:|---:|
| Triage and protect active work | 20 | 10 |
| Recover cluster services | 55 | 30 |
| Diagnose scheduling and accounting | 40 | 20 |
| Correct policy and isolation | 30 | 15 |
| Automate permanent remediation | 20 | 15 |
| Report evidence and prevention | 15 | 10 |

Pass at 70/100 with fresh scheduling and accounting evidence. Target 85. Avoidable data loss, unauthorized access or bypassing controls to mask faults requires a retest. A wholesale rebuild cannot substitute for diagnosis.

## Further practice

Prioritize scheduler scaling, REST automation, container runtimes and a live Slinky deployment on CPU infrastructure. Reserve BCM provisioning, GPU discovery and enforcement, DCGM, NCCL and RDMA performance for suitable environments.
