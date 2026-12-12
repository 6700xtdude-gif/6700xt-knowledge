# Vulkan — the no-ROCm path

**Verified:** 2026-12-11 · `✅ Verified` · `[S2]` `[S27]` `[S29]` `[S35]` `[S37]`

Vulkan is the **lowest-friction way to run inference on a 6700 XT** because it needs only the normal
AMD graphics driver — no ROCm, no `HSA_OVERRIDE_GFX_VERSION`, no WSL. `[S2]`

**Confirmed on this machine** with llama.cpp Vulkan build `b11541`:

```
$ llama-cli.exe --list-devices
Available devices:
  Vulkan0: AMD Radeon RX 6700 XT (12272 MiB, 11474 MiB free)
```

The card is detected over Vulkan with no ROCm installed, and it reports its true **~12 GB**
(12272 MiB). `✅ Verified: 2026-10-10`

> **Dual-GPU device index shift (`✅ Verified: 2026-12-11` `[S37]`):** When a secondary NVIDIA display-offload card (`GTX 1050 Ti` in `PCIEX4`) is installed, `llama.cpp` enumerates the `GTX 1050 Ti` as `Vulkan0` and shifts the `RX 6700 XT` to **`Vulkan1`**. Pass `-dev Vulkan1` (and verify with `--list-devices`) when running dual-GPU display offload — see [`../recipes/dual-gpu-display-offload.md`](../recipes/dual-gpu-display-offload.md).

Device capabilities reported by the Vulkan backend:

```
ggml_vulkan: 0 = AMD Radeon RX 6700 XT (AMD proprietary driver)
  | uma: 0 | fp16: 1 | bf16: 0 | fp4: 0 | warp size: 32 | matrix cores: none
```

Notes: **fp16 supported, bf16 not**; **Wave32**; **no matrix cores** (no WMMA) — this is why RDNA 2
without ROCm/composable-kernel paths leans on classic SIMD rather than tensor tiles. `✅ Verified: 2026-10-10`

## Who uses Vulkan on this card

- **llama.cpp** — builds with `-DGGML_VULKAN=ON`; widely used on RDNA 2.
- **LM Studio** — community reports show it frequently selecting the **Vulkan** engine on the
  6700 XT rather than ROCm. `⚠️ Reported`
- **Ollama** — has a Vulkan backend path on Windows.

## When to choose Vulkan vs HIP

| | Vulkan | HIP/ROCm |
|---|---|---|
| Setup friction | ✅ none beyond the driver | ⚠️ override / bundled runtime |
| Prompt processing (prefill) | decent | often faster |
| Decode (tok/s) | **22.61 t/s (27B IQ2_M)** · **16.78 t/s (35B MoE)** `[S29]` | typically better when kernels exist |
| Flash-attention support | ✅ Verified on `Qwen2.5`/`Qwen3`/`Qwen3.8` (`-fa on`, up to 64K); ⚠️ **disabled fallback on `Qwen4-35B-A3B`** in `b13171` `[S35]` `[S37]` | ✅ Full HIP FA up to `128K` in `PolyStrata 0.1.66` `[S37]` |
| Speculative decoding | ✅ Native MTP (`--spec-type draft-mtp`) | ✅ Embedded `MTP=2` (`56.2–72.1 tok/s` on `Swift-Qwen4`) `[S38]` |
| Stability on `gfx1031` | ✅ Rock solid across dense `7B–27B` builds | ✅ Verified via `PolyStrata 0.1.66` (ROCm 10.2 HIP) `[S36]` `[S37]` |

> **Update (2026-11-14):** On modern `llama-server` (build 12374+ Vulkan), Vulkan supports **FlashAttention** (`-fa on`) and **Native Multi-Token Prediction (MTP) Speculation** (`--spec-type draft-mtp --spec-draft-n-max 2`).  
> Testing on RX 6700 XT 12 GB demonstrated:
> - **100% VRAM 27B (`Qwen3.8-27B-IQ2_M`):** **`22.61 tokens/sec`** steady state decode.
> - **Sparse MoE (`Qwen3.6-35B-A3B UD-Q4_K_XL`):** **`16.78 tokens/sec`** hybrid decode (16 layers VRAM, 25 in DDR4, 115 ms TTFT).
> `✅ Verified: 2026-11-14` `[S27]` `[S29]`. See [`../benchmarks/2026-11-14-afterburner-matrix.md`](../benchmarks/2026-11-14-afterburner-matrix.md).
>
> **Update (2026-12-11 — `Qwen4-35B-A3B` FlashAttention fallback):** On `llama.cpp b13171` (`win-vulkan-x64`) running `Qwen4-35B-A3B` (`UD-Q4_K_M`, `-ncmoe 32 -fa on`), the Vulkan backend logs `resolve_fused_ops: Flash Attention over K/V rows not supported, set to disabled`, degrading `128K` prefill to **`53.3 tok/s`** (`8.44×` slower than `PolyStrata 0.1.66` ROCm 10.2 HIP at `449.7 tok/s`) and `128K` decode to `36.3 tok/s`. Use PolyStrata HIP + KVMem for `Qwen4-35B-A3B` long-context workloads. `✅ Verified: 2026-12-11` `[S35]` `[S37]`. See [`../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md).

## Quick check

```powershell
GPU-Z        # or AMD Software: look for Vulkan runtime
vulkaninfo   # if Vulkan SDK installed
```

See [`../recipes/vulkan-fallback.md`](../recipes/vulkan-fallback.md) for the llama.cpp build/run steps.
