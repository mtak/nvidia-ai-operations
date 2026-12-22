# Source map and verification boundaries

Reviewed 22 December 2026. Use installed manuals and APT metadata for the exact build. Rolling SchedMD pages can describe later features.

| Claim | Primary reference and section |
|---|---|
| Upstream comparison | [SchedMD 26.11.1](https://github.com/SchedMD/slurm/releases/tag/slurm-26-11-1-1), release tag slurm-26-11-1-1, commit prefix f7bde5e. [Admin guide](https://slurm.schedmd.com/quickstart_admin.html), Installing Prerequisites, Building Debian Packages and Installing Packages. |
| Debian deployment | Trixie package and dependency listings for [slurmctld](https://packages.debian.org/trixie/slurmctld), [slurmd](https://packages.debian.org/trixie/slurmd), [slurm-client](https://packages.debian.org/trixie/slurm-client) showed 24.11.5-4. [MUNGE](https://packages.debian.org/trixie/munge) showed 0.5.16-1.1~deb13u1. Check [security status](https://security-tracker.debian.org/tracker/source-package/slurm-wlm) again before use. |
| Plugin split | [Debian amd64 basic plugins](https://packages.debian.org/trixie/amd64/slurm-wlm-basic-plugins/filelist), auth_munge, cred_munge, select_cons_tres, proctrack_cgroup, cgroup_v2 and task_affinity. Check other architectures separately. |
| Trust | [Authentication](https://slurm.schedmd.com/authentication.html), MUNGE and Slurm single-key setup. [unmunge](https://manpages.debian.org/trixie/munge/unmunge.1.en.html), description and exit status. |
| Configuration | [Trixie slurm.conf](https://manpages.debian.org/trixie/slurm-client/slurm.conf.5.en.html), entries named in the sample and Node and Partition Configuration. [scontrol](https://manpages.debian.org/trixie/slurm-client/scontrol.1.en.html), reconfigure and show. |
| Worker bootstrap | [Trixie slurmd](https://manpages.debian.org/trixie/slurmd/slurmd.8.en.html), -C, --systemd and --conf-server. [Configless](https://slurm.schedmd.com/configless_slurm.html), setup, cache and order of precedence. Reconfig_on_restart starts in 25.11. |
| Tracking | [cgroup v2](https://slurm.schedmd.com/cgroup_v2.html), systemd interaction. [Trixie cgroup.conf](https://manpages.debian.org/trixie/slurm-client/cgroup.conf.5.en.html), CgroupPlugin. |

## Validation record

- **Documented** — release, archive examples, package split, configuration semantics and upstream packaging sequence. Build dependencies are resolved from the actual release control file. No claim of a complete optional feature set.
- **Offline** — Bash syntax and ShellCheck for standalone scripts, Ansible Core syntax and host selection against the fictional 01 inventory, local link and configuration consistency checks. A shell fixture accepted two distinct expected host/UID pairs and rejected duplicates, missing workers and a wrong UID. These checks do not parse the configuration with Slurm.
- **Pending** — verify source provenance, build dependencies and generated artifacts, actual package unit conditions, Debian configuration parsing, container sandbox compatibility, worker cgroups, topology, authentication, registration, workload results, configless refresh, repeat deployment and independent recovery on disposable guests. No live result or observed duration is claimed.
