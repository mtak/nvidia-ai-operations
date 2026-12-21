# Module NN — Subject

Create a directory under `modules/NN-topic/`. Use the following headings as file names. Replace all prompts before publication.

## README.md

- State total and practical minutes, measurable outcomes and [competency IDs](competency-matrix.md).
- Identify the previous checkpoint, required hosts, versions, fixtures and expected initial state.
- Link lesson files in order. State what survives cleanup and what the next module assumes.

## 01-theory.md

Explain the mechanism, state ownership and failure boundaries. Diagram communication where helpful. Compare with Mesos or Kubernetes and identify where the analogy breaks down. Explain each important parameter, default, trade-off and activation method. Ask for a prediction before the lab.

## 02-guided-lab.md

For each step specify host, user, preconditions, command or configuration, expected observation and verification. Include a negative test, rollback and cleanup. Label untested procedures. Identify the reusable automation or runbook produced.

## 03-assignment.md

Change one constraint. Provide the objective, protected workloads, allowed actions, independent acceptance tests and requested evidence. Omit the solution.

## 04-troubleshooting.md

Give symptoms, scope and service impact. Request ranked hypotheses, discriminating tests, minimal remediation, regression checks and prevention. Keep fault injection and diagnosis private until review.

## 05-assessment.md

Write five to eight questions covering prediction, interpretation and operational decisions. Specify points per question, mandatory practical checks and retest policy. Use the [private record](assessment-record.md). Request a sanitized explanation and evidence before grading.

## references.md

List primary sources by claim, release, section and verification date. Record distribution differences and unresolved claims. Follow the [source guide](references.md).

## Author review

- [ ] Entry conditions follow the previous lab. Commands identify the right hosts.
- [ ] Every outcome has a test. Lab minutes include cleanup and verification.
- [ ] Links resolve. No answers, private identifiers or raw logs are exposed.
- [ ] Validation status states exactly what was tested and on which build.
