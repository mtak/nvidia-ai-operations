# 05 · Architecture review

**15 minutes.** Answer without the lesson open on the first attempt. Submit short causal explanations, diagrams where useful and sanitized practical evidence before grading. No answer key is published.

| # | Points | Question |
|---|---:|---|
| 1 | 15 | Three eligible workers have 3, 3 and 2 free CPUs. A request requires exactly two nodes with two tasks per node and two CPUs per task. Assuming no oversubscription, predict placement and explain how a framework accepting partial offers might approach independent tasks differently. |
| 2 | 15 | A batch allocation spans three nodes. Its script runs a local command followed by one normal step with six tasks spread over two of them. With no extern step, count batch and normal supervisors by role during that step. What information is missing to place every supervisor by hostname? |
| 3 | 15 | A user sees a job ID, later an empty queue and no file in the submission directory. Give two compatible histories and a discriminating observation for each before accounting is enabled. |
| 4 | 15 | The controller disk is lost while worker processes remain visible. Accounting data is intact. Which recovery claims can you defend? Explain the risk in immediately accepting new work. |
| 5 | 15 | A batch step succeeds but an equivalent launch from a login shell stalls. Specify two directional tests, the evidence you expect at each endpoint and the limit of each inference. |
| 6 | 15 | All tasks print their hostnames. A synchronous training run then stalls at its first collective. Which boundaries have been exercised? Propose a next observation and explain why replacing one rank like a Deployment replica might be unsafe. |
| 7 | 10 | A site enables a job step manager. Which assumption in your sequence diagram needs review? Name the configuration dependency and an observation that would distinguish the paths. |

For each 15-point question award 5 for the prediction or decision, 5 for mechanism and 5 for supporting evidence or a justified limitation. For question 7 award 5 for the architectural change and 5 for dependency plus verification.

## Mandatory gates

- **Foundation** — demonstrate four correctly sized guests, unique identities, synchronized time, consistent resolution, unified hierarchy, working inventory and zero drift.
- **Trace** — independently defend submission, allocation, remote step, ownership and endpoint changes in [the assignment](03-assignment.md). Supply actual positive, negative and recovery observations and cleanup evidence.
- **Diagnosis** — isolate the prerequisite fault on an SSH-reachable worker, justify the correction, verify regression safety and explain prevention in [the incident](04-troubleshooting.md). Keep a simulated attempt separate until repeated independently on VMs.
- **Handoff** — identify a healthy reusable baseline, remaining risks and tests deferred to a deployed cluster. No fabricated results or bypassed controls.

Require every gate and at least 80/100. At 70–79 assign focused follow-up. Below 70 revisit the mechanism. Retest failed skills with changed placement, workload shape or a different private incident. Record each attempt and gap in a private copy of the [assessment record](../../assessment-record.md). Grade model reasoning separately from VM operation. Guided success is level 3 at most. Independent work is level 4. Reserve level 5 for unfamiliar timed diagnosis. Never award hardware or live Slurm credit for this exercise.
