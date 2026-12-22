#!/bin/bash
# Run as the workload user on login01 on a quiescent lab.
set -euo pipefail
scontrol ping
sinfo -N -p cpu -o '%N %T %E'
for n in cpu01 cpu02; do
  [[ $(sinfo -hN -p cpu -n "$n" -o '%T') == idle ]] || exit 1
done
uid=$(id -u)
(( uid > 0 ))
# Remote expansion on each task is intentional.
# shellcheck disable=SC2016
out=$(srun -p cpu -N2 -n2 --ntasks-per-node=1 -w 'cpu[01-02]' --mem=128M \
  --immediate=20 --time=00:01:00 bash -c 'echo "$(hostname -s) $(id -u)"')
printf '%s\n' "$out"
diff -u <(printf 'cpu01 %s\ncpu02 %s\n' "$uid" "$uid") <(LC_ALL=C sort <<< "$out")
