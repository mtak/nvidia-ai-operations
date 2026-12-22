# Slurm administration syllabus

For experienced Linux and platform engineers new to HPC. The goal is to explain scheduling decisions, operate a shared cluster and recover service independently. Prioritize administration over submission syntax.

**28 hours 30 minutes including 19 hours 35 minutes of practical work (69%).** Minutes include review and assessment. Allow extra time for host preparation, unattended builds, remediation and portfolio polish. Follow the rows in order. Each ID maps to an [assessment](competency-matrix.md).

| ID | Topic and scope | Total min | Lab min | Handoff |
|---|---|---:|---:|---|
| [01](modules/01-architecture/README.md) | Brief orientation: HPC placement, jobs/steps/tasks, daemon ownership and RPC paths | 30 | 0 | Existing healthy lab; live architecture gates scheduled in 02 and 04 |
| 02 | Deploy real Slurm: packages and plugins, MUNGE, native auth comparison, static vs configless, registration, first job and live RPC diagnosis | 180 | 145 | Working two-worker cluster, repeatable Ansible deployment, live architecture/diagnosis evidence |
| 03 | Registration, topology, partition overlap, features, weights, drain and health checks | 120 | 90 | Third worker and maintenance runbook |
| 04 | Allocations, steps, arrays, dependencies, signals, requeue, MPI and PMIx; live batch/interactive placement and I/O retest | 120 | 85 | Reusable workloads, process trace and closed competency 01 gates |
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

Treat 01 as orientation and 02 as the first operational module. The [live evidence plan](modules/01-architecture/03-assignment.md) and [incident](modules/01-architecture/04-troubleshooting.md) carry the architecture competencies forward; finish 01's [assessment](modules/01-architecture/05-assessment.md) by the end of 04. This is sequencing, not a waiver: the practical gates must pass and the theory score must reach 80%. Entry to 02–04 is allowed with 01 pending only to collect this evidence; do not progress to 05 with 01 unresolved.

Use a short readiness check on existing isolated guests. [PVE 9 scaffolding](modules/01-architecture/02-guided-lab.md) is optional for learners who need it. Provide a pinned, compatible package path and configuration automation for 02, prepared recovery fixtures for 12 and a pinned CPU container for 13. Budget unattended builds separately. Prefer a suitable packaged build for initial deployment when it supports the required features; evaluate upstream compatibility and upgrade practice explicitly rather than mixing versions or spending the first live session on a nonessential build. Extend 13 if troubleshooting needs more time.

Instructors should introduce the minimum theory needed for the next operation, inspect real output with the learner, and use changed live cases to test independence. Prefer operational evidence over exhaustive diagrams, matrices or generic infrastructure demonstrations.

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
