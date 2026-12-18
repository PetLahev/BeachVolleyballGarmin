<#
.SYNOPSIS
    Builds distributable versions of the BeachVolleyball Connect IQ app.

.DESCRIPTION
    sideload  One .prg for a single watch, to copy to GARMIN\Apps over USB
              (testers, see docs/INSTALACE.md). Default device: fr965.
    beta      .iq package with the BETA app id, for "Beta App" upload on the
              Connect IQ developer portal (see docs/RELEASE.md).
    store     .iq package with the production app id, for the real release.

    Output goes to bin\release\.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\build.ps1 sideload -Device fr965
    powershell -ExecutionPolicy Bypass -File tools\build.ps1 beta
    powershell -ExecutionPolicy Bypass -File tools\build.ps1 store
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet('sideload', 'beta', 'store')]
    [string]$Target,

    [string]$Device = 'fr965',

    # Developer key used to sign the build (same key for every upload!)
    [string]$Key = $(if ($env:CIQ_DEVELOPER_KEY) { $env:CIQ_DEVELOPER_KEY } else { Join-Path $env:USERPROFILE 'Garmin SDK Manager\developer_key' })
)

$ErrorActionPreference = 'Stop'

# Beta and production builds must have different app ids, otherwise the
# portal treats the beta as an update of the store app. Keep this id stable:
# every beta upload must reuse it.
$BetaAppId = 'b66dd847-67bb-467b-9fd9-ad6e9b5380b6'

$root   = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'bin\release'
$utf8   = New-Object System.Text.UTF8Encoding($false)

# SDK selected in the Connect IQ SDK Manager
$sdkCfg = Join-Path $env:APPDATA 'Garmin\ConnectIQ\current-sdk.cfg'
if (-not (Test-Path $sdkCfg)) { throw "Connect IQ SDK not found ($sdkCfg). Install it with the SDK Manager." }
$monkeyc = Join-Path ((Get-Content $sdkCfg -Raw).Trim()) 'bin\monkeyc.bat'
if (-not (Test-Path $Key)) { throw "Developer key not found: $Key (pass -Key or set CIQ_DEVELOPER_KEY)" }

$manifest = [xml](Get-Content (Join-Path $root 'manifest.xml') -Raw -Encoding UTF8)
$version  = $manifest.manifest.application.version
New-Item -ItemType Directory -Force $outDir | Out-Null

Push-Location $root
try {
    switch ($Target) {
        'sideload' {
            $out = Join-Path $outDir "BeachVolleyball-$Device.prg"
            & $monkeyc -f monkey.jungle -d $Device -r -o $out -y $Key
        }
        'store' {
            $out = Join-Path $outDir "BeachVolleyball-$version.iq"
            & $monkeyc -f monkey.jungle -e -r -o $out -y $Key
        }
        'beta' {
            # monkeyc cannot override the manifest from a second jungle file,
            # so generate a beta manifest + a jungle copy that points to it.
            $betaDir = Join-Path $root 'bin\beta'
            New-Item -ItemType Directory -Force $betaDir | Out-Null
            $prodId = $manifest.manifest.application.id
            $betaManifest = (Get-Content (Join-Path $root 'manifest.xml') -Raw -Encoding UTF8).Replace("id=`"$prodId`"", "id=`"$BetaAppId`"")
            [IO.File]::WriteAllText((Join-Path $betaDir 'manifest.xml'), $betaManifest, $utf8)

            $jungle = (Get-Content (Join-Path $root 'monkey.jungle') -Raw) -replace '(?m)^project\.manifest\s*=.*$', 'project.manifest = bin/beta/manifest.xml'
            $betaJungle = Join-Path $root 'monkey-beta.jungle'   # must sit next to monkey.jungle (relative paths)
            [IO.File]::WriteAllText($betaJungle, $jungle, $utf8)
            try {
                $out = Join-Path $outDir "BeachVolleyball-$version-beta.iq"
                & $monkeyc -f monkey-beta.jungle -e -r -o $out -y $Key
            } finally {
                Remove-Item $betaJungle -ErrorAction SilentlyContinue
            }
        }
    }
    if ($LASTEXITCODE -ne 0) { throw "monkeyc failed (exit code $LASTEXITCODE)" }
    Write-Host ""
    Write-Host "Built: $out" -ForegroundColor Green
    if ($Target -ne 'sideload') { Write-Host "Version $version - the portal rejects a version number it has already seen; bump it in manifest.xml for every upload." }
} finally {
    Pop-Location
}
