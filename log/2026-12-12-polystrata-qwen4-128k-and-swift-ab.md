# 2026-12-12 — PolyStrata Qwen4-35B-A3B 128K, Dual-GPU Display Offload & UkisAI Swift A/B

**Machine:** bare-metal desktop · Windows 11 Pro 26H2 (`26300.9457`) · RX 6700 XT 12 GB (`gfx1031`, Adrenalin `26.11.2`, `16,384 MiB` ReBAR) + GTX 1050 Ti 4 GB (`PCIEX4`) · Ryzen 5 5600 · `96 GB DDR4-3200`
**Goal:** Measure same-model HIP vs Vulkan scaling up to 128K, offload Windows desktop VRAM off the 6700 XT, sweep PolyStrata WDDM residency flags, and validate UkisAI `Swift-Qwen4-35B-A3B` (`Q4_K_M` & `Q8_0`).
**Result:** ✅ works — PolyStrata HIP hit `8.44×` faster 128K prefill (`449.7` vs `53.3 tok/s`), dual-GPU offload dropped idle 6700 XT VRAM to `0.00–9.27 MiB`, and `Swift Q4_K_M + MTP` reached `72.1 tok/s` (`5/5` pass, `61.1 tok/s` 128K recall). `[S37]` `[S38]`

## Context

On `llama.cpp b13171` Vulkan, Qwen4-35B-A3B triggers `Flash Attention over K/V rows not supported, set to disabled`, causing quadratic prefill decay at long context (`40m 10s` at 128K) while `-ncmoe 32` pins whole MoE layers to CPU. PolyStrata (`0.1.66`, ROCm 10.2 HIP) + KVMem adds dynamic per-expert VRAM residency and host-RAM KV paging up to `262K`.

## Steps

```powershell
# Verify headless RX 6700 XT idle VRAM after moving HDMI to GTX 1050 Ti (PCIEX4)
Get-Counter '\GPU Adapter Memory(*)\Dedicated Usage' |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object InstanceName, @{N='MiB';E={[math]::Round($_.CookedValue/1MB,2)}}

# Launch Swift-Qwen4-35B-A3B (Q4_K_M + Embedded MTP, xhigh thinking) via portable launcher
.\scripts\windows\Start-PolyStrataQwen4.ps1 -Variant Swift-Q4_K_M -Mode Chat -Prewarm
```

## Output

```text
# Phase 6 (UD-Q4_K_M, Q8_0 KV, MTP=2, 128K needle CHARLIE-94217 @ 25% depth):
  PolyStrata HIP + KVMem : 449.7 tok/s pp (4m 46s) | 43.0 / 49.3 tok/s tg | 1,031.9 ms cached TTFT | 3/3 PASS
  llama.cpp b13171 Vulkan:  53.3 tok/s pp (40m 10s) | 33.2 / 30.6 tok/s tg | 2,436.1 ms cached TTFT | 3/3 PASS

# Phase 11-17 (GTX 1050 Ti display offload -> 0.00-9.27 MiB idle 6700 XT, Unbound + BF16 Engram):
  Phase 13 (BUDGET=0, m=256 dynamic) : 32K T2 62.1 tok/s | 128K pp 456.2 tok/s | 3/3 PASS
  Phase 17 (GPU_EXPERTS=4200 frozen) : 32K T2 43.0 tok/s | 128K pp 502.8 tok/s | 3/3 PASS

# UkisAI Swift-Qwen4-35B-A3B (xhigh thinking, 4K / 8K 5-prompt + 128K KVMem):
  Swift Q4_K_M + MTP : 167.89s (-40.4%) / 207.23s (-31.7%), 72.1 tok/s, 5/5 pass | 128K 467.9 pp / 61.1 tg (39.84 GiB RAM)
  Swift Q8_0   + MTP : 260.92s (-7.4%)  / 289.00s (-4.8%),  57.3 tok/s, 85.4% MTP, 5/5 pass | 128K 386.7 pp / 47.8 tg (62.91 GiB RAM)
```

## Findings

- **Same-model HIP vs Vulkan (`✅ Verified: 2026-12-11` `[S37]`):** PolyStrata HIP + KVMem delivered `3.55×`–`8.44×` prefill speedups and `1.30×`–`2.03×` decode speedups over `llama.cpp b13171` Vulkan on identical `UD-Q4_K_M` shards.
- **Embedded MTP > DFlash2 on 12 GB (`✅ Verified: 2026-12-11` `[S37]`):** Embedded `MTP=2` beat `DFlash2` on `6/7` PolyStrata tests and preserved `262K` KVMem.
- **Two-mode WDDM guard rule (`✅ Verified: 2026-12-11` `[S37]`):** Keep `STRATA_WDDM_BUDGET=0` + `STRATA_WDDM_MARGIN_MIB=256` (no freeze) for interactive recall (`62.1 tok/s`); use `STRATA_GPU_EXPERTS=4200` + freeze only for one-shot long prefill (`502.8 tok/s`).
- **Swift-Qwen4 two-tier winner (`✅ Verified: 2026-12-12` `[S38]`):** `Swift Q4_K_M + MTP` is the daily speed winner; `Swift Q8_0 + MTP` matches stock `Q4_K_M` wall-clock with `5/5` quality pass and `85.37%` MTP acceptance.

## Follow-ups

- [ ] Repeat multi-run (`n>=3`) variance checks on `Swift Q4_K_M` vs `Q8_0` 128K decode.
- [ ] Re-verify on Linux (ROCm/KFD) without WDDM paging overhead when refitting OS.
