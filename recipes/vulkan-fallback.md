# Recipe — llama.cpp with the Vulkan backend

**Verified:** 2026-10-10 · `🧪 Untested` (source-build steps; prebuilt Vulkan releases are verified in [`../stack/vulkan.md`](../stack/vulkan.md)) · **`⚠️ STALE — re-verify`** (>30 days old)

## Build (if building from source)

```powershell
git clone https://github.com/ggml-org/llama.cpp
cd llama.cpp
cmake -B build -DGGML_VULKAN=ON
cmake --build build --config Release
```

Or download a **prebuilt Vulkan release** for Windows from the releases page. `[S4]`

## Run a model

```powershell
# unified binary style (pass -dev Vulkan1 on dual-GPU hosts where GTX 1050 Ti takes Vulkan0)
.\llama serve -m .\models\Qwen3-4B-Q4_K_M.gguf `
  -c 8192 `
  --cache-type-k q8_0 --cache-type-v q8_0 `
  -fa on `
  -ngl 99 `
  --jinja --no-context-shift --verbose
```

```powershell
# classic style (if that's what you have)
.\llama-server.exe -m .\models\Qwen3-4B-Q4_K_M.gguf `
  -c 8192 --cache-type-k q8_0 --cache-type-v q8_0 -fa on -ngl 99 --jinja
```

> **Port:** verify the default with `--help` (`b11541` defaulted to `9931`; pass `--port 8080` or `--port 9931` explicitly so clients never guess). `✅ Verified: 2026-10-10` (see [`../stack/llama-cpp.md`](../stack/llama-cpp.md))

## What to watch in the log

- GPU detection / Vulkan device name.
- Which layers were offloaded (`-ngl`).
- Prompt-eval and decode tok/s at the end of a request.
- Whether `--cache-type-v q4_0` is accepted standalone.

## Then

- Compare against measured baselines in [`../benchmarks/2026-10-10-baseline.md`](../benchmarks/2026-10-10-baseline.md) and [`../benchmarks/2026-11-14-afterburner-matrix.md`](../benchmarks/2026-11-14-afterburner-matrix.md).
- For `Qwen4-35B-A3B` 128K workloads (where `b13171` Vulkan disables FlashAttention), see the PolyStrata HIP comparison in [`../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md).
