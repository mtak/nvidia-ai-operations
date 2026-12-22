# Module NN — Subject

Create a directory under `modules/NN-topic/`. Use the following headings as file names. Replace all prompts before publication.

## README.md

- State total and practical minutes, measurable outcomes and [competency IDs](competency-matrix.md).
- Identify the previous checkpoint, required hosts, versions, fixtures and expected initial state. Reuse existing infrastructure and evidence; check only missing or changed prerequisites.
- Link lesson files in order. State what survives cleanup and what the next module assumes.
- Identify any deferred evidence with its destination module and closure criterion.

## 01-theory.md

Explain the mechanism, state ownership and failure boundaries briefly before the corresponding live operation. Use comparisons with Mesos or Kubernetes where they clarify a difference. Provide a reference for relevant parameters, defaults and trade-offs, and introduce details just in time. Ask for a prediction; revisit it against real results during the lab.

## 02-guided-lab.md

Start with the actual Slurm service or workload. For each step specify host, user, preconditions, configuration/command, observation and verification. Ask the learner to interpret real evidence before explaining it. Include a relevant negative test, safe rollback and cleanup. Label untested procedures. Supply repetitive provisioning/build scaffolding rather than assigning it as coursework. Use simulation only where live facilities are unavailable; never equate it with real Slurm or hardware validation.

## 03-assignment.md

Change one meaningful Slurm constraint. Provide the objective, protected workloads, allowed actions, independent acceptance tests and requested evidence. Omit the solution. A short explanation and selected output suffice unless a runbook or diagram is itself operationally useful.

## 04-troubleshooting.md

Give symptoms from an actual Slurm failure on a disposable lab, scope and service impact. Request competing hypotheses, discriminating tests, minimal remediation, regression checks and prevention. Keep fault injection and diagnosis private until review. Generic prerequisite faults are useful only when they manifest as a Slurm-specific symptom.

## 05-assessment.md

Assess mechanisms through predictions, interpretations and operational decisions, preferably within the live exercises. Specify points per question, mandatory practical checks and retest policy. Require 80% theory and independent demonstration of all mandatory practical gates (except the final exam's separate rubric). Use the [private record](assessment-record.md). Avoid repetitive quizzes or extensive documentation when a changed live experiment is more discriminating. Never mark a skill passed solely on explanation.

## references.md

List primary sources by claim, release, section and verification date. Record distribution differences and unresolved claims. Follow the [source guide](references.md).

## Author review

- [ ] Entry conditions follow the previous lab. Commands identify the right hosts.
- [ ] Every outcome has a meaningful test. Practical minutes include cleanup and verification.
- [ ] No redundant Linux, networking or automation exercises; real Slurm wherever possible.
- [ ] Links resolve. No answers, private identifiers or raw logs are exposed.
- [ ] Validation status states exactly what was tested and on which build.
- [ ] Deferred evidence has an explicit destination and is not silently waived.
