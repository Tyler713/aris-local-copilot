param(
    [string]$NarrativeFile = 'reports/NARRATIVE_REPORT.md'
)

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')
$scriptPath = Join-Path $root 'scripts\aris-local.ps1'

powershell -ExecutionPolicy Bypass -File $scriptPath paper-writing -NarrativeFile $NarrativeFile
