# From an empty realm to a repeatable cluster

All procedures await guest testing. Use only disposable, isolated guests. Use Bash on the management machine. Commands with `ansible` run there. Guest blocks name their host and user. Keep terminal output private. Stop at the first discrepancy and verify recovery before continuing.

## A · Establish identity and trust

Copy this module into a new private work directory without spaces outside Git and enter it. Set `INV` to the absolute path of your own inventory. Use Ansible Core 2.16+ with SSH and become. Supply a remote user privately if missing. Check the graph against the [example](../01-architecture/infra/inventory.example.yml). Require exactly the four dedicated aliases and no unrelated targets. For manual provisioning keep an image and resource manifest in place of a Terraform plan.

```bash
umask 077
export INV="$HOME/private-lab/inventory.yml"
export M02_KEY="$PWD/realm.key"
ansible-inventory -i "$INV" --graph
lab() { ansible -i "$INV" "$1" -b -m ansible.builtin.shell -a "$2"; }
lab all 'apt-get update && apt-cache policy munge slurm-client slurmd slurmctld slurm-wlm-basic-plugins'
lab all 'systemd-detect-virt || true; systemctl is-system-running; getent passwd slurm labjob 640 2100; getent group slurm labjob 640 2100; true'
```

Require Debian 13, working systemd, matching trusted Slurm candidates and unused IDs on clean images. Review any degraded service. If IDs are occupied, choose two unused pairs and update [lab.yml](lab.yml) and the commands together. Never renumber existing principals. Verify APT origins and security advisories. Use an isolated package snapshot for repeatability. Update the example revision only after review. Do not mix backports or upstream packages.

Read the following guest operations before invoking them. This is manual configuration with parallel transport. No role owns it yet. The Debian installation may start MUNGE with independently generated keys. Replace these only in this fresh realm before enabling Slurm.

```bash
lab all 'set -e
groupadd --system -g 640 slurm
useradd --system -u 640 -g slurm -M -d /nonexistent -s /usr/sbin/nologin slurm
groupadd -g 2100 labjob
useradd -m -u 2100 -g labjob -s /bin/bash labjob
apt-get install -y munge slurm-client slurm-wlm-basic-plugins
id slurm; id labjob
dpkg-query -W munge "slurm*"'
```

These creation commands are one-shot. After partial failure compare each host before resuming. Verify the selected client and plugin versions. On management generate the realm key **once**, retain it securely for replacement and never send it through terminal output, Git or extra variables. If resuming, reuse the existing file. Disable diff, verbose logging and persistent callbacks.

```bash
( set -C; head -c 1024 /dev/urandom > "$M02_KEY" )
test "$(stat -c %s "$M02_KEY")" = 1024 || exit 1
ansible all -i "$INV" -b -m ansible.builtin.copy \
  -a "src=$M02_KEY dest=/etc/munge/munge.key owner=munge group=munge mode=0400"
lab all 'systemctl enable munge && systemctl restart munge && systemctl is-active munge'
```

On management use your existing SSH aliases or substitute verified SSH destinations. Each pipe transfers a fresh credential over SSH. No guest-to-guest admin keys are needed.

```bash
set -o pipefail
credential() { ssh "$1" sudo -n -u labjob munge -n | ssh "$2" unmunge; }
credential login01 ctl01
credential ctl01 cpu01
credential cpu01 login01
credential login01 cpu02
credential cpu02 ctl01
```

Expect Success, labjob and 2100 at each destination. Compare encode and decode times. Repeat a failing direction with a fresh local encode/decode at each end. Inspect `journalctl -u munge -b` and `namei -l /etc/munge/munge.key` as root. On containers check host time and guest-visible ownership before changing access. Never publish credentials or weaken key permissions. Restore the protected original across the realm if distribution failed. For total rollback before any jobs, discard only the new lab guests and retire the lab key.

## B · First task on one worker

Install just the role binaries. Before enabling them inspect package unit conditions, runtime paths and actual plugin files. On fresh guests mask the two absent service units temporarily to prevent premature starts. Check the available units and paths with `systemctl list-unit-files` and `ls -l /etc/systemd/system`. Confirm no existing local masks or unit overrides first. Unmask only masks created here, including after installation failure.

```bash
lab ctl01 'systemctl mask slurmctld && apt-get install -y slurmctld'
lab compute 'systemctl mask slurmd && apt-get install -y slurmd'
lab ctl01 'systemctl unmask slurmctld; systemctl cat slurmctld'
lab compute 'systemctl unmask slurmd; systemctl cat slurmd; slurmd -C'
lab compute 'stat -fc %T /sys/fs/cgroup; systemctl is-active dbus; dpkg -L slurm-wlm-basic-plugins | grep -E "(munge|cons_tres|affinity|cgroup).*so$"'
```

Expect unified cgroup2fs and topology matching [slurm.conf](slurm.conf). Compare sockets, cores, threads and memory on both workers. Edit the private copy if needed. Split the NodeName line for heterogeneous guests. Keep RealMemory below measured available physical capacity with OS headroom. Verify active package versions against lab.yml. Inspect the active configuration path in the units and `man slurm.conf`. Resolve any nonstandard SLURM_CONF or -f override before using the Debian path below.

```bash
distribute() {
  ansible -i "$INV" "$1" -b -m ansible.builtin.copy \
    -a "src=$PWD/slurm.conf dest=/etc/slurm/slurm.conf owner=root group=root mode=0644"
}
lab all 'install -d -m 0755 /etc/slurm'
distribute all
lab ctl01 'set -e; install -d -o slurm -g slurm -m 0700 /var/lib/slurm/checkpoint
systemctl enable --now slurmctld && scontrol ping && scontrol show partition cpu'
lab compute 'install -d -o root -g root -m 0755 /var/spool/slurm/worker'
lab cpu01 'systemctl enable --now slurmd && journalctl -u slurmd -b -n 20'
lab ctl01 'journalctl -u slurmctld -b -n 30; sinfo -Nel; scontrol show node cpu01'
```

Expect a responding controller and cpu01 IDLE with matching CPUTot, RealMemory, BootTime and SlurmdStartTime. cpu02 may be unknown or down. If a unit is skipped, inspect `systemctl show UNIT -p ConditionResult -p ExecStart -p User`. Inside LXC check unit sandbox failures and persistent path access from the service account. Preserve container restrictions. Use a VM fallback if the unit needs unavailable facilities. On workers compare registration logs to `slurmd -C` before changing declared capacity.

On **login01** as admin run the first workload as an ordinary user.

```bash
sudo -u labjob -H bash -c 'cd /tmp && srun -N1 -n1 -w cpu01 --immediate=20 --mem=128M -t 1 hostname -s'
```

Require cpu01 and exit zero. If pending, inspect `squeue` and `scontrol show job ID` promptly. A granted job with no output warrants inspecting the worker journal and return path. Cancel only your own bounded test if needed. To roll back startup, finish tests, disable and stop only the newly introduced worker services, then the controller. Preserve checkpoint data. For production use a maintenance window and a tested backup.

## C · Observe two launch paths

On management start the second worker. Check its first registration before any administrative state change.

```bash
lab cpu02 'systemctl enable --now slurmd; journalctl -u slurmd -b -n 25'
lab ctl01 'scontrol show node cpu02; sinfo -R; ss -ltnp | grep :6817'
```

Transfer **only** the two public workload files using the following loop.

```bash
lab submit 'install -d -m 0755 /opt/m02'
for file in verify.sh trace.sbatch; do
  ansible -i "$INV" submit -b -m ansible.builtin.copy \
    -a "src=$PWD/$file dest=/opt/m02/$file mode=0755"
done
```

If a previously absent worker remains DOWN, confirm identity, health, fresh registration and reason first. For a known resolved absence only, on ctl01 as root use `scontrol update NodeName=cpu02 State=RESUME` and verify IDLE without a nonresponding flag. Never auto-resume unexplained failures.

On **login01** enter `sudo -iu labjob`, then run the [smoke check](verify.sh) and [batch trace](trace.sbatch).

```bash
cd /tmp
bash /opt/m02/verify.sh
job=$(sbatch --parsable /opt/m02/trace.sbatch)
echo "$job"
scontrol show job "$job"
squeue --steps
```

While the first step sleeps, identify BatchHost, NodeList, StdOut and the step ID. On management sample the following twice. Use the actual batch host to read the output file with the printed numeric ID.

```bash
lab ctl01 'ls -la /var/lib/slurm/checkpoint; squeue; scontrol show step'
lab compute 'ps -eo user,pid,ppid,args --forest | grep -E "slurm|sleep|bash"
ls -la /var/spool/slurm/worker; ss -tnp; ss -ltnp'
lab submit 'ss -tnp; ss -ltnp'
```

Expect one batch shell, a local srun and one normal step supervisor per participating worker. Correlate PIDs with task output and the step ID. Process ancestry can change under systemd. The second step is brief. Confirm both hosts and the final sentinel in `/tmp/m02-ID.out` on BatchHost, then remove only that file. Compare spool contents after completion. Inspect `scontrol show job` before records expire. Do not infer success from queue disappearance.

Now on login01 as labjob from /tmp use an existing grant.

```bash
salloc -N2 -n2 --ntasks-per-node=1 --mem=128M -t 3
# Inside the granted shell
hostname -s
srun --label bash -c 'hostname -s; sleep 60'
exit
```

Confirm the shell stayed on login01. Repeat socket and process observations from management during sleep. Identify the listener that moved and separate control from I/O. If the shell moved, inspect site allocation defaults and mark the comparison unresolved. Verify the grant is gone after exit. For production, centralize job evidence and stage durable results explicitly.

## D · Separate the file on disk from running policy

Quiesce the lab and keep the management shell from A. Save a private good copy. Record the controller PID and effective partition limit before each change.

```bash
( set -C; cat slurm.conf > baseline.conf ) || exit 1
lab ctl01 'systemctl show slurmctld -p MainPID; scontrol show partition cpu'
sed -i 's/MaxTime=00:15:00/MaxTime=00:12:00/' slurm.conf
distribute all
lab all 'sha256sum /etc/slurm/slurm.conf'
lab ctl01 'scontrol show partition cpu; scontrol reconfigure && scontrol show partition cpu'
```

Expect equal hashes but the old effective limit until reconfiguration, then twelve minutes. Inspect the controller journal and current PID. Restore the original and verify fifteen minutes. If a reload fails, compare the effective partition with the file before assuming what survived.

```bash
cp baseline.conf slurm.conf
distribute all
lab ctl01 'scontrol reconfigure && scontrol show partition cpu'
```

On login01 as labjob deliberately break only a private client copy. This negative control does not touch running services.

```bash
(
  bad=$(mktemp) || exit 1
  trap 'rm -f "$bad"' EXIT
  cp /etc/slurm/slurm.conf "$bad"
  printf '\nM02InvalidOption=yes\n' >> "$bad"
  SLURM_CONF="$bad" sinfo
)
sinfo -N
```

Require a parser error followed by a healthy query. An unexpected success calls for checking which file was actually opened. Compare timestamps against controller logs. For shared infrastructure test candidate files on a disposable peer before staged rollout.

## E · Make one worker fetch its configuration

Only proceed with an empty queue, static baseline and working console. This experiment keeps login01 static. It removes one local copy while adding a startup dependency on controller reachability. Configless still needs matching packages, identities and authentication.

On management enable serving and restart the controller. Check both workers after recovery.

```bash
printf '\nSlurmctldParameters=enable_configless\n' >> slurm.conf
distribute all
lab ctl01 'systemctl restart slurmctld && scontrol ping && sinfo -N'
lab cpu02 'systemctl cat slurmd; systemctl show slurmd -p ExecStart -p Conditions; command -v slurmd'
```

On **cpu02 as root**, first verify the packaged binary is /usr/sbin/slurmd, the unit uses --systemd and no required site arguments or additional conditions would be lost. Adapt to the installed unit or stop here. Require unused backup and drop-in names. Clear the path condition only when the original checks exclusively for the local configuration. Omit that reset if absent. Check environment files for conflicting arguments.

```bash
systemctl stop slurmd
mv /etc/slurm/slurm.conf /etc/slurm/slurm.conf.m02
install -d -m 0755 /etc/systemd/system/slurmd.service.d
cat > /etc/systemd/system/slurmd.service.d/90-m02.conf <<'UNIT'
[Unit]
ConditionPathExists=
[Service]
ExecStart=
ExecStart=/usr/sbin/slurmd --systemd --conf-server ctl01:6817
UNIT
systemctl daemon-reload
systemctl start slurmd
journalctl -u slurmd -n 25
readlink -f /run/slurm/conf
ls -l /var/spool/slurm/worker/conf-cache
```

Expect fresh registration and a cached slurm.conf. Inspect the actual process arguments. Explicit --conf-server takes precedence over DNS discovery. A static client can still consult a stale local file. Cache presence alone cannot prove refresh.

On management ship a harmless marker only to static consumers and compare the cached copy before and after the reload. Allow for propagation.

```bash
printf '\n# m02-refresh\n' >> slurm.conf
distribute 'all:!cpu02'
lab cpu02 'tail /var/spool/slurm/worker/conf-cache/slurm.conf'
lab ctl01 'scontrol reconfigure'
lab cpu02 'tail /var/spool/slurm/worker/conf-cache/slurm.conf'
lab submit 'sudo -iu labjob bash /opt/m02/verify.sh'
```

If startup fails, discriminate unit conditions, authentication and configuration fetch from registration with both journals. Restore static mode even after a failed experiment. On cpu02 as root reverse only completed operations.

```bash
systemctl stop slurmd
rm -f /etc/systemd/system/slurmd.service.d/90-m02.conf
mv /etc/slurm/slurm.conf.m02 /etc/slurm/slurm.conf
systemctl daemon-reload
```

On management restore the original on all hosts before stopping config service. Check the unit arguments and effective configuration. Leave daemon-owned cache files alone. In production plan discovery redundancy and client caching before removing local files.

```bash
cp baseline.conf slurm.conf
distribute all
lab ctl01 'systemctl restart slurmctld && scontrol ping'
lab cpu02 'systemctl start slurmd && systemctl show slurmd -p ExecStart'
lab ctl01 'scontrol reconfigure; sinfo -Nel'
lab all 'sha256sum /etc/slurm/slurm.conf'
lab submit 'sudo -iu labjob bash /opt/m02/verify.sh'
```

## F · Turn the observed sequence into desired state

Read [site.yml](site.yml), [identity](roles/identity/tasks/main.yml) and [daemon deployment](roles/cluster/tasks/main.yml). Identify what may restart a daemon. The first play installs authenticated clients and distributes the same file you inspected. The controller RPC gate precedes worker activation. A host limit can skip that gate. The roles intentionally leave scheduler admission and maintenance decisions to the operator.

Use only the dedicated inventory and a quiescent cluster for full convergence. Ensure fresh APT metadata on new images. Check the key path, account IDs, package revision and configuration against the private baseline. The example assumes an absolute key path with no spaces. Do not use this play for live key rotation.

```bash
test -s "$M02_KEY" && test -r "$INV" || exit 1
ansible-playbook -i "$INV" site.yml --syntax-check
ansible-playbook -i "$INV" site.yml --list-hosts
ansible-playbook -i "$INV" site.yml
ansible-playbook -i "$INV" site.yml
lab all 'sha256sum /etc/slurm/slurm.conf; id labjob; id slurm'
lab submit 'sudo -iu labjob bash /opt/m02/verify.sh'
```

Require changed=0, failed=0 and unreachable=0 on every second-run host, equal hashes and another successful job. Check daemon readiness separately. An interrupted apply can leave a new file without activation. Compare loaded state and explicitly restart affected idle services if necessary. Revert to the protected inputs on unexplained drift. In production use staged maintenance, credential management, versioned artifacts and separate validation before admission.

## G · Audit the upstream alternative

On a disposable Debian 13 builder with no lab key, obtain the SchedMD **release distribution** for 26.11.1 and verify provenance through an authenticated release channel. Supply an independently trusted lowercase SHA-256 digest. A locally computed digest alone provides no origin check. If unavailable, record a blocked build and inspect the Debian artifacts instead. Never substitute GitHub's autogenerated source snapshot silently.

```bash
bash build.sh /path/to/slurm-26.11.1.tar.bz2 "$TRUSTED_SHA256"
# Enter the new private output directory printed by the script
sha256sum -c SHA256SUMS
grep -E 'Package:|Version:|auth_munge|cred_munge|cgroup_v2|mpi_pmix' manifest
grep -iE 'munge|hwloc|dbus|pmix|warning' build.log
```

[build.sh](build.sh) installs Debian build tools and selected headers. The release's debian/control drives remaining dependencies via mk-build-deps. Review proposed APT changes. dpkg-checkbuilddeps checks declared requirements. debuild produces unsigned binary packages in the parent directory. Check package metadata and contents even when the build succeeds. Look for feature probes in config.log if retained. Distinguish missing headers, a separate package split and a missing runtime library. PMIx is an optional comparison here.

On a trusted lab worker inspect the installed provider and dynamic dependencies.

```bash
dpkg-query -W slurm-client slurmd slurm-wlm-basic-plugins munge
plugin=$(dpkg -L slurm-wlm-basic-plugins | grep '/auth_munge.so$')
dpkg -S "$plugin"
sha256sum "$plugin"
ldd "$plugin"
srun --mpi=list
```

Expect a package-owned module with no unresolved libraries. Compare this evidence with one successful authenticated launch. Record package, architecture, build origin, revision, digest and tested feature. For Debian archive digests use `apt-cache show slurm-client` and match Version and Architecture to the installed package. A loaded MPI plugin does not establish application ABI compatibility. Retain the private manifest and dispose of the builder after review. Do not install its artifacts on the Debian cluster.
