# 05 · Architecture review

**Collect in 02 and 04, finish before 05.** Use these questions as a scored review after the relevant live experiments. Answer without the lesson open on the first attempt. Submit short causal explanations, diagrams where useful and sanitized practical evidence before grading. No answer key is published.

| # | Points | Question |
|---|---:|---|
| 1 | 15 | Three eligible workers have 3, 3 and 2 free CPUs. A request requires exactly two nodes with two tasks per node and two CPUs per task. Assuming no oversubscription, predict placement and explain how a framework accepting partial offers might approach independent tasks differently. |
| 2 | 15 | A batch allocation spans three nodes. Its script runs a local command followed by one normal step with six tasks spread over two of them. With no extern step, count batch and normal supervisors by role during that step. What information is missing to place every supervisor by hostname? |
| 3 | 15 | A user sees a job ID, later an empty queue and no file in the submission directory. Give two compatible histories and a discriminating observation for each before accounting is enabled. |
| 4 | 15 | The controller disk is lost while worker processes remain visible. Accounting data is intact. Which recovery claims can you defend? Explain the risk in immediately accepting new work. |
| 5 | 15 | A batch step succeeds but an equivalent launch from a login shell stalls. Specify two directional tests, the evidence you expect at each endpoint and the limit of each inference. |
| 6 | 15 | All tasks print their hostnames. A synchronous training run then stalls at its first collective. Which boundaries have been exercised? Propose a next observation and explain why replacing one rank like a Deployment replica might be unsafe. |
| 7 | 10 | A site enables a job step manager. Which assumption in the normal step-launch model needs review? Name the configuration dependency and an observation that would distinguish the paths. |

For each 15-point question award 5 for the prediction or decision, 5 for mechanism and 5 for supporting evidence or a justified limitation. For question 7 award 5 for the architectural change and 5 for dependency plus verification.

## Mandatory gates

- **Foundation** — confirm four healthy and suitably sized guests, unique identities, synchronized time, consistent peer resolution, compute cgroup v2 and usable inventory. Existing evidence is acceptable; check IaC drift only where Terraform owns the resources. Do not claim unperformed provisioning.
- **Trace (02 and 04)** — independently defend submission, allocation, remote step, task/CPU placement, state ownership and I/O using actual batch and interactive jobs, positive/negative/recovered launch or callback observations from the workers, and relevant process/network evidence in the [live assignment](03-assignment.md).
- **Diagnosis (02, or 04 retest)** — isolate a real Slurm prerequisite or execution fault despite working SSH, justify a scoped correction and verify fresh jobs plus a healthy control in the [incident](04-troubleshooting.md).
- **Handoff (end of 04)** — identify a healthy reusable cluster, repeatable Slurm configuration, no leftover test jobs and remaining risks. Clearly separate actual Slurm, simulation and hardware evidence.

Orientation readiness may permit entry into 02–04 with competency 01 pending. Close every gate and score at least 80/100 before 05. At 70–79 assign focused follow-up; below 70 revisit the mechanism. Retest failed skills with changed placement, workload shape or a different private incident. Record each attempt and gap in a private copy of the [assessment record](../../assessment-record.md). Grade model reasoning separately from live operations. Guided success is level 3 at most, independent work level 4, and unfamiliar timed diagnosis level 5. No hardware credit is awarded for VM results.
