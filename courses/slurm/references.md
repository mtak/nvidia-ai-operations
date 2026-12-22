# Source and version guide

Planning baseline, 22 December 2026. [Module 02](modules/02-installation/references.md) uses Debian packages for running services. Record the deployed revision at each handoff and reconcile release-specific features before later labs. Recheck the selected release before each lab. Online manuals can advance beyond the pinned build. Verify defaults and flags in the installed manual pages and matching source distribution. Record the source section, release, verification date and lab result in each lesson.

| Build | Planning series | Source |
|---|---|---|
| Primary upstream target | 26.11.1 | [SchedMD releases](https://github.com/SchedMD/slurm/releases) |
| Upgrade rehearsal candidate | 26.05.x | [Compatibility and upgrade order](https://slurm.schedmd.com/upgrades.html) |
| Debian 13 archive | 24.11.5 series | [Debian packages](https://packages.debian.org/trixie/slurm-wlm) |
| Ubuntu 26.04 archive | 25.11.2 series | [Ubuntu packages](https://packages.ubuntu.com/resolute/slurm-wlm) |

Check local candidates with `apt-cache policy slurm-wlm`. Compare installed packages and daemon versions across hosts. Keep distribution and upstream experiments in separate images. Confirm build options before depending on optional plugins.

## Reading by module

- 01–03 — [Administrator guide](https://slurm.schedmd.com/quickstart_admin.html), [authentication](https://slurm.schedmd.com/authentication.html), [configuration](https://slurm.schedmd.com/slurm.conf.html).
- 04–05 — [Task launch](https://slurm.schedmd.com/srun.html), [MPI](https://slurm.schedmd.com/mpi_guide.html), [scheduling](https://slurm.schedmd.com/sched_config.html).
- 06–07 — [Accounting](https://slurm.schedmd.com/accounting.html), [priority](https://slurm.schedmd.com/priority_multifactor.html), [QoS](https://slurm.schedmd.com/qos.html), [preemption](https://slurm.schedmd.com/preempt.html).
- 08–10 — [cgroup v2](https://slurm.schedmd.com/cgroup_v2.html), [GRES](https://slurm.schedmd.com/gres.html), [PAM adoption](https://slurm.schedmd.com/pam_slurm_adopt.html).
- 11–12 and 14 — [Diagnostics](https://slurm.schedmd.com/sdiag.html), [troubleshooting](https://slurm.schedmd.com/troubleshoot.html), [upgrades](https://slurm.schedmd.com/upgrades.html).
- 13 — [Containers](https://slurm.schedmd.com/containers.html), [PyTorch Distributed](https://docs.pytorch.org/docs/stable/distributed.html), [Slinky](https://slinky.schedmd.com/slurm-operator/main/index.html).
