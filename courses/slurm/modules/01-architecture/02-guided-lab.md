# 02 · Build and test the four-host foundation

**50 minutes of active work.** Reviewed procedure, untested on PVE. Work in a private workspace on a Linux management host as the operator. Run guest commands as `labadmin` via SSH or Ansible unless stated otherwise. The probe is ordinary TCP. It cannot authenticate a Slurm RPC.

## Before the clock

Use [the readiness checklist](../../prerequisites.md). Confirm PVE 9 API compatibility with the pinned provider and review its known issues. Use one node, a scoped API token with clone, allocation, configuration, storage, network and power rights limited to the lab, trusted HTTPS and console recovery. Confirm permission boundaries with the platform owner. Stop if the plan requires unrelated access.

Prepare a generalized Debian 13 cloud-init template on that node with a single growable `scsi0` boot disk at most 16 GiB, cloud-init on `ide2`, one VirtIO NIC and one CPU socket. Check all nondefault disk attributes against the provider schema and mirror them in the private copy before cloning. Verify fresh machine IDs and SSH host keys on first boot, root partition and filesystem growth, Python 3, sudo access, standard Linux tools and a working time client. Require cloud-init to accept the instance name and avoid stale loopback aliases for guest names. Do not copy a running server.

Reserve a dedicated untagged isolated bridge, four free VM IDs starting at `first_id` and four IPv4 addresses at subnet offsets 10–13. Use an aligned /27 or larger subnet with reachable gateway, approved resolver, time and package paths. No public ingress. Publish forward records for ctl01, login01, cpu01 and cpu02 in that order under `slurm.example.test` in private DNS. Ensure short names resolve through the search domain. The example uses documentation addresses. Verify reservations independently of Terraform. The provider cannot discover all conflicts.

## 1 · Establish ownership and inspect the plan (10 min)

From the repository root, copy only the supplied [scaffold](infra/) into a new private directory. Use Bash. Use an SSH agent with the matching lab key. Load `PROXMOX_VE_ENDPOINT` and `PROXMOX_VE_API_TOKEN` from a private secret store in the Terraform shell only. Do not print them. Use a separate credential-free shell for Ansible.

```bash
umask 077
work=$(mktemp -d "$HOME/slurm01.XXXXXXXX")
cp courses/slurm/modules/01-architecture/infra/{main.tf,lab.tfvars.example,check.yml,inventory.example.yml} "$work/"
cd "$work"
pwd
cp lab.tfvars.example terraform.tfvars
${EDITOR:-vi} terraform.tfvars
terraform version
ansible --version
python3 --version
ssh -V
git --version
terraform fmt -check
terraform init
terraform providers
terraform validate
terraform plan -parallelism=1 -out=create.plan
terraform show create.plan
```

Run commands individually and stop on failure. Record the private path. Review the provider origin and lock checksums, preserve the lock file and use `terraform init -lockfile=readonly` on subsequent clean initializations. The plan must show exactly four new full clones and zero changes or deletions. Match each ID, node, disk, bridge, public key and address against reservations. Check 2/2/16 for controller and login and 4/4/24 for workers in vCPU/GiB RAM/GiB disk. Address generation is a prediction, independent of successful guest boot.

If anything differs, discard the saved plan and correct inputs. A saved plan contains sensitive data and applying it bypasses a second confirmation.

## 2 · Bootstrap and prove identity (10 min)

Only after approval of the exact plan, in the same private directory:

```bash
terraform apply -parallelism=1 create.plan
terraform state list
terraform output -json inventory > inventory.yml
ansible-inventory -i inventory.yml --graph
```

Expect four managed VM instances and groups matching [the example](infra/inventory.example.yml). JSON is valid YAML. The inventory intentionally connects by address. It will still work if a guest resolver fails. A partial apply requires reconciliation against the PVE task list and state before any retry. Never reapply a stale plan.

Via each guest console verify `cloud-init status --wait` reports done, then record `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` and `cat /etc/machine-id` privately. Expect four unique fingerprints and machine IDs. In the clean management shell enter the recorded directory. For each inventory address run `ssh -o HostKeyAlgorithms=ssh-ed25519 labadmin@ADDRESS true`, replacing ADDRESS and accepting only the console-verified fingerprint. Resolve mismatches through the console.

```bash
ansible all -i inventory.yml -m ansible.builtin.ping
ansible all -i inventory.yml -m ansible.builtin.command -a 'id'
ansible all -i inventory.yml -m ansible.builtin.command -a 'sudo -n true'
```

Require four pongs, consistent numeric UID and primary GID, and four successful privilege checks. A pong demonstrates SSH and remote Python. It establishes nothing about worker-to-worker connectivity. Record planned service and workload IDs separately and check for collisions before creating them later.

## 3 · Verify every sender's view (12 min)

From the clean management shell use the generated inventory. Read [check.yml](infra/check.yml) first. It expects exactly these four aliases and a single routable IPv4 result per name.

```bash
ansible-playbook -i inventory.yml check.yml
ansible all -i inventory.yml -m ansible.builtin.shell -a '
hostname -f
getent hosts ctl01 login01 cpu01 cpu02
timedatectl show -p NTPSynchronized
lscpu
free -h
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
df -h /
stat -fc %T /sys/fs/cgroup
apt-cache policy slurm-wlm'
```

Review every line. The multi-command shell reports only the last exit status. Require 16 successful source/name pairs, correct FQDNs, four synchronized clocks, one socket with the expected online CPUs, memory consistent with guest overhead, 16 or 24 GiB disks with expanded roots and `cgroup2fs`. Investigate ballooning, stale template aliases, missing growth or topology differences before proceeding. Use the actual time daemon's tracking output if the generic flag is inconclusive. Record time source, synchronization and measured offset if available. A timezone match proves nothing about clock skew.

Record the package candidate or missing metadata. No Slurm package is needed. A missing candidate on a fresh image can reflect empty indexes. Confirm the approved package path separately with `sudo apt-get update` on each guest if needed and repeat the query. This refreshes disposable APT indexes only. Retain them for the next checkpoint. Never install a distribution candidate to satisfy the upstream version check.

## 4 · Model a callback and a controlled failure (12 min)

Use two SSH terminals, cpu01 as the simulated batch launcher and cpu02 as the remote worker. Confirm both names map to the inventory. Use only this isolated segment with the peer allowed to reach TCP 46101 temporarily. Check `ss -ltn 'sport = :46101'` on cpu01 first. Stop if occupied. This port is arbitrary. No persistent service or policy change is required.

On cpu01 start this one-shot listener:

```bash
python3 - <<'PY'
import socket
with socket.socket() as listener:
    listener.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    listener.bind(("cpu01", 46101))
    listener.listen(1)
    listener.settimeout(45)
    print("ready", listener.getsockname(), flush=True)
    conn, peer = listener.accept()
    with conn:
        print("peer", peer)
        conn.sendall(b"lab01\n")
PY
```

After ready, on cpu02 define and call the client within 45 seconds:

```bash
probe() {
  python3 - <<'PY'
import socket
with socket.create_connection(("cpu01", 46101), timeout=3) as client:
    with client.makefile("rb") as stream:
        if stream.readline(16) != b"lab01\n":
            raise RuntimeError("unexpected marker")
    print("marker received")
PY
}
probe
```

Expect the correct source address at the listener and a marker at the client. Check the listener has exited with `ss`. Repeat `probe` with no listener. Require nonzero exit and no marker, typically a refusal. A timeout alone cannot identify the filtering device. Verify management ping still works. Restart the one-shot listener and repeat the positive test. Record all three results and the narrow claim they support. End any remaining listener with Ctrl-C or wait for timeout. Verify no listener remains and run `unset -f probe`.

## 5 · Reconcile and hand off (6 min)

In the Terraform shell run:

```bash
terraform plan -parallelism=1 -detailed-exitcode
printf 'plan exit %s\n' "$?"
```

Read the exit immediately. Require 0. Exit 1 means error and 2 means changes. Investigate any provider normalization or template drift. Never suppress all differences. Recheck the guest playbook independently because a clean plan cannot see a broken resolver inside a guest.

Keep the four healthy guests, private state, lock, input file, inventory, DNS reservations and sanitized check matrix. Remove the consumed `create.plan` with `rm -f create.plan` in the private directory. Close the token-bearing shell. Retain the playbook as the preflight runbook. No Slurm daemon should have been introduced.

**Rollback only if abandoning the lab.** Preserve evidence and confirm no protected workloads. In this exact state directory run `terraform state list` then `terraform plan -destroy -out=retire.plan` and `terraform show retire.plan`. Only if the four disposable clones are the sole targets and retirement is authorized, run `terraform apply retire.plan`. Verify empty state and absent clone IDs in PVE before releasing just their reservations and private DNS entries. Remove the consumed plan. Never delete state to undo an apply. For a partial deployment reconcile the actual subset first.
