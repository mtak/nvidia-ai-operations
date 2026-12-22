# Readiness checklist

Assume Linux administration, SSH, networking and infrastructure automation experience. No previous Slurm, GPU, BCM or Kubernetes installation is required.

## Equivalent manual path

The scaffold below uses four VMs. For a manually managed lab accept a private image and drift record, console access and the same inventory groups. System containers may host controller and submission services. Keep compute on VMs. Check shared host time for containers. Apply provider, cloud-init and Terraform checks only when relevant. Retain open operational gates for independent verification in 02.

## Before Module 01

- [ ] Reserve the initial four guests in the [capacity plan](lab-architecture.md) and a disposable network. Confirm console access and a deletion boundary for lab resources.
- [ ] Prepare a Debian 13 cloud-init image, SSH public key and a scoped Proxmox API identity. Store authentication material and state privately.
- [ ] On the management workstation check Git, Terraform, Ansible, Python and SSH. Record versions privately. Select and lock a Terraform provider compatible with the installed Proxmox API before applying changes.
- [ ] Identify DNS, time and package services. Plan consistent user and group IDs. No public inbound services are required.
- [ ] Instructor supplies reviewed VM scaffolding and an example inventory before the timed lab. Inspect the Terraform plan for unexpected replacements or unrelated resources.

## Exit checks for 01

Run these read-only checks on each guest through the private inventory. Keep raw results local.

```sh
hostname -f
getent hosts ctl01 login01 cpu01 cpu02
timedatectl show -p NTPSynchronized
lscpu
free -h
df -h /
stat -fc %T /sys/fs/cgroup
```

Confirm distinct names, consistent addresses, synchronized clocks, expected guest topology, usable disk and cgroup2fs. If a separate time daemon is used, verify synchronization with its own status tool. Check Ansible connectivity to every guest and verify a second Terraform plan reports no drift.

## Before dependent modules

- **02** — Start on Debian 13 with matching archive packages. Reserve upstream 26.11.1 for a separate disposable builder. Recheck release advisories and [version guidance](references.md) before building. Prepare an isolated package build environment, MUNGE, a shared private authentication key and consistent service identities. Record a manifest of package versions, hashes and plugins.
- **04** — Verify the MPI implementation and available Slurm launch plugins together. Stage matching binaries on every worker.
- **06–09** — Prepare test identities, disposable accounting data, cgroup v2 and bounded resource stressors. Use synthetic resource names that clearly identify simulation.
- **10–12** — Reserve storage, a backup destination outside the guests being restored, monitoring capacity and an isolated restore network. Prepare a supported source and target release pair.
- **13** — Stage a tested CPU-only PyTorch image and compatible container runtime on two workers. Verify rendezvous connectivity before the timed exercise.
- **14** — Prepare a separate disposable cluster with private examiner fixtures and an independent verification workload.
