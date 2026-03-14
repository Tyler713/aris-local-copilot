---
name: idea-discovery
description: 'Generate and rank research ideas from local papers and notes. Use when you want idea discovery, literature mapping, topic exploration, novelty risk triage, pilot idea selection, or a local Copilot replacement for ARIS workflow 1.'
argument-hint: 'topic or research direction'
user-invocable: true
---

# Idea Discovery

Use this skill when the user wants to explore a research direction, summarize local literature, generate candidate ideas, rank ideas, or prepare a pilot shortlist.

## Triggers

- idea discovery
- brainstorm research ideas
- literature survey
- map local papers
- novelty risk
- rank candidate ideas
- workflow 1

## Procedure

1. Confirm the research topic or direction.
2. Run [the wrapper script](./scripts/run.ps1) to prepare the local workspace state and generate the Copilot prompt bundle.
3. Read the generated prompt bundle in reports/copilot/idea-discovery-prompt.md.
4. Use GitHub Copilot Chat to produce or refine notes/LITERATURE_SUMMARY.md and reports/IDEA_REPORT.md.
5. Keep rejected ideas and uncertainty notes in reports/IDEA_REPORT.md.

## Expected Inputs

- papers/ with local PDFs or extracted text
- notes/ with summaries, snippets, or prior analysis

## Expected Outputs

- notes/LITERATURE_SUMMARY.md
- reports/IDEA_REPORT.md
- state/pipeline-state.json

## Notes

- This skill uses the existing local pipeline script instead of re-implementing workflow logic.
- Prefer evidence-backed gaps over speculative novelty claims.
