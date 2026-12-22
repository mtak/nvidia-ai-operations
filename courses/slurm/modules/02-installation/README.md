# Slurm 02 — Installation, authentication and configuration

**[Competencies 02 and open 01 gates](../../competency-matrix.md) · 360 minutes, 300 practical.** Plan two sessions plus unattended package builds, image preparation and retests. Source review and offline checks only. [Validation limits](references.md) apply to every exercise.

## Entry and route

Use the [01 handoff](../01-architecture/02-guided-lab.md) as a checklist of available evidence. A valid alternative to four VMs is two Debian 13 system containers (ctl01 and login01) with systemd and two Debian 13 compute VMs. Manual PVE 9 provisioning is supported. Preserve an independent clean worker image, console recovery and private inventory with the [existing groups](../01-architecture/infra/inventory.example.yml). Confirm SSH user, Python, sudo, package access and persistent controller storage. Container clocks depend on the host. Verify time there if needed. No shared home, accounting database, accelerators or BCM.

| Minutes | Checkpoint |
|---:|---|
| 25 | [Read the design](01-theory.md) alongside the configuration. Choose a package family and identify the trust boundary. |
| 55 | [Lab A–B](02-guided-lab.md) · Authenticate peers, bring up one worker and run the first task. |
| 45 | Lab C · Register the second worker and trace two launch paths. |
| 50 | Lab D–E · Reconfigure, break a client and compare static with controller-served configuration. |
| 45 | Lab F–G · Reconcile the cluster and audit a separate upstream build. |
| 70 | [Independent replacement](03-assignment.md) · Restore capacity while protecting work. |
| 35 | [Unseen incident](04-troubleshooting.md) · Diagnose and verify a durable fix. |
| 35 | [Assessment](05-assessment.md) · Defend the evidence and record gaps privately. |

Pause after C with both workers idle. At exit retain a static two-worker cluster, private realm key, pinned package record, repeatable automation, recovery image and a sanitized deployment decision. Remove temporary overrides, workload output and builder resources. The next lesson assumes schedulable workers and a working replacement procedure. No learner result is implied by publication.
