# Slurm 01 — Architecture and HPC Fundamentals

**Competency [01](../../competency-matrix.md) · 120 minutes, including 85 practical.** Allow another 30–90 minutes for first-time template, DNS, access and provider preparation, plus unattended provisioning and any retest. This pilot adds 30 minutes to the original estimate to allow for independent evidence and incident review.

## Entry checkpoint

First lesson. Start with [prerequisites](../../prerequisites.md), an isolated PVE 9 network, a Debian 13 cloud-init template and the initial [capacity plan](../../lab-architecture.md). Reserve 12 vCPU, 12 GiB RAM and 80 GiB disk across ctl01, login01, cpu01 and cpu02. Use Terraform 1.5+ below 2.0, the supplied bpg/proxmox 0.84.0 example after site compatibility review, recent Ansible Core with the split filter, SSH, Git and Python 3. No GPU, BCM, shared storage, database or installed Slurm is required.

The [scaffold](infra/) provides Terraform, example inputs and inventory, and an Ansible readiness check. Arrange an isolated disposable copy for a private instructor fault if available. A staged incident can be rehearsed without one. Leave the VM diagnosis gate open until demonstrated.

## Route and outcomes

| Minutes | Work | Evidence of competence |
|---:|---|---|
| 20 | [Architecture](01-theory.md) | Calculate placement and process counts, explain state ownership and contrast two familiar scheduling models. |
| 50 | [Guided lab](02-guided-lab.md) | Provision four guests, verify 16 lookups and a clean plan, demonstrate a callback failure and recovery. |
| 20 | [Independent change](03-assignment.md) | Trace submission and remote launch, then defend the changed endpoint matrix using two workers. |
| 15 | [Incident](04-troubleshooting.md) | Isolate one broken prerequisite despite working SSH and demonstrate a safe regression check. |
| 15 | [Assessment](05-assessment.md) | Earn at least 80% and satisfy every practical gate. |

## Exit checkpoint

Keep the healthy guests, private Terraform directory and lock, inventory, preflight runbook and annotated communication diagram. Record unresolved gaps privately. The next lesson assumes reproducible guests and independently verified prerequisites. Package builds, authentication, node registration and live job validation remain pending.

**Review status** — source-reviewed against Slurm 26.11.1 with limited offline checks. No provider-backed deployment, guest execution or live Slurm validation. See [sources and test scope](references.md).
