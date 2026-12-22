# Slurm 01 — Architecture and HPC Fundamentals

**Competency [01](../../competency-matrix.md) · 30-minute orientation.** Practical architecture evidence is deliberately collected during the first real cluster deployment (02) and workload lifecycle (04), not through infrastructure simulations. This module is not a standalone practical pass.

## Entry and route

Reuse healthy isolated lab guests: a controller, submission host and two compute VMs. Confirm the [readiness checklist](../../prerequisites.md). If guests already exist, do not repeat provisioning or generic Linux/network testing.

| Minutes | Work | Outcome |
|---:|---|---|
| 20 | [Architecture reference](01-theory.md), discussed interactively | Distinguish workload shapes, job/allocation/step/task, launch client and state owners. Make a few predictions to revisit with real jobs. |
| 10 | [Readiness and optional provisioning](02-guided-lab.md) | Confirm an isolated, healthy starting environment or identify a specific blocker. |

Use the detailed theory as a reference, not a mandatory lecture or a sequence of repetitive quizzes. No GPU, BCM, shared storage, database or installed Slurm is required for entry.

## Handoff and progression

Move to 02 as soon as the baseline is ready. Carry forward the [live architecture assignment](03-assignment.md), [Slurm incident](04-troubleshooting.md) and [assessment](05-assessment.md). The next operational module must deploy actual Slurm before assessing these scenarios. By the end of 04, require independent practical evidence and at least 80% on the architecture theory assessment. A readiness handoff is not a pass and no generic TCP probe earns Slurm credit.

Keep actual inventory, configuration values, evidence and learner records private. The [optional PVE scaffold](infra/) remains available for a learner without guests.

**Review status** — architecture reference previously source-reviewed against Slurm 26.11.1; revised delivery and gates are curriculum design only. Live deployment and exercises remain to be validated on the selected build. See [sources and test scope](references.md).
