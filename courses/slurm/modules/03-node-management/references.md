# Source map and validation record

Reviewed 23 December 2026 against SchedMD manuals packaged for Debian 13 and rolling upstream documentation. Target the installed 24.11.5 series. Archive revisions can differ from the lab's reported 24.11.5-1.

| Question | Manual and section |
|---|---|
| What does the worker discover? | [slurmd(8)](https://manpages.debian.org/trixie/slurmd/slurmd.8.en.html) option -C. [slurm.conf(5)](https://manpages.debian.org/trixie/slurm-client/slurm.conf.5.en.html) Node Configuration, RealMemory, CPUs, Feature, Weight and SlurmdParameters. |
| Who controls admission? | Same configuration manual, Partition Configuration, State, MaxTime, ReturnToService, HealthCheckProgram, HealthCheckInterval and HealthCheckNodeState. |
| Which flags matter? | [sinfo(1)](https://manpages.debian.org/trixie/slurm-client/sinfo.1.en.html) Node State Codes. [scontrol(1)](https://manpages.debian.org/trixie/slurm-client/scontrol.1.en.html) update NodeName, State, Weight, PartitionName and reconfigure. |
| How are candidates filtered? | [srun(1)](https://manpages.debian.org/trixie/slurm-client/srun.1.en.html) constraint, exclusive, immediate and memory. Compound constraints here apply to new allocations. |
| What differs upstream? | Rolling [slurm.conf](https://slurm.schedmd.com/slurm.conf.html) describes HealthCheckTimeout. The 24.11 manual gives a 60-second kill limit. Rolling [scontrol](https://slurm.schedmd.com/scontrol.html) includes individual TRES drain semantics. Use whole-node actions here. |
| Which packages and units? | [02 package sources](../02-installation/references.md) and [Debian worker](https://packages.debian.org/trixie/slurmd). Inspect installed units and overrides rather than assuming an upstream build layout. |

Before live use compare local man pages, dpkg-query output, slurmd -V, scontrol version, systemctl cat slurmd on workers and systemctl cat slurmctld on the controller. Check service users, ExecStart, environment, paths and journal destination. Confirm the login host has the client and basic plugins. Check any site modifications to registration validation or job defaults.

Offline checks cover syntax, role resolution, simulated script branches, configuration consistency, course totals and local links. No Slurm binary, target package execution, guest changes or live scheduler tests in the authoring environment. Verify actual package availability, parser behavior, restart ordering, state combinations, check timing and placement on the isolated guests before marking any procedure lab-tested.
