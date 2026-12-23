#!/bin/bash
set -euo pipefail
export LC_ALL=C
[[ $(id -u) == 2100 && $(id -g) == 2100 ]]
scontrol ping
sinfo -Nel
for n in cpu01 cpu02 cpu03; do
  state=$(sinfo -hN -p cpu -n "$n" -o '%T')
  [[ $state == idle ]] || { echo "$n: $state" >&2; exit 1; }
done
probe() {
  # Expand on the worker.
  # shellcheck disable=SC2016
  srun --immediate=20 -t 1 --mem=128M "$@" bash -c 'echo "$(hostname -s) $(id -u) $(id -g)"'
}
out=$(probe -p cpu -N3 -n3 --ntasks-per-node=1)
diff -u <(printf '%s 2100 2100\n' cpu01 cpu02 cpu03) <(sort <<< "$out")
compact=$(probe -N1 -n1 -p short -C 'vm&compact')
[[ $compact == 'cpu03 2100 2100' ]]
wide=$(probe -N1 -n1 -p short -C wide -c3)
[[ $wide == 'cpu02 2100 2100' ]]
printf '%s\n' "$out" "$compact" "$wide"
