<#
.SYNOPSIS
    Syncs the shared Turn-1 system prompt across Antigravity (AGY), OpenCode, Pi,
    and mirrors AGENTS_CORE.md to Google Drive (Gemini_Research_Bridge) for Gemini Web/App.
.DESCRIPTION
    Canonical master: ENDO\CONTRACT\AGENTS_CORE.md + AGENTS_BRIDGE_WIN.md (when present).
    Falls back to Google Drive AGENTS_CORE.md or the public repo template if ENDO is absent.
    Writes one byte-for-byte identical file to AGY, OpenCode, and Pi with zero duplicate rules.
.EXAMPLE
    .\Sync-AgentPrompts.ps1
    .\Sync-AgentPrompts.ps1 -DryRun
#>
[CmdletBinding()]
param(
    [string]$CoreSource   = "",
    [string]$BridgeSource = "",
    [string]$DriveMirror  = "G:\My Drive\Gemini_Research_Bridge\AGENTS_CORE.md",
    [switch]$CoreOnly,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# Resolve CoreSource: ENDO private master -> Drive mirror -> repo public template
if (-not $CoreSource) {
    $candidates = @(
        (Join-Path $env:USERPROFILE "Documents\Default Project\ENDO\CONTRACT\AGENTS_CORE.md"),
        "C:\work\endo\CONTRACT\AGENTS_CORE.md",
        $DriveMirror,
        (Join-Path $PSScriptRoot "AGENTS_CORE.md")
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) { $CoreSource = $c; break }
    }
}
if (-not $CoreSource -or -not (Test-Path -LiteralPath $CoreSource)) {
    throw "Core prompt file not found."
}

# Resolve BridgeSource (Windows local bridge SOP) unless -CoreOnly
if (-not $CoreOnly -and -not $BridgeSource) {
    $bridgeCandidates = @(
        (Join-Path (Split-Path -Parent $CoreSource) "AGENTS_BRIDGE_WIN.md"),
        (Join-Path $env:USERPROFILE "Documents\Default Project\ENDO\CONTRACT\AGENTS_BRIDGE_WIN.md"),
        "C:\work\endo\CONTRACT\AGENTS_BRIDGE_WIN.md"
    )
    foreach ($b in $bridgeCandidates) {
        if ($b -and (Test-Path -LiteralPath $b)) { $BridgeSource = $b; break }
    }
}

$coreText = [System.IO.File]::ReadAllText($CoreSource, [System.Text.Encoding]::UTF8).TrimEnd()
$combinedText = $coreText

if (-not $CoreOnly -and $BridgeSource -and (Test-Path -LiteralPath $BridgeSource)) {
    $bridgeRaw = [System.IO.File]::ReadAllText($BridgeSource, [System.Text.Encoding]::UTF8)
    # Strip leading YAML frontmatter from the appended bridge file so only one YAML header exists
    $bridgeBody = [regex]::Replace($bridgeRaw, '\A---\r?\n[\s\S]*?\r?\n---\r?\n+', '').Trim()
    $combinedText = $coreText + "`n`n---`n`n" + $bridgeBody + "`n"
} else {
    $combinedText = $coreText + "`n"
}

$combinedBytes = $utf8NoBom.GetBytes($combinedText)
$sha = [System.Security.Cryptography.SHA256]::Create()
$expectedHash = ([System.BitConverter]::ToString($sha.ComputeHash($combinedBytes)) -replace '-', '')

Write-Host "Core   : $CoreSource" -ForegroundColor Cyan
if ($BridgeSource -and -not $CoreOnly) {
    Write-Host "Bridge : $BridgeSource" -ForegroundColor Cyan
}
Write-Host "Bundle : SHA256 $expectedHash ($($combinedBytes.Length) bytes)" -ForegroundColor DarkGray
Write-Host ""

# Mirror standalone AGENTS_CORE.md to Google Drive if different
if ($DriveMirror -and (Test-Path -LiteralPath (Split-Path -Parent $DriveMirror))) {
    $coreHash = (Get-FileHash -LiteralPath $CoreSource -Algorithm SHA256).Hash
    $driveMatches = (Test-Path -LiteralPath $DriveMirror) -and ((Get-FileHash -LiteralPath $DriveMirror -Algorithm SHA256).Hash -eq $coreHash)
    if ($DryRun) {
        $st = if ($driveMatches) { "IN SYNC" } else { "WOULD UPDATE" }
        Write-Host ("[{0}] Gemini Drive Core  -> {1}" -f $st, $DriveMirror)
    } else {
        if (-not $driveMatches -and ($CoreSource -ne $DriveMirror)) {
            Copy-Item -LiteralPath $CoreSource -Destination $DriveMirror -Force
        }
        Write-Host ("[OK] Gemini Drive Core  -> {0}" -f $DriveMirror) -ForegroundColor Green
    }
}

$targets = @(
    @{ Name = "Antigravity (AGY)"; Path = Join-Path $env:USERPROFILE ".gemini\GEMINI.md" }
    @{ Name = "OpenCode";          Path = Join-Path $env:USERPROFILE ".config\opencode\AGENTS.md" }
    @{ Name = "Pi";                Path = Join-Path $env:USERPROFILE ".pi\agent\AGENTS.md" }
)

$allMatch = $true
foreach ($t in $targets) {
    $dir = Split-Path -Parent $t.Path
    if ($DryRun) {
        $status = if (Test-Path -LiteralPath $t.Path) {
            $h = (Get-FileHash -LiteralPath $t.Path -Algorithm SHA256).Hash
            if ($h -eq $expectedHash) { "IN SYNC" } else { "WOULD UPDATE (hash differs)" }
        } else {
            "WOULD CREATE"
        }
        Write-Host ("[{0}] {1,-18} -> {2}" -f $status, $t.Name, $t.Path)
        continue
    }

    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllBytes($t.Path, $combinedBytes)
    $targetHash = (Get-FileHash -LiteralPath $t.Path -Algorithm SHA256).Hash
    $ok = ($targetHash -eq $expectedHash)
    if (-not $ok) { $allMatch = $false }
    $tag = if ($ok) { "OK" } else { "MISMATCH" }
    $color = if ($ok) { "Green" } else { "Red" }
    Write-Host ("[{0}] {1,-18} -> {2}" -f $tag, $t.Name, $t.Path) -ForegroundColor $color
}

if (-not $DryRun) {
    Write-Host ""
    if ($allMatch) {
        Write-Host "All local harnesses match bundle SHA-256 ($($expectedHash.Substring(0,12)))." -ForegroundColor Green
    } else {
        throw "One or more harness prompt files failed SHA-256 verification."
    }
}