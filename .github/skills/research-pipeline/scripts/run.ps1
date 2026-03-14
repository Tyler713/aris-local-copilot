param(
    [Parameter(Mandatory = $true)]
    [string]$Topic
)

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')
$scriptPath = Join-Path $root 'scripts\aris-local.ps1'

powershell -ExecutionPolicy Bypass -File $scriptPath research-pipeline -Topic $Topic
