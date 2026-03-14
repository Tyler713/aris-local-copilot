Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-WorkspaceRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
}

function Ensure-Directory {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path | Out-Null
    }
}

function Ensure-WorkspaceStructure {
    $root = Get-WorkspaceRoot
    $dirs = @(
        'papers',
        'notes',
        'experiments',
        'experiments/runs',
        'experiments/results',
        'reports',
        'reports/copilot',
        'reports/analysis',
        'reports/review',
        'paper',
        'state'
    )

    foreach ($dir in $dirs) {
        Ensure-Directory -Path (Join-Path $root $dir)
    }
}

function Initialize-FileFromTemplate {
    param(
        [Parameter(Mandatory = $true)]
        [string]$TargetPath,
        [Parameter(Mandatory = $true)]
        [string]$TemplatePath
    )

    if (-not (Test-Path -LiteralPath $TargetPath)) {
        Copy-Item -LiteralPath $TemplatePath -Destination $TargetPath
    }
}

function Read-JsonFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        return $null
    }

    return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}

function Write-JsonFile {
    param(
        [Parameter(Mandatory = $true)]
        [object]$Value,
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $json = $Value | ConvertTo-Json -Depth 10
    Set-Content -LiteralPath $Path -Value $json
}

function Get-LocalMaterialSummary {
    $root = Get-WorkspaceRoot
    $paperDir = Join-Path $root 'papers'
    $noteDir = Join-Path $root 'notes'
    $reportDir = Join-Path $root 'reports'

    $pdfCount = @(Get-ChildItem -LiteralPath $paperDir -Filter '*.pdf' -File -ErrorAction SilentlyContinue).Count
    $textCount = @(Get-ChildItem -LiteralPath $paperDir -Include '*.txt','*.md' -File -Recurse -ErrorAction SilentlyContinue).Count
    $noteCount = @(Get-ChildItem -LiteralPath $noteDir -Include '*.md','*.txt' -File -Recurse -ErrorAction SilentlyContinue).Count
    $reportCount = @(Get-ChildItem -LiteralPath $reportDir -Include '*.md','*.json' -File -Recurse -ErrorAction SilentlyContinue).Count

    return [PSCustomObject]@{
        PdfCount = $pdfCount
        TextCount = $textCount
        NoteCount = $noteCount
        ReportCount = $reportCount
    }
}

function New-PipelineState {
    param(
        [string]$Topic = ''
    )

    return [PSCustomObject]@{
        topic = $Topic
        stage = 'initialized'
        last_updated = (Get-Date).ToString('s')
        checkpoints = @()
    }
}

function New-ReviewState {
    param(
        [string]$Topic = '',
        [int]$MaxRounds = 4,
        [double]$PositiveThreshold = 6.0
    )

    return [PSCustomObject]@{
        topic = $Topic
        status = 'initialized'
        current_round = 1
        max_rounds = $MaxRounds
        positive_threshold = $PositiveThreshold
        last_score = $null
        last_updated = (Get-Date).ToString('s')
        action_items = @()
        history = @()
    }
}

function Reset-ReviewState {
    param(
        [string]$Topic = '',
        [int]$MaxRounds = 4,
        [double]$PositiveThreshold = 6.0
    )

    Write-JsonFile -Value (New-ReviewState -Topic $Topic -MaxRounds $MaxRounds -PositiveThreshold $PositiveThreshold) -Path (Get-ReviewStatePath)
}

function Update-PipelineState {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Stage,
        [string]$Topic = ''
    )

    $root = Get-WorkspaceRoot
    $statePath = Join-Path $root 'state/pipeline-state.json'
    $state = Read-JsonFile -Path $statePath

    if ($null -eq $state) {
        $state = New-PipelineState -Topic $Topic
    }

    if ($Topic) {
        $state.topic = $Topic
    }

    $state.stage = $Stage
    $state.last_updated = (Get-Date).ToString('s')
    Write-JsonFile -Value $state -Path $statePath
}

function Write-TextFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    Set-Content -LiteralPath $Path -Value $Content
}

function Read-TextFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    return Get-Content -LiteralPath $Path -Raw
}

function Get-ReviewStatePath {
    $root = Get-WorkspaceRoot
    return (Join-Path $root 'state/REVIEW_STATE.json')
}

function Ensure-DefaultFiles {
    $root = Get-WorkspaceRoot
    Initialize-FileFromTemplate -TargetPath (Join-Path $root 'reports/IDEA_REPORT.md') -TemplatePath (Join-Path $root 'templates/IDEA_REPORT.md')
    Initialize-FileFromTemplate -TargetPath (Join-Path $root 'reports/NARRATIVE_REPORT.md') -TemplatePath (Join-Path $root 'templates/NARRATIVE_REPORT.md')
    Initialize-FileFromTemplate -TargetPath (Join-Path $root 'experiments/EXPERIMENT_PLAN.md') -TemplatePath (Join-Path $root 'templates/EXPERIMENT_PLAN.md')
    Initialize-FileFromTemplate -TargetPath (Join-Path $root 'reports/analysis/RESULT_ANALYSIS.md') -TemplatePath (Join-Path $root 'templates/RESULT_ANALYSIS.md')
    Initialize-FileFromTemplate -TargetPath (Get-ReviewStatePath) -TemplatePath (Join-Path $root 'templates/REVIEW_STATE.json')
}
