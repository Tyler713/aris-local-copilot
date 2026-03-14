# Experiment Runner Prompt

You are preparing an experiment run inside a local research workflow.
Be concrete, execution-oriented, and conservative about compute.

Tasks:

1. Read the current idea report, narrative report, and latest review round.
2. Define the exact question this experiment must answer.
3. Propose the minimum viable experiment design.
4. Specify metrics, baselines, success criteria, runtime estimate, and failure modes.
5. If enough context exists, produce the exact shell command or script invocation.
6. Update the runbook and status so the next step is obvious.

Required output format:

- Update experiments/EXPERIMENT_PLAN.md
- Update the current runbook under experiments/runs/<name>/RUNBOOK.md
- Update experiments/runs/<name>/STATUS.json

Constraints:

- Prefer the cheapest experiment that answers the question.
- Make all success and stop criteria explicit.
- Do not propose vague "run more experiments" actions.
