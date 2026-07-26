[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$Force,
    [string]$SignalRgbRoot = (Join-Path $env:LOCALAPPDATA 'VortxEngine'),
    [string]$UserPluginDirectory = (
        Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WhirlwindFX\Plugins'
    )
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-LatestSignalRgbApp {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Root
    )

    if (-not (Test-Path -LiteralPath $Root)) {
        throw "SignalRGB installation root was not found: $Root"
    }

    $candidates = foreach ($directory in Get-ChildItem -LiteralPath $Root -Directory -Filter 'app-*') {
        $versionText = $directory.Name -replace '^app-', ''
        try {
            $version = [version]$versionText
        }
        catch {
            continue
        }

        $pluginPath = Join-Path $directory.FullName 'Signal-x64\Plugins\Sinowealth\Sinowealth_Keyboard_Controller.js'
        if (Test-Path -LiteralPath $pluginPath) {
            [pscustomobject]@{
                Version    = $version
                PluginPath = $pluginPath
            }
        }
    }

    $latest = $candidates | Sort-Object Version -Descending | Select-Object -First 1
    if (-not $latest) {
        throw 'No compatible SignalRGB Sinowealth keyboard plugin was found.'
    }

    return $latest
}

$signalRgb = Get-LatestSignalRgbApp -Root $SignalRgbRoot
$sourcePlugin = $signalRgb.PluginPath
$destinationPlugin = Join-Path $UserPluginDirectory 'Sinowealth_Keyboard_Controller.js'

$sourceText = [System.IO.File]::ReadAllText($sourcePlugin)
if ($sourceText -match '(?s)\b173\s*:\s*\{.*?name\s*:\s*"LANGTU T99"') {
    Write-Host "SignalRGB $($signalRgb.Version) already contains LANGTU T99 support."
    return
}

if (Test-Path -LiteralPath $destinationPlugin) {
    $existingText = [System.IO.File]::ReadAllText($destinationPlugin)
    if ($existingText -match '(?s)\b173\s*:\s*\{.*?name\s*:\s*"LANGTU T99"') {
        Write-Host "LANGTU T99 support is already installed: $destinationPlugin"
        return
    }

    if (-not $Force) {
        throw @"
A Sinowealth user plugin already exists and may contain unrelated custom work:
$destinationPlugin

Review the included patch and merge it manually, or rerun with -Force to move
the existing file into a timestamped backup before installing.
"@
    }
}

$newline = if ($sourceText.Contains("`r`n")) { "`r`n" } else { "`n" }
$anchorLines = @(
    "`t`t`t164: {",
    "`t`t`t`tname: `"AULA F99`",",
    "`t`t`t`timage: `"https://assets.signalrgb.com/devices/brands/aula/keyboards/f99.png`",",
    "`t`t`t`tlayout:`t`"F99`"",
    "`t`t`t},"
)
$anchor = $anchorLines -join $newline

if (-not $sourceText.Contains($anchor)) {
    throw @"
This SignalRGB version has an unexpected Sinowealth plugin layout.
No files were changed. Apply the patch manually or open an issue with the
SignalRGB version and the relevant LEDLibrary section.
"@
}

$entryLines = @(
    "`t`t`t173: {",
    "`t`t`t`tname: `"LANGTU T99`",",
    "`t`t`t`timage: `"https://assets.signalrgb.com/devices/brands/aula/keyboards/f99.png`",",
    "`t`t`t`tlayout:`t`"F99`"",
    "`t`t`t},"
)
$entry = $entryLines -join $newline
$patchedText = $sourceText.Replace($anchor, $anchor + $newline + $entry)

if (-not $patchedText.Contains('name: "LANGTU T99"')) {
    throw 'Patch verification failed before writing. No files were changed.'
}

if ($PSCmdlet.ShouldProcess($destinationPlugin, 'Install LANGTU T99 SignalRGB user plugin')) {
    New-Item -ItemType Directory -Path $UserPluginDirectory -Force | Out-Null

    if (Test-Path -LiteralPath $destinationPlugin) {
        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $backupDirectory = Join-Path (Split-Path -Parent $UserPluginDirectory) 'Plugins-backup'
        $backupPlugin = Join-Path $backupDirectory "Sinowealth_Keyboard_Controller.js.$timestamp.bak"
        New-Item -ItemType Directory -Path $backupDirectory -Force | Out-Null
        Move-Item -LiteralPath $destinationPlugin -Destination $backupPlugin
        Write-Host "Existing user plugin backed up to: $backupPlugin"
    }

    $temporaryPlugin = "$destinationPlugin.tmp-$PID"
    [System.IO.File]::WriteAllText(
        $temporaryPlugin,
        $patchedText,
        [System.Text.UTF8Encoding]::new($false)
    )
    Move-Item -LiteralPath $temporaryPlugin -Destination $destinationPlugin

    $writtenText = [System.IO.File]::ReadAllText($destinationPlugin)
    if ($writtenText -notmatch '(?s)\b173\s*:\s*\{.*?name\s*:\s*"LANGTU T99"') {
        throw "The installed plugin failed read-back verification: $destinationPlugin"
    }

    Write-Host "Installed LANGTU T99 support for SignalRGB $($signalRgb.Version)."
    Write-Host "User plugin: $destinationPlugin"
    Write-Host 'Close OemDrv.exe and restart SignalRGB to load the plugin.'
}
