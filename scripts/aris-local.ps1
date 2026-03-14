param(
    [Parameter(Position = 0)]
    [ValidateSet('init', 'idea-discovery', 'experiment-runner', 'result-analysis', 'auto-review-loop', 'paper-writing', 'research-pipeline')]
    [string]$Command = 'init',

    [string]$Topic,
    [string]$NarrativeFile = 'reports/NARRATIVE_REPORT.md',
    [string]$ExperimentName = 'pilot-experiment',
    [string]$ExperimentCommand = '',
    [string]$ResultPath = 'experiments/results',
    [int]$MaxRounds = 4,
    [double]$PositiveThreshold = 6.0,
    [switch]$AdvanceRound,
    [Nullable[double]]$LastScore,
    [string[]]$ActionItem = @()
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

function Get-RootPath {
    return Get-WorkspaceRoot
}

function Get-NormalizedActionItems {
    $normalized = @()

    foreach ($item in @($ActionItem)) {
        foreach ($part in ($item -split ',')) {
            $trimmed = $part.Trim()
            if ($trimmed) {
                $normalized += $trimmed
            }
        }
    }

    return $normalized
}

function Invoke-Init {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles
    if ($Topic) {
        Reset-ReviewState -Topic $Topic -MaxRounds $MaxRounds -PositiveThreshold $PositiveThreshold
    }
    Update-PipelineState -Stage 'initialized' -Topic $Topic

    Write-Host 'Workspace initialized.'
    Write-Host 'Next command: idea-discovery, experiment-runner, result-analysis, auto-review-loop, or paper-writing.'
}

function Invoke-IdeaDiscovery {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles

    if (-not $Topic) {
        throw 'The idea-discovery command requires -Topic.'
    }

    $root = Get-RootPath
    $material = Get-LocalMaterialSummary
    $promptTemplate = Read-TextFile -Path (Join-Path $root 'prompts/idea-discovery.md')
    $promptPath = Join-Path $root 'reports/copilot/idea-discovery-prompt.md'
    $literaturePath = Join-Path $root 'notes/LITERATURE_SUMMARY.md'
    $ideaReportPath = Join-Path $root 'reports/IDEA_REPORT.md'

    if (-not (Test-Path -LiteralPath $literaturePath)) {
        Set-Content -LiteralPath $literaturePath -Value "# Literature Summary`n`nTopic: $Topic`n"
    }

    $prompt = @"
$promptTemplate

## Runtime Context

- Topic: $Topic
- Local PDFs in papers/: $($material.PdfCount)
- Local text files in papers/: $($material.TextCount)
- Notes in notes/: $($material.NoteCount)

## Output Targets

- Update notes/LITERATURE_SUMMARY.md
- Update reports/IDEA_REPORT.md
- If needed, add notes for rejected ideas under reports/IDEA_REPORT.md
"@

    Write-TextFile -Path $promptPath -Content $prompt
    Update-PipelineState -Stage 'idea-discovery-prepared' -Topic $Topic

    Write-Host "Prompt bundle created: $promptPath"
    Write-Host "Use Copilot Chat with the prompt, then save outputs to $literaturePath and $ideaReportPath"
}

function Invoke-ExperimentRunner {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles

    if (-not $Topic) {
        throw 'The experiment-runner command requires -Topic.'
    }

    $root = Get-RootPath
    $safeExperimentName = $ExperimentName.ToLower() -replace '[^a-z0-9-]+', '-'
    $runDir = Join-Path $root "experiments/runs/$safeExperimentName"
    Ensure-Directory -Path $runDir

    $runbookPath = Join-Path $runDir 'RUNBOOK.md'
    $statusPath = Join-Path $runDir 'STATUS.json'
    $promptTemplate = Read-TextFile -Path (Join-Path $root 'prompts/experiment-runner.md')
    $promptPath = Join-Path $root 'reports/copilot/experiment-runner-prompt.md'
    $planPath = Join-Path $root 'experiments/EXPERIMENT_PLAN.md'

    if (-not (Test-Path -LiteralPath $runbookPath)) {
        Set-Content -LiteralPath $runbookPath -Value "# Runbook`n`n## Experiment`n`n- Name: $safeExperimentName`n- Topic: $Topic`n"
    }

    if (-not (Test-Path -LiteralPath $statusPath)) {
        $status = [PSCustomObject]@{
            experiment_name = $safeExperimentName
            topic = $Topic
            status = 'planned'
            command = $ExperimentCommand
            result_path = $ResultPath
            last_updated = (Get-Date).ToString('s')
        }
        Write-JsonFile -Value $status -Path $statusPath
    }

    $prompt = @"
$promptTemplate

## Runtime Context

- Topic: $Topic
- Experiment name: $safeExperimentName
- Suggested result path: $ResultPath
- Existing plan file: experiments/EXPERIMENT_PLAN.md
- Runbook file: experiments/runs/$safeExperimentName/RUNBOOK.md
- Status file: experiments/runs/$safeExperimentName/STATUS.json
- Existing command: $(if ($ExperimentCommand) { $ExperimentCommand } else { '[not provided]' })

## Output Targets

- Update experiments/EXPERIMENT_PLAN.md
- Update experiments/runs/$safeExperimentName/RUNBOOK.md
- Update experiments/runs/$safeExperimentName/STATUS.json
- If the command is ready, provide the exact shell command to run
"@

    Write-TextFile -Path $promptPath -Content $prompt
    Update-PipelineState -Stage 'experiment-runner-prepared' -Topic $Topic

    Write-Host "Prompt bundle created: $promptPath"
    Write-Host "Runbook file: $runbookPath"
}

function Invoke-ResultAnalysis {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles

    if (-not $Topic) {
        throw 'The result-analysis command requires -Topic.'
    }

    $root = Get-RootPath
    $promptTemplate = Read-TextFile -Path (Join-Path $root 'prompts/result-analysis.md')
    $promptPath = Join-Path $root 'reports/copilot/result-analysis-prompt.md'
    $analysisPath = Join-Path $root 'reports/analysis/RESULT_ANALYSIS.md'

    $prompt = @"
$promptTemplate

## Runtime Context

- Topic: $Topic
- Result path to inspect: $ResultPath
- Analysis output file: reports/analysis/RESULT_ANALYSIS.md
- Narrative file to update if needed: reports/NARRATIVE_REPORT.md

## Output Targets

- Update reports/analysis/RESULT_ANALYSIS.md
- If needed, update reports/NARRATIVE_REPORT.md with evidence-backed framing changes
- Identify what should be fed back into the next review round
"@

    Write-TextFile -Path $promptPath -Content $prompt
    Update-PipelineState -Stage 'result-analysis-prepared' -Topic $Topic

    Write-Host "Prompt bundle created: $promptPath"
    Write-Host "Analysis file: $analysisPath"
}

function Invoke-AutoReviewLoop {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles

    if (-not $Topic) {
        throw 'The auto-review-loop command requires -Topic.'
    }

    $root = Get-RootPath
    $statePath = Get-ReviewStatePath
    $state = Read-JsonFile -Path $statePath

    if ($null -eq $state) {
        throw 'REVIEW_STATE.json is missing.'
    }

    if (-not $state.current_round) {
        $state.current_round = 1
    }

    if (-not $state.max_rounds) {
        $state.max_rounds = $MaxRounds
    }

    if (-not $state.positive_threshold) {
        $state.positive_threshold = $PositiveThreshold
    }

    if ($AdvanceRound) {
        if ($null -eq $LastScore) {
            throw 'The -AdvanceRound option requires -LastScore.'
        }

        $normalizedActionItems = Get-NormalizedActionItems

        $historyEntry = [PSCustomObject]@{
            round = [int]$state.current_round
            score = [double]$LastScore
            action_items = @($normalizedActionItems)
            recorded_at = (Get-Date).ToString('s')
        }

        $state.history = @($state.history) + @($historyEntry)
        $state.last_score = [double]$LastScore
        $state.action_items = @($normalizedActionItems)

        if ([double]$LastScore -ge [double]$state.positive_threshold) {
            $state.status = 'accepted'
            $state.last_updated = (Get-Date).ToString('s')
            Write-JsonFile -Value $state -Path $statePath
            Update-PipelineState -Stage 'auto-review-loop-complete' -Topic $Topic
            Write-Host 'Review loop stopped: positive threshold reached.'
            return
        }

        if ([int]$state.current_round -ge [int]$state.max_rounds) {
            $state.status = 'max-rounds-reached'
            $state.last_updated = (Get-Date).ToString('s')
            Write-JsonFile -Value $state -Path $statePath
            Update-PipelineState -Stage 'auto-review-loop-stopped' -Topic $Topic
            Write-Host 'Review loop stopped: maximum rounds reached.'
            return
        }

        $state.current_round = [int]$state.current_round + 1
    }

    $round = [int]$state.current_round
    $roundLabel = '{0:D2}' -f $round
    $roundReportPath = Join-Path $root "reports/review/ROUND_$roundLabel.md"
    $promptPath = Join-Path $root "reports/copilot/review-round-$roundLabel-prompt.md"
    $promptTemplate = Read-TextFile -Path (Join-Path $root 'prompts/research-review.md')

    if (-not (Test-Path -LiteralPath $roundReportPath)) {
        $roundTemplate = @"
# Review Round $roundLabel

## Score

- score:
- confidence:

## Defects

- Critical:
- Major:
- Minor:

## Minimum Fix Set

1.
2.
3.

## Experiment Decision

- Need new experiment:
- Reason:
- Expected runtime:

## Narrative Changes

-

## Evidence Reviewed

-
"@
        Write-TextFile -Path $roundReportPath -Content $roundTemplate
    }

    $prompt = @"
$promptTemplate

## Runtime Context

- Topic: $Topic
- Current round: $round / $($state.max_rounds)
- Positive threshold: $($state.positive_threshold)

## Read Before Reviewing

- reports/IDEA_REPORT.md
- reports/NARRATIVE_REPORT.md
- state/REVIEW_STATE.json
- reports/review/ROUND_$roundLabel.md
- experiments/ and reports/ for new evidence

## Output Targets

- Fill reports/review/ROUND_$roundLabel.md
- Update state/REVIEW_STATE.json with latest score, action items, and status
- If needed, update reports/NARRATIVE_REPORT.md with reframed claims
"@

    Write-TextFile -Path $promptPath -Content $prompt

    $state.topic = $Topic
    $state.status = 'awaiting_review'
    $state.last_updated = (Get-Date).ToString('s')
    Write-JsonFile -Value $state -Path $statePath
    Update-PipelineState -Stage 'auto-review-loop-prepared' -Topic $Topic

    Write-Host "Prompt bundle created: $promptPath"
    Write-Host "Round report file: $roundReportPath"
}

function Invoke-PaperWriting {
    Ensure-WorkspaceStructure
    Ensure-DefaultFiles

    $root = Get-RootPath
    $narrativePath = Join-Path $root $NarrativeFile
    $promptTemplate = Read-TextFile -Path (Join-Path $root 'prompts/paper-writing.md')
    $promptPath = Join-Path $root 'reports/copilot/paper-writing-prompt.md'

    if (-not (Test-Path -LiteralPath $narrativePath)) {
        throw "Narrative file not found: $narrativePath"
    }

    $prompt = @"
$promptTemplate

## Runtime Context

- Narrative file: $NarrativeFile
- Paper directory: paper/

## Output Targets

- Update reports/PAPER_PLAN.md
- Create or update paper/main.tex
- Create or update paper/figures-plan.md
- Keep all claims grounded in reports/NARRATIVE_REPORT.md
"@

    if (-not (Test-Path -LiteralPath (Join-Path $root 'reports/PAPER_PLAN.md'))) {
        Set-Content -LiteralPath (Join-Path $root 'reports/PAPER_PLAN.md') -Value "# Paper Plan`n"
    }

    if (-not (Test-Path -LiteralPath (Join-Path $root 'paper/main.tex'))) {
        Set-Content -LiteralPath (Join-Path $root 'paper/main.tex') -Value "% Main LaTeX draft`n"
    }

    if (-not (Test-Path -LiteralPath (Join-Path $root 'paper/figures-plan.md'))) {
        Set-Content -LiteralPath (Join-Path $root 'paper/figures-plan.md') -Value "# Figures Plan`n"
    }

    Write-TextFile -Path $promptPath -Content $prompt
    Update-PipelineState -Stage 'paper-writing-prepared' -Topic $Topic

    Write-Host "Prompt bundle created: $promptPath"
    Write-Host 'Use Copilot Chat to produce the paper plan, figures plan, and LaTeX draft.'
}

function Invoke-ResearchPipeline {
    if (-not $Topic) {
        throw 'The research-pipeline command requires -Topic.'
    }

    Invoke-Init
    Reset-ReviewState -Topic $Topic -MaxRounds $MaxRounds -PositiveThreshold $PositiveThreshold
    Invoke-IdeaDiscovery
    Invoke-ExperimentRunner
    Invoke-ResultAnalysis
    Invoke-AutoReviewLoop
    Invoke-PaperWriting
    Update-PipelineState -Stage 'research-pipeline-prepared' -Topic $Topic
}

switch ($Command) {
    'init' { Invoke-Init }
    'idea-discovery' { Invoke-IdeaDiscovery }
    'experiment-runner' { Invoke-ExperimentRunner }
    'result-analysis' { Invoke-ResultAnalysis }
    'auto-review-loop' { Invoke-AutoReviewLoop }
    'paper-writing' { Invoke-PaperWriting }
    'research-pipeline' { Invoke-ResearchPipeline }
}
