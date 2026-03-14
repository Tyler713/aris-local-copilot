---
name: auto-review-loop
description: 'Run a local review-fix-rerun loop for research artifacts. Use when you want review rounds, score tracking, weakness triage, next-round planning, evidence-based narrative fixes, or a local Copilot replacement for ARIS workflow 2.'
argument-hint: 'project topic or paper topic'
user-invocable: true
---

# Auto Review Loop

Use this skill when the user wants to review current research progress, score the work, identify critical defects, plan the next fix set, or advance a local review loop round.

## Triggers

- auto review loop
- review and iterate
- score this research
- find weaknesses
- next round plan
- workflow 2

## Procedure

1. Confirm the project or paper topic.
2. Run [the prepare script](./scripts/run.ps1) to generate the current round prompt and round report.
3. Read reports/copilot/review-round-XX-prompt.md and the current reports/review/ROUND_XX.md.
4. Use GitHub Copilot Chat to update the round report and revise reports/NARRATIVE_REPORT.md if needed.
5. After the user finishes a round, run [the advance script](./scripts/advance.ps1) with the score and action items.
6. Stop when the threshold is met or the maximum round count is reached.

## Expected Inputs

- reports/IDEA_REPORT.md
- reports/NARRATIVE_REPORT.md
- experiments/ and reports/ with the latest evidence
- state/REVIEW_STATE.json

## Expected Outputs

- reports/review/ROUND_XX.md
- reports/copilot/review-round-XX-prompt.md
- state/REVIEW_STATE.json
- state/pipeline-state.json

## Notes

- Keep weaknesses visible. Do not hide failed claims to force a higher score.
- Prefer a narrative downgrade over a pointless expensive experiment.
