# Readiness checklist

Assume Linux administration, SSH, networking and infrastructure automation experience. No previous Slurm, GPU, BCM or Kubernetes installation is required.

## Before live deployment (01 orientation / 02 entry)

Confirm once, using existing evidence where available:

- An isolated disposable lab with a controller, login host and two compute VMs; sufficient resources and console/recovery access. See the [capacity plan](lab-architecture.md).
- Working private inventory, SSH/Ansible, Python, privilege escalation, distinct host identities, consistent numeric users/groups and hostname-to-address resolution from each peer.
- Synchronized clocks, usable persistent storage, suitable CPU/memory topology and unified cgroups on compute VMs. For containers validate host time and relevant service support.
- Accessible approved package sources and required peer paths. No public inbound services are required.
- Local secret storage and a safe boundary for private state and fault experiments.

Use targeted read-only checks only if evidence is missing or a dependency is suspect. Do not rebuild a healthy lab or repeat generic socket tests. Terraform, a cloud-init template and scoped Proxmox API identity are required only if choosing [optional provisioning](modules/01-architecture/02-guided-lab.md). Verify the plan and drift only for resources managed by Terraform.

## Before dependent modules

- **02** — Agree a supported, uniform Slurm build using [version guidance](references.md); upstream 26.11.1 is the reference baseline, not a requirement to build from source before first jobs. Recheck advisories and required plugins for the chosen build. Prepare MUNGE, a shared private authentication key, consistent service identities and a package/plugin manifest. If choosing upstream, prepare an isolated build environment.
- **04** — Verify the MPI implementation and available Slurm launch plugins together. Stage matching binaries on every worker.
- **06–09** — Prepare test identities, disposable accounting data, cgroup v2 and bounded resource stressors. Use synthetic resource names that clearly identify simulation.
- **10–12** — Reserve storage, a backup destination outside the guests being restored, monitoring capacity and an isolated restore network. Prepare a supported source and target release pair.
- **13** — Stage a tested CPU-only PyTorch image and compatible container runtime on two workers. Verify rendezvous connectivity before the timed exercise.
- **14** — Prepare a separate disposable cluster with private examiner fixtures and an independent verification workload.
