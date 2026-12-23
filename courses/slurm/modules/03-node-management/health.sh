#!/bin/bash
set -eu
export PATH=/usr/sbin:/usr/bin:/sbin:/bin LC_ALL=C
# Only a root-controlled local fixture on one lab host can trigger an RPC.
[[ -f /run/m03-fault ]] || exit 0
[[ $(hostname -s) == cpu03 ]] || exit 0
trap 'logger -t m03-health "Could not check or drain cpu03" || true' ERR
node=$(timeout 5 scontrol -o show node cpu03)
# Refuse to take over an incident or a busy worker.
[[ " $node " == *" State=IDLE "* ]] || exit 0
timeout 5 scontrol update NodeName=cpu03 State=DRAIN Reason=m03-health
logger -t m03-health "Requested drain for cpu03"
