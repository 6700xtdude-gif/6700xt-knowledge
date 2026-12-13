# Index — 6700 XT Knowledge Base

Start here. Each topic links to its file and shows when it was last verified. Live runtime/driver pages older than 30 days (`< 2026-11-12` as of `2026-12-12`) are marked `⚠️ STALE — re-verify`.

## Verification dashboard (live guides & hardware)

| File | Topic | Last verified | Confidence / Freshness |
|---|---|---|---|
| [`COMPACT.md`](COMPACT.md) | **The constitution** — 8 articles, ratified `2026-10-11` (`HMS-6700XT` status reconciled) | 2026-12-12 | ✅ |
| [`MINUTES.md`](MINUTES.md) | **Session minutes** — incl. `2026-12-12` administrative reconciliation (`HMS-6700XT`) | 2026-12-12 | ✅ |
| [`AGENTS.md`](AGENTS.md) | **KB maintenance rules** — dating, sources, staleness filter | 2026-10-10 | 📄 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | **Contribution & log entry template** | 2026-10-10 | 📄 |
| [`sources.md`](sources.md) | **Master source registry** (`[S1]`–`[S42]`, provenance repaired `2026-12-12`) | 2026-12-12 | ✅ |
| [`.opencode/skills/6700xt-expert/SKILL.md`](.opencode/skills/6700xt-expert/SKILL.md) | **OpenCode KB skill definition** | 2026-10-10 | 📄 |
| [`hardware/6700xt.md`](hardware/6700xt.md) | Card specs (`gfx1031`, 12 GB, `16 GiB` ReBAR + Adrenalin `26.11.2`) | 2026-12-11 | ✅ |
| [`models/what-fits-12gb.md`](models/what-fits-12gb.md) | Model/quant sizing (`7B–14B`, `27B IQ2_M`, `Qwen4 35B-A3B` 128K) | 2026-12-12 | ✅ |
| [`stack/strata.md`](stack/strata.md) | Strata / PolyStrata `0.1.66` ROCm 10.2 HIP + KVMem inference | 2026-12-12 | ✅ |
| [`stack/vulkan.md`](stack/vulkan.md) | Vulkan path (FlashAttn, MTP, `Vulkan1` shift, `Qwen4` FA fallback) | 2026-12-11 | ✅ |
| [`stack/llama-cpp.md`](stack/llama-cpp.md) | llama.cpp / `llama-server.exe` flags (`b11541`–`b13171`, `-ncmoe`, `-dev`) | 2026-12-11 | ✅ |
| [`stack/rocm-windows.md`](stack/rocm-windows.md) | ROCm/HIP on Windows (official AMD table) | 2026-07-31 | 📄 · `⚠️ STALE — re-verify` |
| [`stack/hip.md`](stack/hip.md) | Native HIP, no WSL (Unsloth ROCm 7.14 / vLLM notes; see `stack/strata.md` for ROCm 10.2) | 2026-10-10 | ✅ · `⚠️ STALE — re-verify` |
| [`stack/unsloth.md`](stack/unsloth.md) | Unsloth (train + bundled ROCm 7.14 serving) | 2026-10-10 | ✅ · `⚠️ STALE — re-verify` |
| [`stack/opencode.md`](stack/opencode.md) | OpenCode → local model (`local/auto`) | 2026-10-10 | ✅ · `⚠️ STALE — re-verify` |
| [`stack/lmstudio.md`](stack/lmstudio.md) | LM Studio | 2026-10-10 | ⚠️ · `⚠️ STALE — re-verify` |
| [`stack/ollama.md`](stack/ollama.md) | Ollama | 2026-10-10 | ⚠️ · `⚠️ STALE — re-verify` |
| [`stack/comfyui.md`](stack/comfyui.md) | ComfyUI (image) | 2026-10-10 | ⚠️ · `⚠️ STALE — re-verify` |
| [`stack/wsl.md`](stack/wsl.md) | WSL status & fallback boundary | 2026-10-10 | 📄 · `⚠️ STALE — re-verify` |
| [`linux/omarchy-arch.md`](linux/omarchy-arch.md) | Linux — Arch / Omarchy refit: PXE boot path staged & verified (install pending) | 2026-12-12 | 🧪 · fresh |
| [`recipes/dual-gpu-display-offload.md`](recipes/dual-gpu-display-offload.md) | **Dual-GPU Display Offload (`GTX 1050 Ti` + headless `RX 6700 XT`)** | 2026-12-11 | ✅ |
| [`recipes/hip-override.md`](recipes/hip-override.md) | HIP `HSA_OVERRIDE_GFX_VERSION=10.3.0` recipe | 2026-10-10 | ⚠️ · `⚠️ STALE — re-verify` |
| [`recipes/native-windows-no-wsl.md`](recipes/native-windows-no-wsl.md) | Native Windows (no WSL) setup order | 2026-10-10 | ⚠️ · `⚠️ STALE — re-verify` |
| [`recipes/vulkan-fallback.md`](recipes/vulkan-fallback.md) | llama.cpp Vulkan build & run recipe | 2026-10-10 | 🧪 · `⚠️ STALE — re-verify` |
| [`recipes/printer-discovery.md`](recipes/printer-discovery.md) | Sleep-aware LAN printer discovery *(off-topic Windows LAN utility)* | 2026-12-04 | ✅ |
| [`scripts/windows/README.md`](scripts/windows/README.md) | Windows launcher scripts index (`PolyStrata`, `llama-server`, smoke suite) | 2026-12-12 | ✅ *(legacy sections `⚠️ STALE`)* |
| [`scripts/windows/Start-PolyStrataQwen4.ps1`](scripts/windows/Start-PolyStrataQwen4.ps1) | **Portable 1-click launcher for PolyStrata HIP + KVMem (`Chat`/`Ingest`)** | 2026-12-12 | ✅ |
| [`scripts/windows/RENAME-COMPUTER.md`](scripts/windows/RENAME-COMPUTER.md) | Self-elevating Windows PC rename recipe (`SANDBOX` → `HMS-6700XT`) | 2026-10-11 | ✅ · `⚠️ STALE — re-verify` |

## Benchmarks & dated logs (point-in-time archival records)

| File | Topic | Recorded | Status |
|---|---|---|---|
| [`benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md`](benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md) | **UkisAI Swift-Qwen4-35B-A3B (`Q4_K_M` & `Q8_0`) 4-Way & 128K KVMem** | 2026-12-12 | ✅ Current |
| [`benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md) | **PolyStrata HIP vs Vulkan 128K, BF16 Engram, Dual-GPU & WDDM Sweeps** | 2026-12-11 | ✅ Current |
| [`benchmarks/2026-11-14-afterburner-matrix.md`](benchmarks/2026-11-14-afterburner-matrix.md) | **Empirical Afterburner Matrix: 27B IQ2_M, 35B MoE, 14B Speculative** | 2026-11-14 | ✅ Current |
| [`benchmarks/2026-10-10-baseline.md`](benchmarks/2026-10-10-baseline.md) | Vulkan baseline: 4B + 8B (`b11541` measured) | 2026-10-10 | ✅ Archival |
| [`log/2026-12-12-polystrata-qwen4-128k-and-swift-ab.md`](log/2026-12-12-polystrata-qwen4-128k-and-swift-ab.md) | **PolyStrata Qwen4 128K, Dual-GPU Offload & Swift Q4/Q8 A/B** | 2026-12-12 | ✅ Current |
| [`log/2026-11-14-afterburner-benchmarks-and-2dimm-efficiency.md`](log/2026-11-14-afterburner-benchmarks-and-2dimm-efficiency.md) | **Afterburner Benchmarks, 100% VRAM 27B, & 2-DIMM IMC Efficiency** | 2026-11-14 | ✅ Current |
| [`log/2026-11-13-strata-mtp-sampling.md`](log/2026-11-13-strata-mtp-sampling.md) | **MTP `0 of 0` explained: ~26 → ~43 tok/s with strict greedy (measured)** | 2026-11-13 | ✅ Current |
| [`log/2026-11-13-strata-verification.md`](log/2026-11-13-strata-verification.md) | **Strata 0.2.13 verified on `gfx1031` (Qwen3.6-35B-A3B)** | 2026-11-13 | ✅ Current |
| [`log/2026-10-11-elevated-local-llm-and-compact.md`](log/2026-10-11-elevated-local-llm-and-compact.md) | **Elevated Studio launcher + Compact adopted** | 2026-10-11 | ✅ Archival |
| [`log/2026-10-11-compact-and-elevation.md`](log/2026-10-11-compact-and-elevation.md) | Earlier draft of Compact & elevation notes *(superseded by log above)* | 2026-10-11 | ✅ Archival |
| [`log/2026-10-10-agentic-smoke-suite.md`](log/2026-10-10-agentic-smoke-suite.md) | Agentic smoke suite: 8B/14B fail event-log triage | 2026-10-10 | ✅ Archival |
| [`log/2026-10-10-local-27b-offload-opencode.md`](log/2026-10-10-local-27b-offload-opencode.md) | 27 B reproduced locally (Vulkan) + OpenCode | 2026-10-10 | ✅ Archival |
| [`log/2026-10-10-unsloth-studio-27b-hybrid-offload.md`](log/2026-10-10-unsloth-studio-27b-hybrid-offload.md) | 27 B on 12 GB via `--fit` + HIP (measured) | 2026-10-10 | ✅ Archival |
| [`log/2026-10-10-opencode-local-model.md`](log/2026-10-10-opencode-local-model.md) | Wiring OpenCode V2 to local `llama.cpp` (`local/auto`) | 2026-10-10 | ✅ Archival |
| [`log/2026-10-10-qwen3-8b.md`](log/2026-10-10-qwen3-8b.md) | First `Qwen3-8B` Q4_K_M Vulkan benchmark run | 2026-10-10 | ✅ Archival |
| [`log/2026-10-10.md`](log/2026-10-10.md) | Seeding the KB + initial `gfx1031` verification | 2026-10-10 | ✅ Archival |

## Governance — read this first

This machine (`HMS-6700XT`) operates under a written constitution. It settles who holds authority, what
elevation means, and what the Agent may not do on its own.

- [`COMPACT.md`](COMPACT.md) — 8 articles: Truth & Evidence · Reserved Powers · Sovereignty ·
  Compounding · Teaching · Motions & Minutes · Principal's Rights · Amendment.
- [`MINUTES.md`](MINUTES.md) — the sitting record, including the 2026-10-11 motion that raised the
  local LLM and adopted the Compact, plus the 2026-12-12 reconciliation note.
- **Principal** = 6700XT (sole voting member). **Agent** = Parliamentarian & Clerk (non-voting).
  **Quorum exists whenever the Principal is present.**
- **Elevation is a consent gate, not a prohibition.** The account is in `BUILTIN\Administrators`;
  the shell token is merely UAC-filtered. The Agent may *request* elevation through the standard
  prompt and may **never** suppress it or build a silent-elevation channel.

## The one-paragraph summary

AMD's official Windows ROCm table (last fetched `2026-07-31`, `⚠️ STALE — re-verify`) still marks the
RX 6700 XT (`gfx1031`) unsupported, yet bare-metal Windows 11 inference runs fast across two proven
native paths with zero WSL or Docker: **`llama.cpp` Vulkan** handles `7B–14B` dense and `27B IQ2_M`
models cleanly inside `12 GB` VRAM (`22.6–95.3 tok/s`), while **`PolyStrata 0.1.66` (ROCm `10.2` HIP +
KVMem)** pushes `35B-A3B` MoEs (`Swift-Qwen4`) to **`56.2–72.1 tok/s`** (`46.1–61.1 tok/s` at `128K`
context) with `96 GB DDR4-3200` and optional `GTX 1050 Ti` display offload leaving the 6700 XT headless
(`0.00–9.27 MiB` idle). Check the verification dates above and re-verify anything marked `⚠️ STALE — re-verify`.

## Open questions / to verify next

- [x] Can the local LLM be given an elevated token? — **Yes:** launch Studio via
      `scripts/windows/Start-UnslothElevated.ps1` (UAC consent). `✅ 2026-10-11`
- [ ] Does Unsloth Desktop **train** (tiny QLoRA) on `gfx1031`? — *inference is proven; training is still open.*
- [x] Vulkan vs HIP decode tok/s **for the same model** (isolate the backend from model size). → **DONE 2026-12-11**: PolyStrata `0.1.66` HIP vs `llama.cpp b13171` Vulkan on identical `Qwen4-35B-A3B` `UD-Q4_K_M` shards (`3.55×–8.44×` prefill, `1.30×–2.03×` decode; [`benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md)). `✅ 2026-12-11`
- [ ] Is `HSA_OVERRIDE_GFX_VERSION` still required on standalone ROCm 7.15+ / PyTorch-ROCm for `gfx1031`, or auto-detected? *(Not required on `PolyStrata 0.1.66` ROCm 10.2 HIP or Unsloth's bundled ROCm 7.14.)*
- [ ] Does the native Windows HIP `vLLM + ROCm 7.15` recipe actually run here?

## Conventions

- Dates are `YYYY-MM-DD`.
- Confidence tags: ✅ Verified · 📄 Documented · ⚠️ Reported · 🧪 Untested.
- Freshness: fast-moving runtime/driver/engine guidance older than 30 days is flagged `⚠️ STALE — re-verify`.
- Every non-obvious statement links to an entry in [`sources.md`](sources.md).
