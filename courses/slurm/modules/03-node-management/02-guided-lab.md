# Guided operations

Documentation-reviewed, awaiting guest execution. Follow the [model](01-theory.md) one section at a time. Stop on unexpected results. Use the private lab only. Keep an admin shell on ctl01 and two login01 shells as labjob (`sudo -iu labjob`, then `cd /tmp`). Run srun outside allocations. All scontrol updates below run as root via sudo on ctl01. Read-only controller queries work from either host. Wait for idle and no completing jobs between experiments.

## A Expand once

On management, work in this directory. Copy [inventory.example.yml](inventory.example.yml) outside Git and supply real connection details. Set INV to its absolute path and M02_KEY to the **existing** protected key path. Compare the private key with the working realm locally by secure means. Do not generate a key. Confirm the [02 config](../02-installation/slurm.conf) matches all four hosts before relying on rollback.

```bash
export INV="$HOME/private/three.yml" M02_KEY="$HOME/private/realm.key"
ansible-inventory -i "$INV" --graph
ansible -i "$INV" 'all:!cpu03' -b -m shell -a 'sha256sum /etc/slurm/slurm.conf; dpkg-query -W slurm-client slurm-wlm-basic-plugins'
sha256sum ../02-installation/slurm.conf
ansible -i "$INV" cpu03 -b -m shell -a 'apt-get update && apt-cache policy slurmd slurm-client slurm-wlm-basic-plugins'
ansible-playbook -i "$INV" site.yml --syntax-check
ansible-playbook -i "$INV" site.yml --list-hosts
```

Check the actual revision (example 24.11.5-1). The inherited variables default to another revision. If unavailable, stop and arrange a trusted matching package source or plan a separate coordinated update. On ctl01 run `scontrol ping`, `squeue -a`, `sinfo -Nel` and `scontrol show config | grep -Ei 'SelectType|SchedulerType|ReturnToService|SlurmdTimeout|EnforcePartLimits|SlurmdParameters'`. Require the documented selection settings, healthy workers and no registration bypass. Pause submissions by agreement for this single-user lab. A queue snapshot cannot enforce a freeze.

Predict which processes need the new host table. [site.yml](site.yml) checks package and topology assumptions, reuses the 02 roles only on cpu03, installs the check first on workers, distributes static files and deliberately restarts the controller then refreshes workers. This one-time expansion interrupts control traffic. It is not a rolling maintenance play. The copy validator invokes the client with the candidate against the still-running controller. Success tests client initialization and RPC only. Its response is the old effective configuration. Confirm the new configuration after activation.

```bash
REV=24.11.5-1   # replace with the matching installed revision
ansible-playbook -i "$INV" site.yml -e "slurm_revision=$REV" -e freeze_confirmed=true
ansible -i "$INV" all -b -m command -a 'sha256sum /etc/slurm/slurm.conf'
sha256sum slurm.conf
ansible -i "$INV" compute -b -m command -a '/usr/sbin/slurmd -C'
```

On ctl01 inspect the new contract and timestamped registration events.

```bash
scontrol show node cpu03
scontrol show partition
scontrol show config | grep -Ei 'HealthCheck|ReturnToService|SelectType'
sudo journalctl -u slurmctld --since '10 minutes ago'
sinfo -Nel
```

Expect 2 CPUs, 3500 MB, two partitions and no blocking flags after registration. Compare all hashes, observed sockets and cores, service versions and both feature sets. If DOWN after a startup delay, use B's recovery decision. On cpu03 check `systemctl cat slurmd`, `sudo journalctl -u slurmd -b` and `id labjob`. From management, pass a fresh credential privately through SSH using your configured aliases.

```bash
set -o pipefail
ssh login01 'sudo -n -u labjob munge -n' | ssh cpu03 unmunge
```

Require SUCCESS and numeric identity 2100. Use the equivalent private SSH destinations if aliases differ. On login01 as labjob run `bash /usr/local/bin/m03-verify`. [The verifier](verify.sh) compares all three worker names and numeric identities from one task per node, then checks two constrained launches. A controller response alone cannot test the remote step and return path. Check worker journals and client callback reachability if startup succeeds but output stalls.

**Expansion rollback** if any phase fails, maintain the freeze. Stop slurmd on cpu03 if installed. Restore the verified original file on the original hosts, then reload in order from management.

```bash
ansible -i "$INV" 'all:!cpu03' -b -m copy -a 'src=../02-installation/slurm.conf dest=/etc/slurm/slurm.conf owner=root group=root mode=0644'
ansible -i "$INV" ctl01 -b -m command -a 'systemctl restart slurmctld'
ansible -i "$INV" ctl01 -b -m command -a 'scontrol show partition cpu'
ansible -i "$INV" 'cpu01:cpu02' -b -m command -a 'systemctl restart slurmd'
```

Check each result before continuing. Verify two idle workers and the [02 launch](../02-installation/verify.sh) as labjob on login01. Remove unused m03-health on cpu01/02 and m03-verify on login01 after rollback. Restore or isolate the new VM securely as it holds the shared key. Never delete controller state to fix registration.

## B Make registration fail

Temporary lab-only fault on cpu03. Continue the submission freeze. Record the healthy guest settings. On ctl01 check `squeue -a` is empty. The next update sets a controller drain flag, protecting this worker across partitions without changing the file.

```bash
sudo scontrol update NodeName=cpu03 State=DRAIN Reason=m03-sizing
scontrol show node cpu03
sinfo -Nel
```

Require drained, CPUAlloc=0, AllocMem=0 and no completing work. On cpu03 use `sudo systemctl poweroff`. In PVE change **only** fixed memory to 2048 MiB and cold start. Predict whether the daemon can run while the controller refuses its resources. Compare these views before changing anything.

```bash
# cpu03
sudo slurmd -C
systemctl is-active slurmd
sudo journalctl -b -u slurmd
# ctl01
scontrol show node cpu03
sinfo -R
sudo journalctl -u slurmctld --since '10 minutes ago' | grep -Ei 'cpu03|memory|register'
```

Look for a report below 3500 and a low-memory registration error. DRAIN, INVAL or DOWN can mask one another in short displays. If only silence appears, check boot, registration attempts, auth and time before claiming a resource rejection. If accepted, inspect effective RealMemory, validation overrides and actual VM size. Keep it fenced. Do not lower the contract to force a pass.

Power off again, restore 4096 MiB, boot and compare the same three views. A fresh registration should clear INVALID_REG. If stale, verify the local file and restart `sudo systemctl restart slurmd` on the empty repaired guest. Confirm fresh SlurmdStartTime and no renewed rejection. On ctl01 choose **one** action based on the remaining state.

- Valid and only drained by this experiment — `sudo scontrol update NodeName=cpu03 State=UNDRAIN`.
- Healthy but still DOWN from this test — `sudo scontrol update NodeName=cpu03 State=RESUME`. Wait through re-registration.
- Already eligible — no action. Unknown drain owner or continuing fault — stop and investigate.

On login01 run `srun -p short -C compact -N1 -n1 --mem=128M -t1 --immediate=15 hostname -s`. Require cpu03. Release the freeze for controlled lab traffic.

## C One pool, two queues

On login01 compare `sinfo -Nel` with `scontrol show partition short`. cpu02 and cpu03 appear twice. Count unique hosts. The asterisk after cpu marks the default. Start this exclusive allocation in shell 1. It occupies the node's CPUs even with one task.

```bash
srun -p cpu -w cpu02 --exclusive -N1 -n1 --mem=128M -t3 bash -c 'hostname -s; sleep 90'
```

After cpu02 prints, predict the fate of a three-core request through short. In shell 2 queue a batch probe. Capture its ID, inspect the controller's current reason and compare with a smaller immediate launch. The output path is worker-local.

```bash
jid=$(sbatch --parsable -p short -N1 -n1 -c3 --mem=128M -t1 -o /dev/null --wrap='sleep 5')
squeue -j "$jid" -o '%.18i %.10P %.12T %R'
scontrol show job "$jid"
scontrol show node cpu02
srun -p short -N1 -n1 --mem=128M -t1 --immediate=10 hostname -s
```

Expect pending after a scheduler pass, then cpu03 for the smaller request. Reasons can change with scheduling cycles. cpu01 is outside short and cpu03 cannot fit three cores. Observe the queued probe start on cpu02 after release or inspect its recent record promptly. If interrupted, cancel only your probe with `scancel "$jid"`. Confirm both jobs gone.

With no queued work, on ctl01 temporarily close short for new submissions. Predict whether cpu02 remains usable.

```bash
sudo scontrol update PartitionName=short State=DRAIN
scontrol show partition short
```

On login01 run `sbatch -p short -t1 -o /dev/null --wrap=true` (expect refusal) then `srun -p cpu -w cpu02 -t1 --immediate=15 hostname -s` (expect success). Immediately restore on ctl01 with `sudo scontrol update PartitionName=short State=UP` and verify. These runtime updates leave files untouched. For a permanent MaxTime or label edit distribute identical reviewed files everywhere, use `sudo scontrol reconfigure` on ctl01 and compare effective partition and node fields. Restore files and repeat to undo. Reconfigure does not propagate static files. Keep daemon restarts for changes requiring them or a deliberate registration test.

## D Force a choice, then relax it

Run from login01 after all nodes settle. The helper submits a bounded single task. -C filters features, -c asks for cores here, and omitting -p selects the default. Quote operators to protect them from Bash.

```bash
probe() { srun -N1 -n1 --mem=128M -t1 --immediate=15 "$@" hostname -s; }
scontrol show node cpu03
probe -C 'vm&compact'
probe -p short -C wide
probe -C 'wide|compact'
probe -c3
```

Expect cpu03, cpu02, a preference for cpu03 when idle, then a wide node. Wait for cleanup between measurements. To isolate weight, on ctl01 run `sudo scontrol update NodeName=cpu03 Weight=50` and inspect `scontrol show node cpu03`. Repeat the OR and compact probes. An idle wide host is now preferred for OR. Compact remains mandatory for AND. Weight affects future allocation choices only. Compare current jobs, reservations, effective weights and available features before diagnosing a different result. Restore with `sudo scontrol update NodeName=cpu03 Weight=5` and verify. The static file stays authoritative.

## E Protect a running job

Start on an idle cluster. In login01 shell 1 request one core and a small explicit memory slice so another task could fit. Preserve the final exit code.

```bash
srun -p cpu -w cpu03 -N1 -n1 -c1 --mem=128M -t4 bash -c '
  echo "start $SLURM_JOB_ID $(hostname -s)"
  sleep 150
  echo "finish $SLURM_JOB_ID $(hostname -s)"'
echo "exit=$?"
```

While running, in shell 2 run `probe -p short -C compact` using D's helper. Require success on cpu03 before proceeding. On ctl01 compare partial use before and after the runtime flag.

```bash
squeue -a -w cpu03
scontrol show node cpu03
sudo scontrol update NodeName=cpu03 State=DRAIN Reason=m03-window
sinfo -Nel
scontrol show node cpu03
```

Predict the difference between a hard requirement and a flexible job. In shell 2 repeat `probe -p short -C compact` (expect nonzero within the bounded wait) and `probe -p short` (require cpu02). Check the original ID is still running. A flexible launch by itself could reflect preference. The identical compact request before and after drain isolates the flag. If the first job already ended, restore safely and repeat with more time.

Wait for the same ID and host at finish, exit 0, DRAINED, empty queue on the node, zero allocations and no completing flag. On cpu03 check `sudo scontrol listpids` for local step processes and `sudo journalctl -u slurmd --since '5 minutes ago'`. Do not restart while evidence conflicts. Simulate maintenance with `sudo systemctl restart slurmd`. Compare start time, registration, hardware and flags as in B. Confirm the drain persists. Apply B's release decision for your window, repeat both probes and require fresh compact success. If the restart fails, leave the drain, restore the last working configuration and follow the [runbook](runbook.md).

## F Let the worker request quarantine

Inspect [health.sh](health.sh). slurmd runs HealthCheckProgram as root before initial registration and periodically on responding workers. The default has no program and interval zero. Here ANY includes drained nodes and the interval is 30 seconds. On 24.11 a check can be killed after 60 seconds. Keep it local, fast and root-owned. A failing exit alone does not drain anything. The explicit authenticated update does.

Only cpu03 with a root-created marker and a plain IDLE state can request this drain. Normal checks make no RPC. The guard avoids repeatedly replacing a reason. The read and update are not atomic. Serialize changes in this lab. Busy nodes are deliberately skipped, so this fixture cannot protect a real failing device under load.

On idle cpu03 verify ownership, then create the temporary marker. Do not invoke the check manually during the observation.

```bash
sudo stat /usr/local/sbin/m03-health
sudo install -o root -g root -m 0600 /dev/null /run/m03-fault
```

Allow two intervals. On ctl01 check `sinfo -R` and `scontrol show node cpu03` for m03-health. On cpu03 check `sudo journalctl -t m03-health --since '3 minutes ago'`. If absent, compare program path, executable mode, active settings, exact State, worker logs and controller RPC permissions. Do not manufacture the expected result with a manual drain. Confirm `probe -p short` still reaches cpu02 from login01.

Always remove the fixture on cpu03 with `sudo rm -f /run/m03-fault`. Wait one interval. The symptom has cleared but the administrative flag should remain. Verify local health and registration, release only the matching drain as in B and wait two more intervals. Require fresh compact success without recurrence. At scale use staggered checks, persistent failure thresholds, independent controller monitoring and a stop condition for correlated failures. A common filesystem outage should not cause every worker to drain simultaneously.

## Handoff

Remove the marker even after an interrupted test. Restore any changed memory, partition state, weights and lab-owned flags. Inspect `squeue -a`, `sinfo -Nel`, both partitions and each node on ctl01. Require three idle, responsive workers, no test jobs, cpu default UP (15 minutes), short UP (5 minutes), weights 20/20/5, expected labels and matching static hashes. On login01 as labjob run `bash /usr/local/bin/m03-verify` and require exit zero. Wait for final cleanup.

Retain the five hosts, private inventory and package record, shared realm, [configuration](slurm.conf), dormant marker check, verifier and reviewed runbook. Preserve a private healthy checkpoint. Module 04 should explicitly select two wide hosts for symmetric four-core exercises. No shared output directory, MPI runtime validation or accounting history is assumed. Record outstanding gaps separately.
