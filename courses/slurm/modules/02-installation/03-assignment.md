# Restore capacity without losing a running job

**70 minutes · independent.** A maintenance window permits replacing cpu02 from a clean Debian 13 image. A user on cpu01 must retain the original allocation and produce an uninterrupted result. Preserve the controller, login host, realm, policy and the other worker. Deliver the change from your own runbook without following the guided sequence during execution.

## Constraints

Use an isolated PVE 9 lab, a verified clean image and the existing private inventory contract. Manual provisioning and the optional Terraform scaffold are both valid. Establish the exact replacement boundary, recovery path and stop conditions before making changes. No other user's workload may be present. Keep a recoverable baseline. Never run two instances of one worker identity concurrently.

Design a bounded, single-worker witness with a job ID and continuous timestamped progress across the disruptive interval. Keep within partition limits. If the interval overruns, report the gap and repeat under changed conditions. Protect cpu01 from incidental changes. Use only scheduler administration, approved guest lifecycle operations, private configuration management and read-only diagnosis on protected hosts. No cluster-wide restart, weakened authentication, cloned configured disk, copied live spool or unrestricted infrastructure apply.

## Independent acceptance

- Show capacity before, during and after replacement. Prove the old cpu02 had no work at destruction and could not receive another job during the unsafe interval.
- Demonstrate a genuinely new image and verified host identity without disabling host-key checks. Explain how you ruled out stale inventory and confirmed that other guests were untouched.
- Prove fresh cross-host credentials in both directions involving the new worker, consistent service and workload IDs, matching package and plugin origins, configuration hashes and effective policy.
- Demonstrate new registration, valid reported resources, healthy scheduler admission and a successful **new** two-worker job with a different payload from the guided lab. Attribute task output and exit status to the job. Show witness continuity separately.
- Demonstrate target-scoped automation and an unchanged second run with no unexplained skips or failures. Confirm no policy, workload or inventory drift after cleanup.
- Close outstanding 01 evidence independently. Compare a batch launch with a step from an existing allocation on login01. Annotate actual listeners, initiators, state owners, script placement and output. Supply a bounded negative observation and recovery on the relevant path without interrupting protected work. A private parser failure alone cannot establish callback behaviour.

Submit a sanitized timeline, decisions, alternatives rejected, before/after observations and rollback criteria. Preserve the healthy static cluster. Keep missing evidence open.
