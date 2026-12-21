# 03 · Move the launch client

**20 minutes, independent.** Keep the four VMs and the same two-node grant. Change one constraint. The operator now invokes the two-node step from a shell that remains on login01 inside an existing allocation. Produce a change review for the team responsible for traffic policy.

## Scope

Preserve management access, DNS, time and the clean infrastructure plan. Treat any unrelated listener as protected. Use read-only inspection and bounded, unprivileged TCP probes on these guests. Remove temporary listeners. Do not install Slurm, change firewall policy, run network scans or alter the image.

## Acceptance tests

1. Draw the original submission through batch completion from memory. Overlay the changed launch on a separate diagram starting from the existing allocation. Label processes, grant authority, step and task boundaries, traffic direction and output destinations. Identify what can remain unchanged.
2. Build an endpoint matrix for the changed case. For each required exchange identify initiator, listener, name-resolution context, state owner, one discriminating test and one false inference. Separate control, task I/O and application data.
3. Independently demonstrate the changed callback paths from both workers. Supply a bounded negative control, restoration evidence and proof that management access survived. Explain what remains unverified until real jobs run.
4. Predict the impact of losing the submitting terminal in the two cases. State assumptions about which process owns the session. Do not disconnect a real workload to test this.
5. Demonstrate unchanged VM ownership, all four readiness checks and no remaining test listener. Identify any single points of failure shared by both designs.

Submit sanitized diagrams, a source/destination/result table, selected command summaries and a short go/no-go decision. Mark each claim **observed on VM**, **modelled** or **deferred**. Keep the actual inventory private. No solution is supplied.
