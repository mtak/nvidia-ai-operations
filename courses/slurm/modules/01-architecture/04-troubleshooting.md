# 04 · Live Slurm incident (collect in Module 02; revisit in 04 if needed)

Use an isolated disposable Slurm deployment or clone with a verified healthy baseline. The instructor supplies a private original fault, selected for the installed build, with no protected jobs or shared production dependencies. Do not use a generic Python listener failure as the incident.

## Ticket

Following maintenance, both compute hosts are accessible over SSH. A fresh two-worker Slurm job no longer runs correctly, while a comparable healthy control demonstrates that at least one path still works. The release manager needs a safe deployment decision. The instructor supplies actual job state and symptoms, without revealing the fault.

## Investigation contract

1. Identify the last successful Slurm event and first suspect boundary. Name competing plausible causes, the responsible components and a test that would distinguish them.
2. Collect version-matched Slurm evidence at the relevant endpoints: controller and worker state, actual configuration, daemon logs, authentication, process or socket observations as appropriate. Compare with a healthy control. Do not assume SSH connectivity proves Slurm readiness.
3. Propose the smallest reversible repair, its scope and rollback trigger. Obtain review before changing the faulted lab. No disabling authentication, broad access changes, clearing state, blanket restarts or wholesale rebuilds to hide the failure.
4. Repeat the previously failing job and healthy control under comparable conditions; confirm correct application output, node readiness and state cleanup. Explain prevention. Restore the disposable fixture if required.

Supply a short causal explanation and selected sanitized before/after evidence. A staged discussion can help prepare but does not pass the live diagnosis gate. If practical diagnosis was deferred, perform a different real incident in 04 before closing competency 01. Fault setup, diagnosis and learner results remain private.
