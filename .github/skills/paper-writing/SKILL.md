---
name: paper-writing
description: 'Draft a paper from local research artifacts. Use when you want a claims-evidence matrix, paper outline, figures plan, LaTeX draft, or a local Copilot replacement for ARIS workflow 3.'
argument-hint: 'optional narrative report path'
user-invocable: true
---

# Paper Writing

Use this skill when the user wants to turn local research outputs into a paper plan, figures plan, and LaTeX draft.

## Triggers

- paper writing
- write the paper
- create paper outline
- claims evidence matrix
- draft LaTeX
- workflow 3

## Procedure

1. Confirm the narrative report path if the user is not using the default reports/NARRATIVE_REPORT.md.
2. Run [the wrapper script](./scripts/run.ps1) to generate the paper-writing prompt bundle and starter files.
3. Read reports/copilot/paper-writing-prompt.md.
4. Use GitHub Copilot Chat to update reports/PAPER_PLAN.md, paper/figures-plan.md, and paper/main.tex.
5. Keep all major claims grounded in reports/NARRATIVE_REPORT.md.

## Expected Inputs

- reports/NARRATIVE_REPORT.md or an alternate narrative file
- experiments/ outputs summarized in the narrative report

## Expected Outputs

- reports/PAPER_PLAN.md
- paper/figures-plan.md
- paper/main.tex
- state/pipeline-state.json

## Notes

- This skill prepares the drafting stage. It does not replace local LaTeX compilation or manual citation verification.
