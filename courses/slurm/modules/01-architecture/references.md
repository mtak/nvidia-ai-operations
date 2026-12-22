# Source map and validation record

Reviewed 21 December 2026 against [course version guidance](../../references.md). The [SchedMD release list](https://github.com/SchedMD/slurm/releases/tag/slurm-26-11-1-1) identifies 26.11.1, tag `slurm-26-11-1-1`, commit prefix `f7bde5e`. Use the tagged files for reproducibility. The rendered guides can advance.

| Claim | Primary source and section |
|---|---|
| Scheduling, allocation and architecture | [Overview](https://slurm.schedmd.com/overview.html), Architecture and entities |
| Step grant, forwarding and local supervision | [Launch design](https://slurm.schedmd.com/job_launch.html), Step Allocation, Task Launch, Job Termination and Job Accounting Records · [tagged text](https://github.com/SchedMD/slurm/blob/slurm-26-11-1-1/doc/html/job_launch.shtml) |
| Listener direction and launch callbacks | [Network guide](https://slurm.schedmd.com/network.html), client commands and daemon communication · [tagged text](https://github.com/SchedMD/slurm/blob/slurm-26-11-1-1/doc/html/network.shtml) |
| Script transfer, output and resource request | [26.11.1 sbatch manual](https://github.com/SchedMD/slurm/blob/slurm-26-11-1-1/doc/man/man1/sbatch.1), Description and Options |
| Node aliases, checkpoint directory, spool, fan-out and client sockets | [26.11.1 slurm.conf manual](https://github.com/SchedMD/slurm/blob/slurm-26-11-1-1/doc/man/man5/slurm.conf.5), Node Configuration and entries named in the theory tables · [rendered reference](https://slurm.schedmd.com/slurm.conf.html) |
| Optional step delegation | Same manual, SlurmctldParameters → enable_stepmgr and PrologFlags. The trace assumes delegation is off. |
| PVE compatibility and clone assumptions | [Provider 0.84.0 compatibility and known issues](https://github.com/bpg/terraform-provider-proxmox/blob/v0.84.0/README.md), [authentication](https://github.com/bpg/terraform-provider-proxmox/blob/v0.84.0/docs/index.md) and [VM resource](https://github.com/bpg/terraform-provider-proxmox/blob/v0.84.0/docs/resources/virtual_environment_vm.md), clone, disk, initialization and network_device |

## What remains environment dependent

The role names, DNS suffix and storage layout are lab choices. The optional PVE scaffold retains its earlier offline review status; generic callback simulations are no longer part of the assessed course. Live architecture gates are now scheduled in 02 and 04; their implementation and version-specific validation remain pending. Debian 13 supplies the guest environment. Its archive package candidate depends on configured repositories and metadata. Record `apt-cache policy slurm-wlm` locally. Treat upstream manuals separately from Debian unit files, compiled paths and plugin packaging. Confirm actual versions, installed manuals, build options, effective configuration and listeners before any later live trace. The release notes list fixes to step launch and I/O. Do not infer the same behavior on older builds.

Terraform 1.16.1 passed formatting. A provider-free extraction of the input validation, locals and inventory output generated the expected four-host inventory and rejected an overlapping template ID. Ansible Core 2.21.4 parsed the example and generated inventories and syntax-checked the playbook. The original Bash and embedded Python examples received syntax checks only; the socket exercise has since been removed from the course. Registry access and socket creation were unavailable during the original review. Full provider validation, PVE API permissions, clone behavior, cloud-init, connectivity, drift, fault remediation and Slurm execution require lab verification. No timing measurements or learner results are claimed.
