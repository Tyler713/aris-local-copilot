param(
    [Parameter(Mandatory = $true)]
    [string]$Topic,
    [string]$ResultPath = 'experiments/results'
)

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')
$scriptPath = Join-Path $root 'scripts\aris-local.ps1'

powershell -ExecutionPolicy Bypass -File $scriptPath result-analysis -Topic $Topic -ResultPath $ResultPath
