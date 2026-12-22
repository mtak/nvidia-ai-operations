# Proxmox lab architecture

Use one isolated lab network and fictional examples under `slurm.example.test`. Keep actual addressing, inventory and Terraform state outside Git. Reuse existing healthy guests. Full VMs are preferred for workers, particularly cgroup, topology and failure exercises; controller/login containers are acceptable if the required services, persistent state and network behavior work. If using Terraform, it owns VM lifecycle and cloud-init bootstrap. Ansible owns repeatable Slurm guest configuration, package distribution, services and validation. Container clock readiness is checked at the host boundary; do not treat shared-kernel observations as independent VM or hardware tests.

| Introduced | Hosts | vCPU each | RAM GiB each | Disk GiB each | Role |
|---|---|---:|---:|---:|---|
| 01 | ctl01 | 2 | 2 | 16 | Primary slurmctld from 02 |
| 01 | login01 | 2 | 2 | 16 | Submission and client tools |
| 01 | cpu01, cpu02 | 4 | 4 | 24 | slurmd and per-step slurmstepd |
| 03 | cpu03 | 4 | 4 | 24 | Heterogeneous scheduling cases |
| 06 | db01 | 2 | 3 | 24 | SlurmDBD and local MariaDB |
| 10 | storage01 | 2 | 2 | 40 | NFSv4 and optional lightweight monitoring |
| 12 | ctl02 | 2 | 2 | 16 | Backup slurmctld |

Suggested sizing starts at 12 vCPU, 12 GiB RAM and 80 GiB disk; smaller controller/login guests may be used if service capacity is adequate. The full suggested allocation is 22 vCPU, 23 GiB RAM and 184 GiB disk. Reserve additional space for snapshots, build artifacts and recovery clones. Stage clones sequentially if capacity is tight.

```mermaid
flowchart TD
    L[Login client] -->|Submit or allocate| C[Active controller]
    C -->|Dispatch| W[Compute daemons]
    L <-->|Interactive step traffic| W
    W --> S[Step processes]
    C --> D[SlurmDBD]
    D --> M[MariaDB]
    C --- F[Shared controller state]
    B[Backup controller] --- F
    W --- N[Shared workload files]
    L --- N
```

The diagram shows logical roles. Either controller can become active. Workload files and controller state use separate exports on one server.

| Path | Design and verification |
|---|---|
| Admin to lab | Scope SSH and provisioning access to the disposable hosts. Test console recovery before PAM changes. |
| All hosts | Verify consistent host resolution, synchronized clocks and numeric identities. Restrict package access to required sources. |
| Clients, workers and controllers | Plan for controller RPCs, worker dispatch, registration, peer traffic and step callbacks. Derive firewall rules from the pinned configuration, including interactive ports. Validate both batch and interactive jobs. |
| Controllers and accounting clients to db01 | Allow required SlurmDBD access. Keep database access local. Test reporting and recovery after interruption. |
| Storage | Mount shared workload paths on login and workers. Limit controller state to controllers. Verify mount availability before starting services. |

## Staging and failure boundaries

- Before 10, distribute binaries and test inputs to identical local paths with Ansible. Retrieve output from the execution host. Use ephemeral step output for early diagnosis before historical accounting exists.
- In 10 add shared workloads. Keep worker spool and scratch local. In 11 limit metrics retention or use a separate monitoring service.
- In 12 preserve a verified state backup before moving controller state. Test failover separately from restoring a database backup. Run upgrade and restoration drills on an isolated copy with no route to live lab services.
- One physical host and one storage server remain shared failure domains. Virtual NUMA and oversubscribed CPU measurements establish placement behaviour only. Hardware validation remains separate.
