---
name: result-analysis
description: 'Analyze local experiment outputs and convert them into research decisions. Use when you want metric interpretation, hypothesis assessment, confounder checks, narrative updates, or a supporting skill for the middle loop between experiment execution and review.'
argument-hint: 'topic and optional result path'
user-invocable: true
---

# Result Analysis

Use this skill when the user already has logs, metrics, or output files and wants to decide what they mean for the next research step.

## Triggers

- analyze results
- interpret metrics
- check hypothesis
- summarize experiment outputs
- update narrative from results
- middle loop

## Procedure

1. Confirm the topic and result path.
2. Run [the wrapper script](./scripts/run.ps1) to prepare the analysis prompt bundle.
3. Read reports/copilot/result-analysis-prompt.md.
4. Use GitHub Copilot Chat to update reports/analysis/RESULT_ANALYSIS.md.
5. If the evidence changes the story, update reports/NARRATIVE_REPORT.md and feed the result back into auto-review-loop.

## Expected Outputs

- reports/analysis/RESULT_ANALYSIS.md
- reports/copilot/result-analysis-prompt.md
- reports/NARRATIVE_REPORT.md when reframing is needed
