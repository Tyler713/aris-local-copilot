---
name: experiment-runner
description: 'Plan and prepare a concrete experiment run from local research context. Use when you want an experiment question, runbook, execution command, metrics plan, success criteria, or a supporting skill for the middle loop between review and analysis.'
argument-hint: 'topic or experiment target'
user-invocable: true
---

# Experiment Runner

Use this skill when the user needs to prepare a concrete experiment after an idea-selection or review step.

## Triggers

- run experiment
- prepare experiment
- design ablation
- define metrics
- generate runbook
- middle loop

## Procedure

1. Confirm the topic and experiment target.
2. Run [the wrapper script](./scripts/run.ps1) to prepare the experiment prompt bundle, runbook, and status file.
3. Read reports/copilot/experiment-runner-prompt.md.
4. Use GitHub Copilot Chat to update experiments/EXPERIMENT_PLAN.md and the runbook under experiments/runs/<name>/RUNBOOK.md.
5. If the command is sufficiently specified, keep it in the runbook and status file for execution.

## Expected Outputs

- experiments/EXPERIMENT_PLAN.md
- experiments/runs/<name>/RUNBOOK.md
- experiments/runs/<name>/STATUS.json
- reports/copilot/experiment-runner-prompt.md
