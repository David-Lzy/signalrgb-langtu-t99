[CmdletBinding()]
param(
    [string]$FixturePlugin
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$testRun = Join-Path (Join-Path $project '.test-work') ([guid]::NewGuid().ToString('N'))
$fakeSignalRoot = Join-Path $testRun 'VortxEngine'
$fakePluginDirectory = Join-Path $fakeSignalRoot 'app-2.5.72\Signal-x64\Plugins\Sinowealth'
$fakeUserPluginDirectory = Join-Path $testRun 'Documents\WhirlwindFX\Plugins'
$installedPlugin = Join-Path $fakeUserPluginDirectory 'Sinowealth_Keyboard_Controller.js'

if (-not $FixturePlugin) {
    $vortxRoot = Join-Path $env:LOCALAPPDATA 'VortxEngine'
    $fixtures = foreach ($directory in Get-ChildItem -LiteralPath $vortxRoot -Directory -Filter 'app-*') {
        $versionText = $directory.Name -replace '^app-', ''
        try {
            $version = [version]$versionText
        }
        catch {
            continue
        }

        $candidate = Join-Path $directory.FullName (
            'Signal-x64\Plugins\Sinowealth\Sinowealth_Keyboard_Controller.js'
        )
        if (Test-Path -LiteralPath $candidate) {
            [pscustomobject]@{
                Version = $version
                Path    = $candidate
            }
        }
    }
    $fixture = $fixtures | Sort-Object Version -Descending | Select-Object -First 1
    if (-not $fixture) {
        throw 'No installed SignalRGB Sinowealth plugin is available as a test fixture.'
    }
    $FixturePlugin = $fixture.Path
}

if (-not (Test-Path -LiteralPath $FixturePlugin)) {
    throw "SignalRGB test fixture was not found: $FixturePlugin"
}

New-Item -ItemType Directory -Path $fakePluginDirectory -Force | Out-Null
Copy-Item -LiteralPath $FixturePlugin -Destination (
    Join-Path $fakePluginDirectory 'Sinowealth_Keyboard_Controller.js'
)

& (Join-Path $project 'install.ps1') `
    -SignalRgbRoot $fakeSignalRoot `
    -UserPluginDirectory $fakeUserPluginDirectory

$installedText = [System.IO.File]::ReadAllText($installedPlugin)
if ($installedText -notmatch '(?s)\b173\s*:\s*\{.*?name\s*:\s*"LANGTU T99"') {
    throw 'Install test failed: LANGTU T99 mapping was not written.'
}
Write-Host 'Install read-back: PASS'

& (Join-Path $project 'install.ps1') `
    -SignalRgbRoot $fakeSignalRoot `
    -UserPluginDirectory $fakeUserPluginDirectory
Write-Host 'Idempotent second install: PASS'

& (Join-Path $project 'uninstall.ps1') `
    -UserPluginDirectory $fakeUserPluginDirectory

if (Test-Path -LiteralPath $installedPlugin) {
    throw 'Uninstall test failed: the active user plugin was not moved.'
}

$disabledDirectory = Join-Path $testRun 'Documents\WhirlwindFX\Plugins-disabled'
$disabledPlugins = @(Get-ChildItem -LiteralPath $disabledDirectory -File)
if ($disabledPlugins.Count -ne 1) {
    throw 'Uninstall test failed: expected exactly one recoverable disabled plugin.'
}
Write-Host 'Recoverable uninstall: PASS'
Write-Host "Ignored test artifacts: $testRun"
