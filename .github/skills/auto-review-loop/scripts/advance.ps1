param(
    [Parameter(Mandatory = $true)]
    [string]$Topic,
    [Parameter(Mandatory = $true)]
    [double]$LastScore,
    [string[]]$ActionItem = @()
)

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')
$scriptPath = Join-Path $root 'scripts\aris-local.ps1'

powershell -ExecutionPolicy Bypass -File $scriptPath auto-review-loop -Topic $Topic -AdvanceRound -LastScore $LastScore -ActionItem $ActionItem
