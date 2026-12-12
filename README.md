![6700XT Knowledge Base](assets/knowledge_banner.png)

# AMD RX 6700 XT — Local AI Field Manual (Windows 11)

> [!NOTE]
> **Community & Transparency Note:** This repository, documentation, and benchmark suite were compiled and posted with AI assistance. The author (`6700XT`) is actively learning AI architecture, hardware limits, and local LLM benchmarking. Please verify critical setups against your own hardware and the dated logs in [`benchmarks/`](benchmarks/).

[![Hardware](https://img.shields.io/badge/GPU-AMD%20Radeon%20RX%206700%20XT%2012GB-e01b24.svg?style=flat-square)](hardware/6700xt.md)
[![Arch](https://img.shields.io/badge/Arch-RDNA%202%20%7C%20Navi%2022%20%7C%20gfx1031-16161a.svg?style=flat-square)](hardware/6700xt.md)
[![OS](https://img.shields.io/badge/OS-Native%20Windows%2011%20Pro-0078d4.svg?style=flat-square)](#reference-rig-verified-on-bare-metal)
[![Backend](https://img.shields.io/badge/Engine-Vulkan%20%2B%20FlashAttention-7a1fa2.svg?style=flat-square)](stack/vulkan.md)
[![Peak Speed](https://img.shields.io/badge/Max%20Speed-95.3%20t%2Fs%20(Speculative)-brightgreen.svg?style=flat-square)](benchmarks/2026-11-14-afterburner-matrix.md)

**So you just found out your 2021 12 GB AMD Radeon RX 6700 XT can actually run serious local AI—without Linux, Docker, or WSL.** This is the front-door guide: clear explanations of what fits inside `12 GB` VRAM, copy-paste Windows 11 commands that work today, and verified speeds measured on bare metal.

Official AMD ROCm docs often list consumer RDNA 2 cards (`gfx1031`) as "unsupported" on Windows. In practice, **`llama.cpp` over Vulkan + FlashAttention** works out of the box—delivering **`69–95+ tok/s`** on `7B–8B` models, **`34.7–62.3 tok/s`** on `14B`, and **`14–22.6 tok/s`** on `26B–27B` models with smart compression or offloading, while **PolyStrata `0.1.66` (ROCm 10.2 HIP + KVMem)** pushes `35B-A3B` MoEs to **`56.2–72.1 tok/s`** up to `128K` context.

---

## Everyday Glossary (5 Terms That Unlock Everything)

| Term | Everyday Meaning |
| :--- | :--- |
| **VRAM vs. System RAM** | Your 6700 XT has **`12 GB` of fast GDDR6 VRAM** (`~384 GB/s`). The reference rig (`HMS-6700XT`) pairs it with **`96 GB` of slower DDR4-3200 System RAM**. Models that fit whole in VRAM run fast; models that spill into System RAM slow down. |
| **Quantization (`Q4`, `Q2`)** | Smart compression for AI weights (like RAW photo -> sharp JPEG). `Q4_K_M` shrinks a `14 GB` model down to `~4.7 GB` with very little quality loss. |
| **Context Window & KV Cache ("Keys and Values")** | Your conversation's working memory scratchpad (`8K`, `16K`, `32K` tokens). **Keys** act like index tabs; **Values** hold the notes. Long chats fill up VRAM unless you enable FlashAttention (`-fa on`) or quantized KV (`q4_0`). |
| **Layer Offloading (`-ngl` / `-ot`)** | Choosing how many layers sit in fast VRAM vs. System RAM (`-ngl 99` puts everything on the GPU; `-ot` lets you park specific slow layers in RAM). |
| **Tokens/sec (`tok/s`)** | Generation speed. One word ≈ `1.3` tokens, so `15 tok/s` is ~11 words/sec (faster than reading), and `75 tok/s` is ~57 words/sec (instant). |

---

## What Actually Fits in `12 GB` VRAM? (Quick Pick Guide)

| Model Size / Class | Example Tested | How It Fits | Real Speed | Pick It If You Want... |
| :--- | :--- | :--- | :--- | :--- |
| **7B–8B Dense (`Q4_K_M`)** | `Qwen2.5-Coder-7B`, `Llama-3.1-8B` | 100% in VRAM (`~6 GB` w/ 16K ctx) | **`69–75 tok/s`** | Snappy coding, tool calling, zero RAM spill |
| **7B + 0.5B Speculative** | `Qwen2.5-Coder-7B` + `0.5B` | Both 100% in VRAM (`~5.2 GB`) | **`85–95 tok/s`** | Maximum raw speed on JSON & Python |
| **14B Dense (`Q4_K_M`)** | `Qwen2.5-14B-Instruct` | 100% in VRAM (`~10.8 GB` w/ 8K ctx) | **`34.7 tok/s`** *(61 t/s w/ 0.5B draft)* | Smarter reasoning that still fits whole in 12 GB |
| **26.5B Looped MoE** | `Inkling-2-Mini` (`11.11` / `10.59 GiB`) | `-ot` hybrid or 100% VRAM @ `32K` | **`17.2–19.4 tok/s`** | Deep 48-layer thinking + 32K agent context |
| **27B Dense (`IQ2_M`)** | `Qwen3.8-27B-IQ2_M` | 100% in VRAM (`11.6 GB`) | **`22.6 tok/s`** | Heavy 27B brain crammed into 12 GB |
| **35B MoE (`Swift Q4_K_M` / `Q8_0`)** | `Swift-Qwen4-35B-A3B` | PolyStrata HIP + KVMem (`10.7 GiB` VRAM / `38–63 GiB` RAM) | **`56.2–72.1 tok/s`** *(up to 128K)* | Frontier-style reasoning + 128K recall |
| **360 GB MoE (`qwen4_exp`)** | `Qwen3.8-Flash-Next` (`69.74 GB` store) | Custom DX12 + AVX2 split (`6700XT.cpp`) | **`1.43 tok/s`** *(48L First Light)* | Experimental frontier-scale MoE on desktop DDR4 |

*(Deep dive: [`models/what-fits-12gb.md`](models/what-fits-12gb.md).)*

---

## Reference Rig (Verified on Bare Metal)

- **GPU:** PowerColor Fighter AMD Radeon RX 6700 XT (`12 GB` GDDR6, `192-bit` bus / `384 GB/s` wire limit, `40` CUs / `2,560` shaders, `gfx1031` / Navi 22, ReBAR on)
- **On-Die Cache:** `96 MB` AMD Infinity Cache (measured **`1,425.8 GB/s`** inside `48–64 MiB`, dropping to **`377.9 GB/s`** once data spills to GDDR6)
- **CPU:** AMD Ryzen 5 5600 (`6C / 12T`, up to `4.4 GHz`)
- **System RAM:** `96 GB` DDR4-3200 (`2×16 GB` + `2×32 GB`, `4×2R` dual-channel, upgraded Dec 2026 from `64 GB` baseline)
- **Display Offload (Optional, Phase 11+):** Secondary slot-powered `GTX 1050 Ti` (`PCIEX4`, `PCIe 3.0 x4` max) carries desktop/RDP VRAM (`398–894 MiB`), leaving the `RX 6700 XT` headless (`0.00–9.27 MiB` idle, `16,384 MiB` ReBAR verified) — see [`recipes/dual-gpu-display-offload.md`](recipes/dual-gpu-display-offload.md)
- **Storage:** Dual internal `SPCC` 1 TB NVMe SSDs — `C:` in `M2A_CPU` @ **PCIe 3.0 x4** + `D:` on an M.2-to-PCIe adapter in the bottom `PCIEX2` slot @ **PCIe 3.0 x2**, keeping `M2B_SB` empty so the `PCIEX4` `GTX 1050 Ti` display-offload slot stays live *(earlier single-GPU pre-offload x4+x4 tests measured `~3.35–3.45 GB/s` sequential and `4.65 GB/s` striped DirectStorage)*
- **OS:** Windows 11 Pro (`HMS-6700XT`, native Vulkan & PolyStrata HIP—no WSL, no Docker)

---

## System Pipeline (How Tools Connect)

```mermaid
flowchart TD
    subgraph Hardware ["Hardware (Bare-Metal Windows 11 — HMS-6700XT)"]
        GPU["AMD Radeon RX 6700 XT 12 GB\n(gfx1031 / Navi 22 / 96 MB Infinity Cache / 16 GiB ReBAR)"]
        DispGPU["NVIDIA GTX 1050 Ti 4 GB\n(Optional PCIEX4 Display Offload)"]
        CPU["AMD Ryzen 5 5600\n(6C / 12T)"]
        RAM["96 GB DDR4-3200\n(Dual-Channel 4x2R Offload Pool)"]
    end

    subgraph Runtime ["Driver & Inference Engines"]
        AMDDrv["AMD Adrenalin 26.11.2 + Vulkan / ROCm 10.2 HIP"]
        LlamaServer["llama-server.exe (Vulkan + -fa on)\n(7B–27B Dense & Speculative)"]
        PolyStrata["PolyStrata 0.1.66 HIP + KVMem\n(35B-A3B MoE up to 128K Context)"]
        Draft["0.5B Stock Drafter / Embedded MTP\n(1.3x–1.7x Speedup)"]
    end

    subgraph Agents ["Agents & Control Plane"]
        PiAgent["Pi Coding Agent CLI / OpenCode\n(PowerShell & File Tools)"]
        Snipping["Windows Snipping Tool\n(Win + Shift + S Screenshots)"]
    end

    DispGPU -. Desktop & RDP VRAM .-> Hardware
    GPU --> AMDDrv --> LlamaServer
    AMDDrv --> PolyStrata
    Draft --> LlamaServer
    Draft --> PolyStrata
    CPU --> RAM -. Hybrid & KVMem Offload .-> LlamaServer
    RAM -. Pinned MoE Expert & Engram Pool .-> PolyStrata
    LlamaServer --> PiAgent
    PolyStrata --> PiAgent
    Snipping --> PiAgent
```

---

## Verified Benchmark Matrix

Every number below was measured directly on bare-metal Windows 11. The `2026-11-16` `llama-bench.exe` Vulkan rows (`-fa 1`, 3-run mean) trace to the standardized host benchmark suite (`[S42]`, recorded in host `ENDO` `MEMORY/DIGEST.md`; see [`benchmarks/2026-10-10-baseline.md`](benchmarks/2026-10-10-baseline.md) for the earlier `4B`/`8B` `b11541` Vulkan baseline). The `2026-11-14` rows trace to [`benchmarks/2026-11-14-afterburner-matrix.md`](benchmarks/2026-11-14-afterburner-matrix.md) (`[S27]` `[S29]`), and the `2026-12-12` rows trace to [`benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md`](benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md) (`[S38]`):

| Model | Quant / Size | Config | Decode (`tg128`) | Prompt (`pp512`) | VRAM Used | Notes / Source | Verified |
|---|---|---|---|---|---|---|---|
| **DeepSeek-R1-Distill-Qwen-7B** | `Q4_K_M` (`4.68 GB`) | Vulkan `llama-bench` (`-ngl 99 -fa 1`) | **`74.16 t/s`** | **`726.5 t/s`** | `5.9 GB` | Full `<think>` reasoning, `118 W` `[S42]` | 2026-11-16 |
| **Qwen2.5-Coder-7B-Instruct** | `Q4_K_M` (`4.68 GB`) | Vulkan `llama-bench` (`-ngl 99 -fa 1`) | **`74.77 t/s`** | **`725.5 t/s`** | `5.9 GB` | Fast JSON & tool calling `[S42]` | 2026-11-16 |
| **Meta-Llama-3.1-8B-Instruct** | `Q4_K_M` (`4.92 GB`) | Vulkan `llama-bench` (`-ngl 99 -fa 1`) | **`69.03 t/s`** | **`652.3 t/s`** | `6.2 GB` | General chat & instructions `[S42]` | 2026-11-16 |
| **Qwen2.5-14B-Instruct** | `Q4_K_M` (`8.99 GB`) | Vulkan `llama-bench` (`-ngl 48 -fa 1`) | **`34.72 t/s`** | **`349.2 t/s`** | `10.8 GB` | Clean 14B in VRAM `[S42]` | 2026-11-16 |
| **Qwen2.5-14B (Hybrid)** | `Q4_K_M` (`8.99 GB`) | Vulkan `llama-bench` (`-ngl 44`, 4 CPU layers) | **`22.68 t/s`** | `295.1 t/s` | `9.8 GB` | Light RAM offload `[S42]` | 2026-11-16 |
| **Qwen2.5-14B (Deep Offload)** | `Q4_K_M` (`8.99 GB`) | Vulkan `llama-bench` (`-ngl 40`, 8 CPU layers) | **`16.23 t/s`** | `248.6 t/s` | `8.9 GB` | Heavy RAM offload `[S42]` | 2026-11-16 |
| **Qwen2.5-14B (8K KV Quant)** | `Q4_K_M` + `Q8_0` KV | Vulkan `llama-bench` (`-c 8192 -ngl 48 -ctk q8_0`) | **`32.13 t/s`** | `53.7 t/s` (`pp8192`) | `11.4 GB` | 8K context w/ quantized KV `[S42]` | 2026-11-16 |
| **Speculative 14B / 7B (Stock)** | Dual-Model | Vulkan + `0.5B` stock draft (`K=2/3`) | **`60.9–95.3 t/s`** | `—` | `5.2–11.4 GB` | [`2026-11-14-afterburner-matrix.md`](benchmarks/2026-11-14-afterburner-matrix.md) `[S27]` | 2026-11-14 |
| **Qwen 3.8 27B** | `IQ2_M` (`9.54 GB`) | Vulkan `100%` VRAM fit (`65/65` GPU, `MTP K=2`) | **`22.61 t/s`** | `—` *(TTFT `160–170 ms`)* | `11.6 GB` | 27B squeezed into 12 GB `[S27]` `[S29]` | 2026-11-14 |
| **Qwen 3.8 27B (Hybrid)** | `UD-Q4_K_XL` (`16.2 GB`) | Vulkan `45` GPU / `20` CPU layers (`MTP K=2`) | **`7.54 t/s`** *(2-DIMM)* / `6.13 t/s` *(4-DIMM)* | `—` | `11.2 GB` + `~21 GB` RSS | Offloads to DDR4 pool `[S29]` | 2026-11-14 |
| **Swift-Qwen4-35B-A3B** | `Q4_K_M` (`33.65 GiB`) | PolyStrata `0.1.66` HIP + KVMem (`MTP=2`, `xhigh`, `n=1`) | **`72.1 t/s`** | **`605.8 t/s`** (`467.9` @ 128K) | `10.7 GiB` + `38.1–39.8 GiB` RAM | `5/5` pass; `61.1 t/s` 128K recall `[S38]` | 2026-12-12 |
| **Swift-Qwen4-35B-A3B** | `Q8_0` (`55.88 GiB`) | PolyStrata `0.1.66` HIP + KVMem (`MTP=2`, `xhigh`, `n=1`) | **`56.2–57.3 t/s`** | **`530.1 t/s`** (`386.7` @ 128K) | `10.8 GiB` + `61.6–62.9 GiB` RAM | `5/5` pass; `85.0–85.4%` MTP; `47.8 t/s` 128K `[S38]` | 2026-12-12 |

---

## Quick Start: Launch Local AI on Windows 11 in 60 Seconds

Download the official `llama.cpp` Windows Vulkan release (`win-vulkan-x64`), grab a `Q4_K_M` GGUF (`7B` or `8B` is the easiest first run), and launch:

```powershell
C:\llama.cpp\llama-server.exe `
  -m "C:\models\DeepSeek-R1-Distill-Qwen-7B-Q4_K_M.gguf" `
  -ngl 99 `
  -c 16384 `
  -fa on `
  --temp 0.6 `
  --top-k 40 `
  --top-p 0.95 `
  --min-p 0.05 `
  --seed 42 `
  --jinja `
  --host 127.0.0.1 `
  --port 8080 `
  --alias deepseek-r1-7b
```

**What those four main flags do:**
- `-ngl 99` — Puts every layer on your 6700 XT's fast `12 GB` VRAM.
- `-c 16384` — Sets a `16K` context window (~12,000 words of working memory).
- `-fa on` — Turns on FlashAttention, cutting KV cache memory by ~40% and speeding up long chats.
- `--jinja` — Enables structured tool calling so coding agents like `pi` can run PowerShell and edit files.

---

## Evidence-First Rules (How We Keep Numbers Grounded)

1. **No unverified figures:** Performance numbers require actual command output, clean exit status, or SHA-256 verification on disk.
2. **Clear labels:** Every statement separates **Observed** (measured on our hardware), **Documented** (vendor specs/docs), **Reported** (community observation awaiting re-test), and **Untested** (hypothesis).
3. **30-day freshness filter:** AMD driver, ROCm, Vulkan, and `llama.cpp` findings older than 30 days are flagged for re-verification (`⚠️ STALE — re-verify`).

---

## Repository Map

| Path | Contents |
| :--- | :--- |
| [`hardware/6700xt.md`](hardware/6700xt.md) | Physical RX 6700 XT specs: Navi 22, Infinity Cache, PCIe & bus math |
| [`models/what-fits-12gb.md`](models/what-fits-12gb.md) | VRAM sizing guide across `7B`, `14B`, `27B`, and MoE quants |
| [`stack/vulkan.md`](stack/vulkan.md) · [`stack/llama-cpp.md`](stack/llama-cpp.md) | Vulkan pipeline, FlashAttention, and `llama.cpp` flag dictionary |
| [`stack/hip.md`](stack/hip.md) · [`stack/rocm-windows.md`](stack/rocm-windows.md) · [`stack/opencode.md`](stack/opencode.md) | Native Windows HIP, ROCm status, and local agent setup |
| [`benchmarks/`](benchmarks/) · [`benchmarks/2026-11-14-afterburner-matrix.md`](benchmarks/2026-11-14-afterburner-matrix.md) · [`2026-12-11` PolyStrata 128K](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md) · [`2026-12-12` Swift Q4/Q8 A/B](benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md) | Dated benchmark runs, speculative decoding matrix, & 128K PolyStrata HIP vs Vulkan A/B |
| [`recipes/`](recipes/) · [`recipes/dual-gpu-display-offload.md`](recipes/dual-gpu-display-offload.md) · [`scripts/windows/Start-PolyStrataQwen4.ps1`](scripts/windows/Start-PolyStrataQwen4.ps1) · [`run-benchmark.cmd`](run-benchmark.cmd) | Copy-paste scripts, dual-GPU display offload recipe, & 1-click launchers |
| [`index.md`](index.md) · [`sources.md`](sources.md) · [`CONTRIBUTING.md`](CONTRIBUTING.md) | Master verification index, citations, and contribution rules |
| [`COMPACT.md`](COMPACT.md) · [`MINUTES.md`](MINUTES.md) | Operating contract and session decisions |

---

## The RX 6700 XT Local AI Suite

- **[6700xt-knowledge](https://github.com/6700xtdude-gif/6700xt-knowledge)** — The front-door field manual for running local LLMs on an RX 6700 XT on Windows 11 *(this repo)*
- **[Inkling-6700XT](https://github.com/6700xtdude-gif/Inkling-6700XT)** — Running Thinking Machines Lab's 26.5B looped MoE at 32K context (`14–19.4 tok/s`) on standard `llama.cpp`
- **[6700XT-Afterburner](https://github.com/6700xtdude-gif/6700XT-Afterburner)** — Speculative decoding up to `95.3 tok/s` (`+32.5%`) & Infinity Cache negative results
- **[rx6700xt-bench-dashboard](https://github.com/6700xtdude-gif/rx6700xt-bench-dashboard)** — Live 4 Hz Windows GPU oscilloscope & benchmark cockpit (`Troglodyte` + `NeckBeard`)
- **[6700XT.cpp](https://github.com/6700xtdude-gif/6700XT.cpp)** — Custom C++20 + DirectX 12 + AVX2 engine for 360 GB-class MoEs

---

## License

MIT © 2026 6700XT — see [`LICENSE`](LICENSE). Built for the AMD enthusiast and local AI community.
