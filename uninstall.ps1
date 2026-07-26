[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$Force,
    [string]$UserPluginDirectory = (
        Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WhirlwindFX\Plugins'
    )
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$whirlwindDirectory = Split-Path -Parent $UserPluginDirectory
$plugin = Join-Path $UserPluginDirectory 'Sinowealth_Keyboard_Controller.js'

if (-not (Test-Path -LiteralPath $plugin)) {
    Write-Host 'No Sinowealth user plugin is installed.'
    return
}

$pluginText = [System.IO.File]::ReadAllText($plugin)
if (
    -not $Force -and
    $pluginText -notmatch '(?s)\b173\s*:\s*\{.*?name\s*:\s*"LANGTU T99"'
) {
    throw @"
The user plugin does not contain the LANGTU T99 marker and may be unrelated.
No file was moved. Use -Force only after reviewing the file.
"@
}

$disabledDirectory = Join-Path $whirlwindDirectory 'Plugins-disabled'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$disabledPlugin = Join-Path $disabledDirectory "Sinowealth_Keyboard_Controller.js.disabled-$timestamp"

if ($PSCmdlet.ShouldProcess($plugin, "Move user plugin to $disabledPlugin")) {
    New-Item -ItemType Directory -Path $disabledDirectory -Force | Out-Null
    Move-Item -LiteralPath $plugin -Destination $disabledPlugin
    Write-Host "User plugin disabled and preserved at: $disabledPlugin"
    Write-Host 'Restart SignalRGB to return to its built-in Sinowealth plugin.'
}
