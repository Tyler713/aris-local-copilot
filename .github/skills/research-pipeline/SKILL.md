---
name: research-pipeline
description: 'Prepare the full local research pipeline end to end. Use when you want idea discovery, review loop, paper writing, or a local Copilot replacement for the full ARIS workflow from topic to draft.'
argument-hint: 'topic or research direction'
user-invocable: true
---

# Research Pipeline

Use this skill when the user wants to initialize and prepare the entire local workflow from topic selection through review-loop setup and paper-drafting setup.

## Triggers

- research pipeline
- end to end workflow
- full local ARIS flow
- topic to paper draft
- workflow 1 to 3
- full pipeline

## Procedure

1. Confirm the topic or research direction.
2. Run [the wrapper script](./scripts/run.ps1) to initialize the workspace and prepare all three workflow stages.
3. Process the generated prompt bundles in order:
   - reports/copilot/idea-discovery-prompt.md
   - reports/copilot/review-round-01-prompt.md
   - reports/copilot/paper-writing-prompt.md
4. Save Copilot outputs into the expected report and paper files.
5. Use the auto-review-loop skill to continue advancing rounds after the first review.

## Expected Outputs

- state/pipeline-state.json
- state/REVIEW_STATE.json
- reports/copilot/*.md
- reports/IDEA_REPORT.md
- reports/NARRATIVE_REPORT.md
- reports/PAPER_PLAN.md
- paper/main.tex

## Notes

- This is a preparation skill, not a one-shot autonomous executor.
- The heavy lifting remains in the existing local scripts and prompt templates.
