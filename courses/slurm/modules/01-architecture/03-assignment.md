# 03 · Live architecture evidence (collect in Modules 02 and 04)

This is the independent evidence plan for competency 01. Do not attempt it on a cluster without Slurm. The timed exercises belong to 02 and 04. No exhaustive endpoint matrix, separate diagram or generic socket experiment is required.

## In 02 — first real job

After guided deployment, independently submit a changed two-worker batch workload. Predict placement, task count, CPU request and output location; verify using real job IDs, step and node records, output and process observations. Explain which components own allocation, task launch and local execution. Inspect effective settings and relevant listening sockets rather than assuming defaults. Identify one observation that distinguishes transport success from authentication or application success. Repeat with a changed resource shape and explain any pending reason or rejection.

## In 04 — move the real launch client

Within an existing two-worker allocation, compare a batch script's distributed step with an interactive step whose actual launch client remains on the login host. Independently:

- Predict the number and placement of batch commands, tasks and CPUs; verify with distinct host/task output and live allocation/step information. Demonstrate that sequential steps reuse a grant.
- Observe the process tree and actual client/worker connections during a bounded live step; distinguish submission/step authorization, launch, callback, application data and completion. Provide the initiator, listener and state owner for the observed paths and one limit of each inference. Compare the client location in the two cases.
- Compare captured stdout to a file opened by a remote task on its own filesystem. Explain termination or disconnect consequences in each mode using stated process-lifetime assumptions. Demonstrate a failed step and compare step and batch status.
- Demonstrate a real two-host MPI or equivalent rank-based workload as required by 04; distinguish successful task launch from useful collective progress.
- Demonstrate real successful step callbacks from both workers, a bounded negative launch/callback case and restoration, with management access preserved. Reuse the private incident evidence if it covers this boundary; otherwise use a separate isolated test with an instructor-reviewed reversible fault. Do not disturb live protected workloads or change shared infrastructure.
- Show a fresh successful job after the independent incident in [04-troubleshooting.md](04-troubleshooting.md); keep that incident evidence separate from guided tests.

Use bounded disposable jobs; do not cut access to protected workloads. Cancel any test jobs or allocations left over, remove temporary workload files and verify node availability. Submit concise reasoning and selected sanitized command/log summaries, not a report for its own sake. Label observed live Slurm evidence, model reasoning and deferred checks separately. No solution is supplied.
