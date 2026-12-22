# Operational review

**35 minutes.** Submit sanitized observations and reasoning first. Grade six short decisions independently of the practical gates. For each, split points equally between a defensible decision and mechanism supported by evidence or an explicit limit.

| Points | Decision |
|---:|---|
| 20 | The builder succeeded but the deployment cannot load an expected plugin. Which evidence separates build detection, package contents, dynamic linking and runtime selection? |
| 15 | A cross-host decode succeeds while job ownership looks wrong. What does the credential establish and which identity comparisons would you trust? |
| 15 | A worker disappears after a reboot while its process remains active. Distinguish a registration failure from an ineligible registered node using your timeline. |
| 15 | The controller restarts after a policy change. How would you establish which configuration the controller, a static client and a configless worker actually use? |
| 20 | Use your two launches to explain where control and I/O paths diverge. What evidence survives loss of a submission shell, a worker spool or the controller checkpoint? |
| 15 | A site proposes native authentication during a busy rollout. Defend a go/no-go decision including login hosts, package support, availability and recovery. |

## Mandatory demonstrations

- [Independent replacement](03-assignment.md) covering safe admission, clean image, protected job, numeric identity, peer authentication, fresh registration and distributed execution.
- Matching static and effective configurations, observed configless refresh and rollback, repeatable role deployment with zero second-run changes.
- Installed package and plugin compatibility demonstrated on a real worker. Track upstream build completion separately. A blocked builder confers no build credit.
- [Unfamiliar incident](04-troubleshooting.md) diagnosed and repaired independently on guests. A correct guess earns no operational credit.
- [Open 01 gates](../01-architecture/05-assessment.md) closed with evidence, including prerequisite diagnosis, actual placement, endpoint comparison, negative control, recovery and handoff. Accept equivalent manual inventory and image drift evidence for a manual lab. Record Terraform-specific work separately. Reuse prior verified results.

Require all demonstrations and at least 80/100 theory. At 70–79 assign targeted practice. Below 70 revisit the mechanism. Retest failed skills with a different worker condition, launch path or incident. Safety violations require a fresh demonstration. Record guided (at most level 3), independent (4) and timed unfamiliar diagnosis (5) separately in a private [record](../../assessment-record.md). Do not infer hardware, BCM or certification readiness. Preserve unresolved gaps for the next course review.
