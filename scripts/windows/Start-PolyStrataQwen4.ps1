<#
.SYNOPSIS
  1-Click Launcher for Qwen4-35B-A3B (Swift Q4_K_M / Q8_0 or Unbound BF16 / Q8 / Q5 + Embedded MTP) on PolyStrata HIP + KVMem.
.PARAMETER Variant
  Select model & quant tier:
    Swift-Q4_K_M  (default, 33.65 GiB, ~72 tok/s interactive / 61 tok/s @ 128K, ~40 GiB RAM)
    Swift-Q8_0    (55.88 GiB near-lossless, ~57 tok/s / 85.4% MTP / 48 tok/s @ 128K, ~63 GiB RAM)
    Unbound-BF16  (Q4_K_M + 40.96 GB lossless BF16 Engram, ~65 GiB RAM)
    Unbound-Q8_0  (Q4_K_M + 21.76 GB Q8_0 Engram, ~47 GiB RAM)
    Unbound-Q5_0  (Q4_K_M + 14.08 GB Q5_0 Engram, ~40 GiB RAM)
.PARAMETER Mode
  Chat   = Dynamic WDDM/expert cache (STRATA_WDDM_BUDGET=0, STRATA_WDDM_MARGIN_MIB=256).
  Ingest = Static frozen VRAM expert pack for one-shot long-prefill (4200 experts for Q4_K_M, 2400 for Q8_0).
.PARAMETER Prewarm
  Sequentially pre-read GGUF shard(s) into Windows OS file cache before launching.
.PARAMETER Port
  HTTP API & Monitor port (default: 18200).
.PARAMETER RootDir
  Root folder containing kvmem\ and models\ (defaults to $env:POLYSTRATA_ROOT or C:\AI\polystrata-qwen4).
.PARAMETER KvMemDir
  Optional override path to extracted kvmem-v0.20.poly1 directory.
.PARAMETER ModelPath
  Optional override path to primary .gguf shard (auto-detects companion split shards in the same folder for -Prewarm).
.PARAMETER ReasoningEffort
  Thinking effort passed to PolyStrata (default: xhigh for Swift variants, off for Unbound variants).
.PARAMETER DryRun
  Validate paths, flags, and KVMem config without starting the worker.
#>
param(
    [ValidateSet('Swift-Q4_K_M','Swift-Q8_0','Unbound-BF16','Unbound-Q8_0','Unbound-Q5_0')]
    [string]$Variant = 'Swift-Q4_K_M',
    [ValidateSet('Chat','Ingest')]
    [string]$Mode = 'Chat',
    [switch]$Prewarm,
    [int]$Port = 18200,
    [string]$RootDir = $(if ($env:POLYSTRATA_ROOT) { $env:POLYSTRATA_ROOT } else { 'C:\AI\polystrata-qwen4' }),
    [string]$KvMemDir = '',
    [string]$ModelPath = '',
    [ValidateSet('','off','low','medium','high','xhigh')]
    [string]$ReasoningEffort = '',
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

if (-not $KvMemDir) {
    $KvMemDir = Join-Path $RootDir 'kvmem\kvmem-v0.20.poly1'
}
$pythonExe = Join-Path $KvMemDir 'runtime\python\python.exe'
$workerExe = Join-Path $KvMemDir 'workers\polystrata\strata-poly.exe'
if (-not $DryRun) {
    if (-not (Test-Path $pythonExe)) { throw "KVMem runtime python not found: $pythonExe" }
    if (-not (Test-Path $workerExe)) { throw "PolyStrata worker not found: $workerExe" }
}

$variantMap = @{
    'Swift-Q4_K_M' = @{
        RelPath = 'models\Swift-Qwen4-35B-A3B-Q4_K_M\ukisai_Swift-Qwen4-35B-A3B-Q4_K_M.gguf'
        Alias   = 'kvmem-polystrata-swift-qwen4'
        Experts = '4200'
        Effort  = 'xhigh'
    }
    'Swift-Q8_0' = @{
        RelPath = 'models\ukisai_Swift-Qwen4-35B-A3B-Q8_0\ukisai_Swift-Qwen4-35B-A3B-Q8_0-00001-of-00002.gguf'
        Alias   = 'kvmem-polystrata-swift-qwen4'
        Experts = '2400'
        Effort  = 'xhigh'
    }
    'Unbound-BF16' = @{
        RelPath = 'models\Qwen4-35B-A3B-Unbound-Q4_K_M-EngramBF16\Qwen4-35B-A3B-Unbound-Q4_K_M-00001-of-00002.gguf'
        Alias   = 'kvmem-polystrata-qwen4'
        Experts = '4200'
        Effort  = 'off'
    }
    'Unbound-Q8_0' = @{
        RelPath = 'models\Qwen4-35B-A3B-Unbound-Q4_K_M-EngramQ8\Qwen4-35B-A3B-Unbound-Q4_K_M-00001-of-00002.gguf'
        Alias   = 'kvmem-polystrata-qwen4'
        Experts = '4200'
        Effort  = 'off'
    }
    'Unbound-Q5_0' = @{
        RelPath = 'models\Qwen4-35B-A3B-Unbound-Q4_K_M\Qwen4-35B-A3B-Unbound-Q4_K_M-00001-of-00002.gguf'
        Alias   = 'kvmem-polystrata-qwen4'
        Experts = '4200'
        Effort  = 'off'
    }
}

$cfg = $variantMap[$Variant]
if (-not $ModelPath) {
    $ModelPath = Join-Path $RootDir $cfg.RelPath
}
if (-not $ReasoningEffort) {
    $ReasoningEffort = $cfg.Effort
}
$ingestExperts = $cfg.Experts
$modelAlias = $cfg.Alias
$logFile = Join-Path $RootDir "polystrata-$($Variant.ToLower())-$($Mode.ToLower()).log"

# Discover all split shards if ModelPath matches *-00001-of-NNNNN.gguf
$shards = @($ModelPath)
if ($ModelPath -match '^(.*)-00001-of-(\d+)\.gguf$') {
    $prefix = $Matches[1]
    $total = $Matches[2]
    $shards = @(Get-ChildItem -Path (Split-Path $ModelPath -Parent) -Filter "$((Split-Path $prefix -Leaf))-*-of-$total.gguf" | Sort-Object Name | Select-Object -ExpandProperty FullName)
    if ($shards.Count -eq 0) { $shards = @($ModelPath) }
}

if (-not $DryRun) {
    foreach ($s in $shards) {
        if (-not (Test-Path $s)) {
            throw "Model shard not found: $s"
        }
    }
}

if ($Prewarm -and -not $DryRun) {
    Write-Host "Prewarming $($shards.Count) shard(s) into Windows OS file cache..." -ForegroundColor Cyan
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $buf = New-Object byte[] (16 * 1024 * 1024)
    [int64]$totalBytes = 0
    foreach ($s in $shards) {
        $fs = [System.IO.File]::OpenRead($s)
        try {
            while (($read = $fs.Read($buf, 0, $buf.Length)) -gt 0) {
                $totalBytes += $read
            }
        } finally {
            $fs.Dispose()
        }
    }
    $sw.Stop()
    $gb = [Math]::Round($totalBytes / 1e9, 2)
    $sec = [Math]::Round($sw.Elapsed.TotalSeconds, 1)
    $gbs = if ($sw.Elapsed.TotalSeconds -gt 0) { [Math]::Round(($totalBytes / 1e9) / $sw.Elapsed.TotalSeconds, 2) } else { 0 }
    Write-Host "  Prewarm complete: $gb GB in ${sec}s ($gbs GB/s)" -ForegroundColor Green
}

# Configure Chat (dynamic cache) or Ingest (frozen experts) env vars cleanly
Remove-Item Env:STRATA_WDDM_OTHERS, Env:STRATA_FREEZE_EXPERTS, Env:STRATA_GPU_EXPERTS -ErrorAction SilentlyContinue
$env:STRATA_WDDM_BUDGET = '0'
if ($Mode -eq 'Ingest') {
    $env:STRATA_WDDM_MARGIN_MIB = '0'
    $env:STRATA_WDDM_OTHERS = '0'
    $env:STRATA_FREEZE_EXPERTS = '1'
    $env:STRATA_GPU_EXPERTS = $ingestExperts
} else {
    $env:STRATA_WDDM_MARGIN_MIB = '256'
}

if (-not $DryRun) {
    Get-Process -Name 'strata-poly' -ErrorAction SilentlyContinue | Stop-Process -Force
}

$thinkingMode = if ($ReasoningEffort -eq 'off') { 'off' } else { 'on' }

Write-Host "Launching $Variant (Embedded MTP, effort=$ReasoningEffort) on RX 6700 XT (HIP + KVMem)..." -ForegroundColor Cyan
Write-Host "  Mode:    $Mode $(if ($Mode -eq 'Chat') { '(dynamic VRAM cache)' } else { "(frozen $ingestExperts GPU experts)" })"
Write-Host "  Model:   $ModelPath"
Write-Host "  Alias:   $modelAlias (262,144 server ctx)"
Write-Host "  API:     http://127.0.0.1:$Port/v1"
Write-Host "  Monitor: http://127.0.0.1:$Port/"
Write-Host "  Log:     $logFile"

$serverArgs = @(
    'tools\polystrata\server.py',
    '--source', 'backends/polystrata',
    '--worker', 'workers/polystrata/strata-poly.exe',
    '--model', $ModelPath,
    '--model-alias', $modelAlias,
    '--backend', 'hip', '--gpu', '0', '--port', "$Port",
    '--context', '262144', '--budget', '16384', '--reserve', '2048', '--prefill', '256',
    '--host-mib', '12288', '--kv-type', 'q8_0',
    '--draft-method', 'mtp', '--mtp-drafts', '2',
    '--thinking-mode', $thinkingMode, '--reasoning-effort', $ReasoningEffort,
    '--max-tokens', '8192',
    '--log', $logFile
)

if ($DryRun) {
    Write-Host "`n[DryRun] Env:" -ForegroundColor Yellow
    Write-Host "  STRATA_WDDM_BUDGET=$($env:STRATA_WDDM_BUDGET) STRATA_WDDM_MARGIN_MIB=$($env:STRATA_WDDM_MARGIN_MIB) STRATA_FREEZE_EXPERTS=$($env:STRATA_FREEZE_EXPERTS) STRATA_GPU_EXPERTS=$($env:STRATA_GPU_EXPERTS)"
    Write-Host "[DryRun] Command:" -ForegroundColor Yellow
    Write-Host "  `"$pythonExe`" $($serverArgs -join ' ')"
    return
}

Write-Host "  Press Ctrl+C to stop cleanly." -ForegroundColor Yellow
Push-Location $KvMemDir
try {
    & $pythonExe @serverArgs
} finally {
    Pop-Location
}
