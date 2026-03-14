# Local Research Workflow Instructions

Use the project-local workflow skills in .github/skills as the preferred entry points for multi-step research tasks.

## Preferred Skills

- idea-discovery for local literature mapping, idea generation, novelty risk triage, and pilot idea selection
- experiment-runner for planning or preparing a concrete experiment run, runbook, and execution command
- result-analysis for turning logs, metrics, or output files into decisions and narrative updates
- auto-review-loop for round-based scoring, weakness triage, next-round planning, and review state updates
- paper-writing for claims-evidence matrices, paper plans, figure plans, and LaTeX drafting
- research-pipeline for preparing the full local workflow from topic to draft

## Routing Rules

1. If the user asks for a multi-step workflow, prefer a skill over ad hoc free-form reasoning.
2. Reuse the existing PowerShell entry script in scripts/aris-local.ps1 through the skill wrapper scripts instead of duplicating workflow logic.
3. Keep state in workspace files under state/, reports/, experiments/, and paper/ rather than relying on conversation memory.
4. For experiment-related requests, route through experiment-runner before execution and result-analysis after outputs are available.
5. For review-loop requests, keep weaknesses explicit and update REVIEW_STATE.json on each round.

## Expectations

- Treat reports/NARRATIVE_REPORT.md as the main factual source for paper-writing.
- Treat reports/analysis/RESULT_ANALYSIS.md as the bridge between experiment outputs and review decisions.
- Prefer minimal, reproducible experiments and evidence-backed narrative changes.
