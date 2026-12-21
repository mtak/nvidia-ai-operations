# 04 · One worker fails readiness

**15 minutes.** Original incident for competency 01. Use a disposable faulted copy when available. Otherwise request staged observations from the instructor and record a simulation. An interview alone cannot earn the independent VM diagnosis.

## Ticket

Following routine image maintenance, the management inventory reaches all four guests. Remote Python runs on each. A peer check initiated on cpu02 fails before the expected marker arrives. A control run from cpu01 to the same intended destination passed during the same window. No Slurm services have been installed. The release manager wants to know whether both workers may proceed to deployment.

Protect the healthy guests and preserve evidence on the suspect worker. The approved change window covers one reversible correction on the affected lab component. No global access changes, rebuilds, mass restarts or changes to shared infrastructure. Escalate a repair beyond that boundary.

## Investigation contract

| Stage | Required submission |
|---|---|
| Before requesting output | Draw the relevant path and rank at least three competing causes. For each give the state owner, predicted observation and a result that would lower its rank. |
| Evidence round | Request a specific command or observation, host and user. Explain how it separates the two leading causes. Include a comparable healthy control and record timing. |
| Decision | Identify the last confirmed success and first demonstrated failure. Explain why the management result and peer result can coexist. State remaining uncertainty. |
| Repair | Propose the smallest change, scope, rollback trigger and reversal. Obtain instructor review before changing the faulted copy. |
| Verification | Repeat the original failing operation and control under equivalent conditions. Check all four guests, access, drift and listener cleanup. Give one durable prevention check and its owner. |

If the instructor supplies observations, ask for one evidence round at a time. Never manufacture missing output. In a VM exercise preserve the healthy baseline outside the faulted copy and restore the copy to its approved checkpoint after review. Submit sanitized before/after evidence and a deployment decision. Fault setup and diagnosis remain private.
