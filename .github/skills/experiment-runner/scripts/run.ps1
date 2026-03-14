param(
    [Parameter(Mandatory = $true)]
    [string]$Topic,
    [string]$ExperimentName = 'pilot-experiment',
    [string]$ExperimentCommand = '',
    [string]$ResultPath = 'experiments/results'
)

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')
$scriptPath = Join-Path $root 'scripts\aris-local.ps1'

$arguments = @(
    '-ExecutionPolicy', 'Bypass',
    '-File', $scriptPath,
    'experiment-runner',
    '-Topic', $Topic,
    '-ExperimentName', $ExperimentName,
    '-ResultPath', $ResultPath
)

if ($ExperimentCommand) {
    $arguments += @('-ExperimentCommand', $ExperimentCommand)
}

& powershell @arguments
