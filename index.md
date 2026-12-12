# Index — 6700 XT Knowledge Base

Start here. Each topic links to its file and shows when it was last verified.

## Verification dashboard

| File | Topic | Last verified | Confidence |
|---|---|---|---|
| [`COMPACT.md`](COMPACT.md) | **The constitution** — 8 articles, ratified 2026-10-11 | 2026-10-11 | ✅ |
| [`MINUTES.md`](MINUTES.md) | **Session minutes** — incl. reconstructed 2026-10-10 sitting | 2026-10-11 | ✅ |
| [`hardware/6700xt.md`](hardware/6700xt.md) | Card specs (`gfx1031`, 12 GB, ReBAR + Adrenalin 26.11.2) | 2026-12-11 | ✅ |
| [`stack/rocm-windows.md`](stack/rocm-windows.md) | ROCm/HIP on Windows | 2026-07-31 | 📄 |
| [`stack/vulkan.md`](stack/vulkan.md) | Vulkan path (FlashAttn & MTP Speculation) | 2026-11-14 | ✅ |
| [`stack/hip.md`](stack/hip.md) | Native HIP, no WSL | 2026-10-10 | ✅ |
| [`stack/llama-cpp.md`](stack/llama-cpp.md) | llama.cpp / `llama-server.exe` flags | 2026-11-14 | ✅ |
| [`stack/unsloth.md`](stack/unsloth.md) | Unsloth (train + bundled ROCm serving) | 2026-10-10 | ✅ |
| [`stack/lmstudio.md`](stack/lmstudio.md) | LM Studio | 2026-10-10 | ⚠️ |
| [`stack/ollama.md`](stack/ollama.md) | Ollama | 2026-10-10 | ⚠️ |
| [`stack/comfyui.md`](stack/comfyui.md) | ComfyUI (image) | 2026-10-10 | ⚠️ |
| [`stack/strata.md`](stack/strata.md) | Strata / PolyStrata `0.1.66` HIP + KVMem inference | 2026-12-12 | ✅ |
| [`stack/opencode.md`](stack/opencode.md) | OpenCode → local model (`local/auto`) | 2026-10-10 | ✅ |
| [`benchmarks/2026-10-10-baseline.md`](benchmarks/2026-10-10-baseline.md) | Vulkan baseline: 4B + 8B (measured) | 2026-10-10 | ✅ |
| [`benchmarks/2026-11-14-afterburner-matrix.md`](benchmarks/2026-11-14-afterburner-matrix.md) | **Empirical Afterburner Matrix: 27B IQ2_M, 35B MoE, 14B Speculative** | 2026-11-14 | ✅ |
| [`benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md) | **PolyStrata HIP vs Vulkan 128K, BF16 Engram, Dual-GPU & WDDM Sweeps** | 2026-12-11 | ✅ |
| [`benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md`](benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md) | **UkisAI Swift-Qwen4-35B-A3B (`Q4_K_M` & `Q8_0`) 4-Way & 128K KVMem** | 2026-12-12 | ✅ |
| [`recipes/dual-gpu-display-offload.md`](recipes/dual-gpu-display-offload.md) | **Dual-GPU Display Offload (`GTX 1050 Ti` + headless `RX 6700 XT`)** | 2026-12-11 | ✅ |
| [`scripts/windows/Start-PolyStrataQwen4.ps1`](scripts/windows/Start-PolyStrataQwen4.ps1) | **Portable 1-click launcher for PolyStrata HIP + KVMem (`Chat`/`Ingest`)** | 2026-12-12 | ✅ |
| [`log/2026-10-10-unsloth-studio-27b-hybrid-offload.md`](log/2026-10-10-unsloth-studio-27b-hybrid-offload.md) | **27 B on 12 GB via `--fit` + HIP (measured)** | 2026-10-10 | ✅ |
| [`log/2026-10-10-local-27b-offload-opencode.md`](log/2026-10-10-local-27b-offload-opencode.md) | **27 B reproduced locally (Vulkan) + OpenCode** | 2026-10-10 | ✅ |
| [`log/2026-10-10-agentic-smoke-suite.md`](log/2026-10-10-agentic-smoke-suite.md) | **Agentic smoke suite: 8B/14B fail event-log triage** | 2026-10-10 | ✅ |
| [`log/2026-10-11-elevated-local-llm-and-compact.md`](log/2026-10-11-elevated-local-llm-and-compact.md) | **Elevated Studio launcher + Compact adopted** | 2026-10-11 | ✅ |
| [`log/2026-11-13-strata-verification.md`](log/2026-11-13-strata-verification.md) | **Strata 0.2.13 verified on `gfx1031` (Qwen3.6-35B-A3B)** | 2026-11-13 | ✅ |
| [`log/2026-11-13-strata-mtp-sampling.md`](log/2026-11-13-strata-mtp-sampling.md) | **MTP `0 of 0` explained: ~26 → ~43 tok/s with strict greedy (measured)** | 2026-11-13 | ✅ |
| [`log/2026-11-14-afterburner-benchmarks-and-2dimm-efficiency.md`](log/2026-11-14-afterburner-benchmarks-and-2dimm-efficiency.md) | **Afterburner Benchmarks, 100% VRAM 27B, & 2-DIMM IMC Efficiency** | 2026-11-14 | ✅ |
| [`log/2026-12-12-polystrata-qwen4-128k-and-swift-ab.md`](log/2026-12-12-polystrata-qwen4-128k-and-swift-ab.md) | **PolyStrata Qwen4 128K, Dual-GPU Offload & Swift Q4/Q8 A/B** | 2026-12-12 | ✅ |
| [`models/what-fits-12gb.md`](models/what-fits-12gb.md) | Model/quant sizing (incl. IQ2_M 27B & Qwen4 35B-A3B) | 2026-12-12 | ✅ |

## Governance — read this first

This machine operates under a written constitution. It settles who holds authority, what
elevation means, and what the Agent may not do on its own.

- [`COMPACT.md`](COMPACT.md) — 8 articles: Truth & Evidence · Reserved Powers · Sovereignty ·
  Compounding · Teaching · Motions & Minutes · Principal's Rights · Amendment.
- [`MINUTES.md`](MINUTES.md) — the sitting record, including the 2026-10-11 motion that raised the
  local LLM and adopted the Compact.
- **Principal** = 6700XT (sole voting member). **Agent** = Parliamentarian & Clerk (non-voting).
  **Quorum exists whenever the Principal is present.**
- **Elevation is a consent gate, not a prohibition.** The account is in `BUILTIN\Administrators`;
  the shell token is merely UAC-filtered. The Agent may *request* elevation through the standard
  prompt and may **never** suppress it or build a silent-elevation channel.

## The one-paragraph summary

ROCm does **not** officially support the 6700 XT (`gfx1031`) on Windows — even as of the
2026-07-31 HIP SDK table — so ROCm paths still need `HSA_OVERRIDE_GFX_VERSION=10.3.0`. But you
increasingly don't need ROCm: **Vulkan** (llama.cpp, LM Studio) works out of the box, and engines
like **Strata** ship their own HIP kernels for `gfx1031`. And "unsupported" is a *support-matrix*
statement, not a *capability* one: **Unsloth's bundled ROCm 7.14 llama.cpp build ran on `gfx1031`
here on 2026-10-10 with no WSL and no `HSA_OVERRIDE`** (a 14.3 GB / 27 B model, hybrid-offloaded to
~4 tok/s). Everything else is fast-moving — see the dashboard above and re-verify anything older than
~30 days.

## Open questions / to verify next

- [x] Can the local LLM be given an elevated token? — **Yes:** launch Studio via
      `scripts/windows/Start-UnslothElevated.ps1` (UAC consent). `✅ 2026-10-11`
- [ ] Does Unsloth Desktop **train** (tiny QLoRA) on `gfx1031`? — *inference is now proven (see the 27B log); training is still open.*
- [x] Vulkan vs HIP decode tok/s **for the same model** (isolate the backend from model size). → **DONE 2026-12-11**: PolyStrata `0.1.66` HIP vs `llama.cpp b13171` Vulkan on identical `Qwen4-35B-A3B` `UD-Q4_K_M` shards (`3.55×–8.44×` prefill, `1.30×–2.03×` decode; [`benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md)). `✅ 2026-12-11`
- [ ] Is `HSA_OVERRIDE_GFX_VERSION` still required on ROCm 7.15+ for `gfx1031`, or auto-detected?
- [ ] Does the native Windows HIP `vLLM + ROCm 7.15` recipe actually run here?

## Conventions

- Dates are `YYYY-MM-DD`.
- Confidence tags: ✅ Verified · 📄 Documented · ⚠️ Reported · 🧪 Untested.
- Every non-obvious claim links to an entry in [`sources.md`](sources.md).
