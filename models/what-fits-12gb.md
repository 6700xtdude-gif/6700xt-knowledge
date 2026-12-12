# What fits in 12 GB — model & quant sizing

**Verified:** 2026-12-12 · `✅ Verified` (heuristics below updated with bare-metal PolyStrata HIP + KVMem measurements up to `128K`)

12 GB VRAM is the governing constraint for the RX 6700 XT. Everything here is a *starting* estimate;
real numbers depend on context length, KV-cache precision, and the engine.

## Rough VRAM budget (weights only)

`params × bits/8` bytes, plus KV cache + overhead:

| Model size | Q8_0 | Q4_K_M | IQ2_M (sub-3-bit) | Fits 12 GB? |
|---|---|---|---|---|
| 3–4 B | ~4–5 GB | ~2.5–3 GB | — | ✅ very comfortable |
| 7–8 B | ~8–9 GB | ~4.5–5.5 GB | — | ✅ at Q4; keep context modest |
| 12–14 B | ~13–15 GB | ~7–8 GB | — | ✅ at Q4; **62.3 t/s** with dual-engine speculation |
| 27–30 B+ dense | — | ~14 GB (Q4_K_S) | **~9.5–10.2 GB** | ✅ **100% VRAM in IQ2_M** (**22.61 t/s**) `[S27]`; Q4 requires hybrid offload (**7.54 t/s**) |
| **MoE (35B A3B)** | ~55.9 GiB (`Swift Q8_0`) | ~21.3–35.2 GB | — | ✅ **56.2–72.1 tok/s** via PolyStrata HIP + KVMem up to **128K** (`[S37]` `[S38]`); `16.78 t/s` Vulkan hybrid `[S29]` |

## The two levers that change everything

1. **Context length** — KV cache grows with context *and* is paid per layer. `-c 8192` is cheap;
   `-c 32768` can eat several GB.
2. **KV-cache precision** — `--cache-type-k q8_0 --cache-type-v q8_0` roughly halves KV memory vs
   f16, and `q4_0` halves it again for a little more quality loss. This is the single best knob on a
   12 GB card. See [`../stack/llama-cpp.md`](../stack/llama-cpp.md).

## Recommended ladder for this project

| Stage | Model class | Quant | Why |
|---|---|---|---|
| Smoke test | 1–3 B | Q4_K_M / Q8_0 | prove the stack works, fast iteration |
| First fine-tune tier | **3–4 B** | Q4_K_M / Q8_0 | comfortable QLoRA headroom on 12 GB |
| Fast all-VRAM daily | 7–8 B | Q4_K_M | 69–75 tok/s (`85–95 tok/s` w/ `0.5B` draft), zero RAM spill |
| Smart all-VRAM dense | 14 B / 27 B `IQ2_M` | Q4_K_M / IQ2_M | 34.7–62.3 tok/s (`14B`) or 22.61 tok/s (`27B IQ2_M`) |
| Flagship long-context | **35B-A3B MoE** (`Swift-Qwen4`) | `Q4_K_M` / `Q8_0` + PolyStrata HIP | **56.2–72.1 tok/s** up to `128K` via KVMem (`96 GB` RAM + headless offload) |

**Measured MoE baseline (2026-11-13):** a **35 B** MoE (Qwen3.6-35B-A3B, UD-Q4_K_XL, 3 B active)
served on this card through Strata's expert offload: only **4.40 GiB in VRAM** (20 of 256 experts per
layer), **18.75 GiB pinned host RAM**, 6 CPU threads, 32 K context — ~540–580 tok/s prompt and
~26 tok/s decode default, ~43 tok/s with strict greedy sampling. `✅ Verified: 2026-11-13` `[S16]` `[S24]`
See [`../stack/strata.md`](../stack/strata.md) and the Dec 11–12 PolyStrata `Qwen4-35B-A3B` section below.

**First fine-tune target: 3–4 B.** QLoRA at that size fits 12 GB with room for a real context.

## Speed tiers (measured bare-metal summary)

- **3–4 B Q4 (Vulkan, 100% VRAM):** `~92–97 tok/s` (`2026-10-10`).
- **7–8 B Q4 (Vulkan, 100% VRAM):** `~60–75 tok/s` (`~85–95 tok/s` with `0.5B` speculative draft).
- **14 B Q4 / 27 B `IQ2_M` (Vulkan, 100% VRAM):** `34.7–37.4 tok/s` (`60.9–62.3 tok/s` spec) on `14B`; `22.61 tok/s` on `27B IQ2_M`.
- **35B-A3B MoE (PolyStrata HIP + KVMem, 96 GB DDR4):** `56.2–72.1 tok/s` (`4K–8K`) and `46.1–61.1 tok/s` at `128K`.
- **Dense hybrid CPU offload (`27B Q4`):** `4.0–7.54 tok/s` (DDR4 bandwidth cliff).

## Measured on this machine (2026-10-10)

llama.cpp `b11541` **Vulkan**, `-ngl 99` (both Qwen3, Q4_K_M):

| Model | decode | 32K ctx VRAM (q8_0 KV) |
|---|---|---|
| **4B** | ~92–97 t/s | ~6.1 GB total |
| **8B** | ~60–63 t/s | ~7.6 GB total |

- **8B Q4 fully offloads** and peaks at ~7.6 GB at 32K — ~4 GB headroom on 12 GB.
- KV `q4_0` saves **~1.1 GB** vs q8_0 at 32K, for ~3–4% less decode speed.

Full detail: [`../benchmarks/2026-10-10-baseline.md`](../benchmarks/2026-10-10-baseline.md).

### A 27 B on 12 GB — measured, via `--fit` hybrid offload (2026-10-10)

A **Qwen3.8-27B** (`UD-Q4_K_S`, 27.32 B params, **14.30 GB** file) served by Unsloth Studio's bundled
ROCm/HIP llama.cpp `b11539` **does run** — by splitting the model across VRAM *and* system RAM with
`--fit on` (auto-offload). 32,512-token unified context, KV `q8_0`, GQA (`n_head_kv 4`), hybrid
attention+recurrent arch (`qwen35`).

| | |
|---|---:|
| Layers on GPU | **40 / 66** |
| VRAM: weights + KV + state + compute | ≈ **10.3 GB** (of 12.3 GB) |
| System RAM: remainder of weights + state | ≈ **6.1 GB** |
| **Prefill** | **180–250 tok/s** |
| **Decode** | **≈ 4.0 tok/s** (~250 ms/token) |

**Read:** a 27B *can* be made to run on this card, but the CPU-resident 26 layers make decode
**~15× slower** than a fully-offloaded 8B Q4 (63 tok/s). Usable for reading a streaming answer; painful
for long agent turns. `Verified: 2026-10-10`

**Reproduce it locally** (the model is hardlinked into `llm\models`, so it appears in the menu):

```powershell
# the key switch: --fit on picks the GPU/CPU split instead of -ngl 99
.\Start-LocalLLM.ps1 -Model Qwen3.8-27B -Fit -FitCtx 32384 -Kv q8_0 -NoContextShift
# inspect the exact command first, launching nothing:
.\Start-LocalLLM.ps1 -Model Qwen3.8-27B -Fit -FitCtx 32384 -DryRun
```

See [`../scripts/windows/README.md`](../scripts/windows/README.md) (launcher) and
[`../stack/opencode.md`](../stack/opencode.md) (driving it from OpenCode).

**Reproduced standalone** on the local **Vulkan** build: same **40/66** split (`llama-fit-params` →
`-ngl 40`), **9.8 GB VRAM**, **4.65 tok/s** decode, and OpenCode `local/auto` works — including tool calls.
`✅ Verified: 2026-10-10` See [`../log/2026-10-10-local-27b-offload-opencode.md`](../log/2026-10-10-local-27b-offload-opencode.md).

### A 27 B on 12 GB — 100% VRAM Saturation Tier (`IQ2_M` + MTP Speculation, 2026-11-14)

By quantizing **Qwen 3.8 27B** down to **`IQ2_M`** using an importance matrix and preserving the native Multi-Token Prediction (MTP) drafting head in `Q4_K` (`[S27]`), the **entire 27B model fits 100% inside the RX 6700 XT's 12 GB VRAM** (65/65 layers on GPU, 0 in DDR4).

| Configuration | Allocation | KV Precision | Context | Overall Decode (t/s) |
|---|---|---|---|---|
| **100% VRAM Resident** (`IQ2_M` + MTP) | **65 / 65 on GPU** | `q4_0 / q4_0` | 65,536 (64k) | **`22.61 t/s`** (JSON: **24.22 t/s**, Code: **23.69 t/s**) |
| **Hybrid Offload** (`UD-Q4_K_XL`, 32GB RAM, 2-DIMM) | 45 GPU / 20 DDR4 | `q4_0 / q4_0` | 65,536 (64k) | **`7.54 t/s`** (JSON: **8.64 t/s**, Code: **7.59 t/s**) |
| **Hybrid Offload** (`UD-Q4_K_XL`, 64GB RAM, 4-DIMM) | 45 GPU / 20 DDR4 | `q4_0 / q4_0` | 65,536 (64k) | **`6.13 t/s`** (JSON: **6.45 t/s**, Code: **6.15 t/s**) |
| **Legacy Hybrid** (`UD-Q4_K_S`, 2026-10-10) | 40 GPU / 26 DDR4 | `q8_0 / q8_0` | 32,512 (32k) | **`4.00 t/s`** |

`✅ Verified: 2026-11-14` `[S27]` `[S29]`. See [`../benchmarks/2026-11-14-afterburner-matrix.md`](../benchmarks/2026-11-14-afterburner-matrix.md).

## Resolved Questions (2026-11-14)

- [x] **12–14B Q4 at low context:** `Qwen2.5-Coder-14B-Instruct-Q4_K_M` (8.37 GiB) fits 100% inside 12 GB VRAM. Runs at **37.4 t/s baseline**, and accelerates to **60.9–62.3 t/s** using dual-engine speculative decoding ($K=3$). `✅ Verified: 2026-11-14` `[S27]`
- [x] **27B with sub-3-bit quant (IQ2_M):** Fits 100% in VRAM at 9.54 GB weights. Reaches **22.61 t/s** decode (5.7x speedup over DDR4 hybrid). `✅ Verified: 2026-11-14` `[S27]`
- [x] **Decode floor mechanism:** The ~4–7 t/s bottleneck on hybrid offload is strictly the **32 GiB/s DDR4 memory bus cliff**. 2-DIMM DDR4-3200 (1 DPC, 1T command rate) yields a **+23.0% speedup** over 4 DIMMs (7.54 vs 6.13 t/s). *(Note: `HMS-6700XT` now runs a `4-DIMM` `96 GB` `4×2R` pool to hold `Q8_0` / `BF16` MoE weights and `128K` KVMem in RAM.)* `✅ Verified: 2026-11-14` `[S29]`

### Qwen4-35B-A3B & Swift-Qwen4 on 12 GB + 96 GB DDR4 (PolyStrata HIP + KVMem, 2026-12-12)

With `96 GB DDR4-3200` and headless `RX 6700 XT` compute (`GTX 1050 Ti` carrying desktop VRAM via [`../recipes/dual-gpu-display-offload.md`](../recipes/dual-gpu-display-offload.md)), `PolyStrata 0.1.66` HIP + KVMem runs `35B-A3B` MoEs across `262K` max context:

| Variant | Weights / Engram | Peak System RAM | Weighted Decode | 128K KVMem (`pp / tg`) | Needles |
|---|---|---:|---:|---:|---|
| **Swift `Q4_K_M` + MTP** | `33.65 GiB` (`4,221` VRAM experts) | `38.1–39.8 GiB` | **`72.1 tok/s`** | `467.9 / 58.2–61.1 tok/s` | **5/5 + 2/2 PASS** |
| **Swift `Q8_0` + MTP** | `55.88 GiB` (`Q8_0` MTP + PLE) | `61.6–62.9 GiB` | **`56.2–57.3 tok/s`** (`85.0–85.4%` MTP) | `386.7 / 46.1–47.8 tok/s` | **5/5 + 2/2 PASS** |
| **Unbound `Q4_K_M` + `BF16` Engram** | `23.7 GB` + `40.96 GB` `BF16` PLE | `64.1–65.5 GiB` | `53.6–66.9 tok/s` | `456.2 / 37.5–53.7 tok/s` | **3/3 PASS** |

`✅ Verified: 2026-12-12` `[S37]` `[S38]`. Details: [`../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md) and [`../benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md`](../benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md).
