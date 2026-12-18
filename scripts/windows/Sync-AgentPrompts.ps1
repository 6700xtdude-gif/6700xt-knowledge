<#
.SYNOPSIS
    Syncs the shared Turn-1 system prompt (AGENTS_CORE.md) across Antigravity (AGY),
    OpenCode, Pi, and checks parity with the Google Drive Gemini Research Bridge copy.
.EXAMPLE
    .\Sync-AgentPrompts.ps1
    .\Sync-AgentPrompts.ps1 -DryRun
    .\Sync-AgentPrompts.ps1 -Source "G:\My Drive\Gemini_Research_Bridge\AGENTS_CORE.md"
#>
[CmdletBinding()]
param(
    [string]$Source = "G:\My Drive\Gemini_Research_Bridge\AGENTS_CORE.md",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Source)) {
    $fallback = Join-Path $PSScriptRoot "AGENTS_CORE.md"
    if (Test-Path -LiteralPath $fallback) {
        Write-Warning "Primary source not found at '$Source'. Falling back to repo template '$fallback'."
        $Source = $fallback
    } else {
        throw "Source prompt file not found: $Source"
    }
}

$targets = @(
    @{ Name = "Antigravity (AGY)"; Path = Join-Path $env:USERPROFILE ".gemini\GEMINI.md" }
    @{ Name = "OpenCode";          Path = Join-Path $env:USERPROFILE ".config\opencode\AGENTS.md" }
    @{ Name = "Pi";                Path = Join-Path $env:USERPROFILE ".pi\agent\AGENTS.md" }
)

$sourceHash = (Get-FileHash -LiteralPath $Source -Algorithm SHA256).Hash
$sourceBytes = (Get-Item -LiteralPath $Source).Length
Write-Host "Source : $Source" -ForegroundColor Cyan
Write-Host "SHA256 : $sourceHash ($sourceBytes bytes)" -ForegroundColor DarkGray
Write-Host ""

$allMatch = $true
foreach ($t in $targets) {
    $dir = Split-Path -Parent $t.Path
    if ($DryRun) {
        $status = if (Test-Path -LiteralPath $t.Path) {
            $h = (Get-FileHash -LiteralPath $t.Path -Algorithm SHA256).Hash
            if ($h -eq $sourceHash) { "IN SYNC" } else { "WOULD UPDATE (hash differs)" }
        } else {
            "WOULD CREATE"
        }
        Write-Host ("[{0}] {1} -> {2}" -f $status, $t.Name, $t.Path)
        continue
    }

    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    Copy-Item -LiteralPath $Source -Destination $t.Path -Force
    $targetHash = (Get-FileHash -LiteralPath $t.Path -Algorithm SHA256).Hash
    $ok = ($targetHash -eq $sourceHash)
    if (-not $ok) { $allMatch = $false }
    $tag = if ($ok) { "OK" } else { "MISMATCH" }
    $color = if ($ok) { "Green" } else { "Red" }
    Write-Host ("[{0}] {1,-18} -> {2}" -f $tag, $t.Name, $t.Path) -ForegroundColor $color
}

if (-not $DryRun) {
    Write-Host ""
    if ($allMatch) {
        Write-Host "All local harnesses match source SHA-256 ($($sourceHash.Substring(0,12)))." -ForegroundColor Green
    } else {
        throw "One or more harness prompt files failed SHA-256 verification."
    }
}