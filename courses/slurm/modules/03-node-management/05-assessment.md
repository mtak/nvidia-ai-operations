# Separate assessment · Competency 03

Open documentation. Request sanitized reasoning and observations before grading. No credit for inferring success from a command's exit alone.

| Points | Question |
|---:|---|
| 20 | The guest advertises more threads but less memory than expected. Which measurements and policy determine whether it can honor the contract? |
| 15 | How can a worker appear twice in sinfo while only one of two exclusive requests runs? Predict the effect of closing one queue to new requests. |
| 15 | A lower-weight node remains idle. Which observations separate a hard filter from scheduler preference? |
| 20 | A worker shows partial allocation and a drain flag, then cleanup and an old reason. When is a reboot safe and what would make you defer? |
| 15 | Compare the consequences of UNDRAIN and RESUME after a timeout with different ReturnToService settings. |
| 15 | Several workers report one shared dependency failing. How would you prevent a fleet-wide outage and prove sustained recovery? |

For each row award half for the correct mechanism and half for a defensible decision backed by evidence or a discriminating test. Require 80/100 plus **all** independent gates.

- Demonstrate a third worker with correct topology, authenticated launch, numeric identity and effective static policy. Explain a controlled comparison of feature, weight and contention.
- Complete the [change](03-assignment.md) with uninterrupted work, exclusion and alternative placement, safe empty-node check and constrained readmission.
- Resolve a real lab registration discrepancy in the [incident](04-troubleshooting.md) and verify sustained capacity. Demonstrate a bounded automatic drain and deliberate release separately. Label the synthetic marker as simulation.

At 70–79 target weak areas. Below 70 revisit the mechanism. Retest failed or unsafe actions with changed placement or failure conditions. Record guided work at most level 3, independent work at 4 and timed unfamiliar diagnosis at 5 in a private [record](../../assessment-record.md). Preserve open earlier gates. Skipping assessment leaves independent competence unverified. No GPU or BCM credit.
