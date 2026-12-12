# Sources

Every non-obvious statement in this KB points to a row here. Format:
`[S#] | URL | type | retrieved | supports`.

Types: `primary` (vendor/maintainer), `repo`, `news`, `forum`. Local artifacts on this machine
(engine logs, run configs) are `primary`: they are the first-party record of what actually ran.

| ID | URL | Type | Retrieved | Supports |
|---|---|---|---|---|
| S1 | https://rocm.docs.amd.com/projects/install-on-windows/en/latest/reference/system-requirements.html | primary | 2026-07-31 | RX 6700 XT (`gfx1031`) **not** in the supported ROCm/HIP table (Runtime ❌ / HIP SDK ❌); RDNA 3/4 supported |
| S2 | https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md | repo | 2026-10-10 | llama.cpp backends incl. Vulkan (and HIP) build options |
| S3 | Local provenance note — unarchived community forum report (native Windows ROCm 7.15 + vLLM, RX 6000, no WSL; URL not archived) | forum | 2026-10-10 | Reported ~62 tok/s decode; ROCm 7.14 needs Adrenalin 26.6.4+ (`⚠️ Reported` · `⚠️ STALE — re-verify`) |
| S4 | https://github.com/ggml-org/llama.cpp | repo | 2026-10-10 | Server docs, flags (`-c`, `--cache-type-k/-v`, `--flash-attn`, `-ngl`, `--jinja`); unified `llama` binary vs `llama-server.exe` (discussion #23875) |
| S5 | https://docs.unsloth.ai/ (and Unsloth Desktop / Studio) | primary | 2026-10-10 | RDNA 2 / `gfx1031` "Full" support on Windows; auto-installs ROCm; Tauri + uv; `sk-unsloth-` keys; OpenAI + Anthropic APIs; `--disable-tools`; OpenCode integration; base URL `http://localhost:8888/v1/` |
| S6 | https://lmstudio.ai/ | primary | 2026-10-10 | Multi-runtime (Vulkan vs ROCm/HIP); backend selection visible |
| S7 | https://ollama.com/ | primary | 2026-10-10 | Ollama Windows install; Vulkan path |
| S8 | https://blog.comfy.org/ (ComfyUI AMD ROCm on Windows, Desktop v0.7.0+) | primary/news | 2026-10-10 | Official Windows ROCm support; 6700 XT not in officially supported set |
| S9 | https://github.com/Niko1221/Strata · https://github.com/Niko1221/Strata/blob/main/docs/OLDER_GPUS.md | repo | 2026-10-10 | RX 6700 XT experimental HIP path `--backend hip`, "unvalidated" (#524); API on `127.0.0.1:8080`; MoE expert offload |
| S10 | Local provenance note — Microsoft WSL / Windows Blogs summary (WSL open source; WSL containers GA ~2026-09-29; URL not archived) | primary/news | 2026-10-10 | WSL open source; `wslc.exe`/`container.exe`; containerization push (`⚠️ STALE — re-verify`) |
| S11 | https://opencode.ai/v2/docs/ (config, providers, models, migrate-v1) | primary | 2026-10-10 | OpenCode **V2** uses `providers` + `package` + `settings`; model shape `capabilities`/`limit`; auto-discovers Ollama/LM Studio/vLLM only; `opencode.jsonc` at `~/.config/opencode/` |
| S12 | https://github.com/unslothai/llama.cpp (release `b11539-mix-2500203`) | repo | 2026-10-10 | Unsloth's prebuilt llama.cpp **ROCm** asset for `gfx103X` (→ `gfx1030/1031/1032/1034`); backend `rocm`; source commit `1cdd47c`; recorded locally in `.unsloth\llama.cpp\UNSLOTH_PREBUILT_INFO.json` |
| S13 | local `.strata\data\native-instances\59f33a13-5ac4-4c2c-87cf-385c85ceb4f4.json` | primary | 2026-11-13 | Run config for the live instance: `arch qwen35moe`, `backend hip`, port `18500`, api key present, `--mtp 2 --vision --pool-workers 5 --vram-reserve-mib 1536` |
| S14 | local `C:\Users\6700XT\.strata\data\agent\` | primary | 2026-11-13 | The desktop agent Harness (0.2.1-alpha.3) restarted twice with `the Harness process exited (code 1)` after a compaction; no user-visible failure was seen. Not yet reported |
| S15 | local `C:\Users\6700XT\Documents\Strata\models\qwen36-UD-Q4_K_XL\` | primary | 2026-11-13 | Model on disk: `Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf` (753 tensors) + `mmproj-F16.gguf` |
| S16 | local `...\install\strata-qwen36-ud-q4_k_xl.log` | primary | 2026-11-13 | Startup: 4.40 GiB on the GPU in 2.5 s, 20 of 256 experts per layer in VRAM (1.46 GiB), all 18.75 GiB in pinned host memory, 6 CPU threads, warm-up 3.4 s |
| S17 | local `...\install\strata-qwen36-ud-q4_k_xl.log` | primary | 2026-11-13 | Prompt throughput 494–590 tok/s over ~70 requests at 11–23 K token prompts, 32 K context |
| S18 | local `...\install\strata-qwen36-ud-q4_k_xl.log` | primary | 2026-11-13 | `Windows budgets 11474 of this card's 12272 MiB for this process` — the WDDM budget the engine counts against |
| S19 | local `...\install\run-qwen36-ud-q4_k_xl.bat` | primary | 2026-11-13 | The helper starts `serve/server.py --port 8080 --open`; that is where the `8080` figure comes from |
| S20 | local `...\install\strata-qwen36-ud-q4_k_xl.log` | primary | 2026-11-13 | ~70 served requests, every one `drafts accepted 0 of 0` while the log also says `MTP block loaded` |
| S21 | local `...\install\strata-qwen36-ud-q4_k_xl.log` + `Get-Process` | primary | 2026-11-13 | Live process `strata.exe --serve --native ... --mtp 2 --vision`, `strata-vision.exe` (CPU, 6 threads), `strata-desktop.exe`; engine working set ~41.7 GB |
| S22 | https://github.com/Niko1221/Strata/issues/3354 | repo | 2026-11-13 | Root cause of `drafts accepted 0 of 0`: the server fills in model-card sampling (`temperature 1.0`, `presence_penalty 1.5`) when a request names none, and the q36 engine drafts only for a strictly greedy request. Open; opt-in `STRATA_Q36_MTP_SAMPLED=1` in #3773; workaround is a `sampling` block in the run config |
| S23 | https://github.com/Niko1221/Strata/issues/5609 | repo | 2026-11-13 | Closed as not an engine bug; states the gate as `mtp_d > 0 && !smp.needs_logits() && !adm`, with `needs_logits()` true for temperature > 0, repeat != 1, freq != 0 or present != 0 (`src/qwen35/q36_engine.cu`, `include/strata/qwen35/sampling.hpp`) |
| S24 | local `...\install\strata-qwen36-ud-q4_k_xl.log` (new lines, 2026-11-13 20:3x) | primary | 2026-11-13 | Live 4-pair interleaved measurement on gfx1031, 128 generated tokens each: 22.6 / 25.5 / 27.5 / 27.1 tok/s with `0 of 0` drafts, then 42.2 / 43.6 / 42.4 / 42.8 tok/s with 81/96, 78/102, 78/98, 74/106 drafts accepted |
| S25 | local `.strata\data\native-instances\59f33a13-5ac4-4c2c-87cf-385c85ceb4f4.json` | primary | 2026-11-13 | The app-launched server uses port `18500` (`port` field; the python process is `serve.server ... --port 18500`), so `8080` is not the app's port. Also records `vram_reserve_mib: 1536` and `ui_reserve_applied: 1536` |
| S26 | https://github.com/Niko1221/Strata/issues/5023 + local engine log | repo | 2026-11-13 | The q36 engine prints `ignoring --vram-reserve-mib 1536 (not an option of this engine)` while the app records the reserve as applied. Open, no comments; the ask is to refuse the flag before start. Static check: `src/qwen35/q36_engine.cu` (~line 3809) prints the `ignoring ... (not an option of this engine)` line |
| S27 | https://github.com/6700xtdude-gif/6700XT-Afterburner | repo | 2026-11-14 | Companion repository: 100% VRAM 27B quantization (`IQ2_M`), dual-engine speculative decoding (JEV), FlashAttention, and standardized bench suite |
| S28 | https://github.com/6700xtdude-gif/6700XT-Afterburner/blob/main/docs/PROJECT_9696XT_REPORT.md | primary | 2026-11-14 | Project 9696XT high-context inference audit: Twin-96 architecture (96MB Infinity Cache + 96GB/32GB host RAM), Qwen 3.6 35B MoE vs Qwen 3.8 27B benchmark matrix |
| S29 | local `C:\Users\6700XT\Documents\Strata\bench\reports\` | primary | 2026-11-14 | Empirical benchmarks on RX 6700 XT 12GB + Ryzen 5600 + 32GB RAM: 27B IQ2_M (22.61 t/s), 35B MoE (16.78 t/s), 27B Hybrid (7.54 t/s on 2-DIMM vs 6.13 t/s on 4-DIMM) |
| S30 | https://www.youtube.com/watch?v=EudtrgdS4JU | primary | 2026-11-14 | Alex (@AlexFP16) YouTube investigation: Qwen 3.6 35B on 12GB VRAM (Strata vs llama.cpp on RTX 3060 12GB + Ryzen 5600) |
| S31 | https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF | repo | 2026-12-11 | Stock `Qwen4-35B-A3B` `UD-Q4_K_M` (`35.18 GB`, 2 shards, embedded `blk.40` MTP) and `MTP/dflash-Qwen4-35B-A3B-Q8_0.gguf` (`431.1 MB`) |
| S32 | https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2 | repo | 2026-12-11 | Upstream safetensors `DFlash2` drafter (`block=8`, `taps=5`, auto-quantized to `Q8_0` `542.1 MiB` by `strata-poly.exe --dflash2`) |
| S33 | https://huggingface.co/nokeepai/Qwen4-35B-A3B-Unbound-GGUF | repo | 2026-12-11 | `Qwen4-35B-A3B-Unbound` `Q4_K_M` main shard + swappable `Q5_0` (`14.08 GB`), `Q8_0` (`21.76 GB`), and lossless `BF16` (`40.96 GB`) Engram/PLE Shard 2 + `1207` MTP |
| S34 | https://huggingface.co/bartowski/ukisai_Swift-Qwen4-35B-A3B-GGUF | repo | 2026-12-12 | UkisAI `Swift-Qwen4-35B-A3B` Bartowski GGUFs (`Q4_K_M` `33.65 GiB` 1-shard, `Q8_0` `55.88 GiB` 2-shard; `912` tensors, `30` `blk.40` / `6` `nextn` MTP, `7` PLE) |
| S35 | https://github.com/ggml-org/llama.cpp/releases/tag/b13171 | repo | 2026-12-11 | `llama.cpp b13171` (`win-vulkan-x64`, commit `88405c1af`) used for same-model Vulkan vs HIP 4.5K–128K A/B |
| S36 | `kvmem-v0.20.poly1-windows-x64-amd-rx6000-polystrata.zip` (`PolyStrata 0.1.66` / ROCm 10.2 HIP) | primary | 2026-12-11 | RDNA 2 (`gfx1031`) Windows PolyStrata + KVMem worker (`strata-poly.exe`, SHA-256 `67dc045c604d52cfab1fcb5c3a12903b64f9b2c6978198ca6bfbfb4252ea60ea`), Adrenalin `26.11.2` (`32.0.21045.29003`), `96 GB DDR4-3200` |
| S37 | [`benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md) | primary | 2026-12-11 | Bare-metal Phases 3–17 measurements (`seed=6700`, `n=1`): HIP vs Vulkan 128K A/B, MTP vs DFlash2, `Q5_0`/`Q8_0`/`BF16` Engram streaming, GTX 1050 Ti display offload (`0.00–9.27 MiB` idle RX 6700 XT, `16 GiB` ReBAR), and WDDM dynamic guard vs static `STRATA_GPU_EXPERTS` sweeps |
| S38 | [`benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md`](benchmarks/2026-12-12-swift-qwen4-polystrata-ab.md) | primary | 2026-12-12 | Bare-metal UkisAI `Swift-Qwen4-35B-A3B` (`Q4_K_M` & `Q8_0`, `seed=6700`, `xhigh` thinking, `n=1`) 4-way 5-prompt native A/B and 32K/128K KVMem needle stress tests |
| S39 | https://github.com/Niko1221/Strata | repo | 2026-11-13 | Strata 0.2.13 verified running on AMD Radeon RX 6700 XT (`gfx1031`) with HIP `rdna2` engine package 0.1.59; confirmed via live logs and process inspection (re-indexed from displaced `S10` on `2026-12-12`) |
| S40 | https://github.com/Niko1221/Strata | repo | 2026-11-13 | Engine package `0.1.59-windows-x86_64-hip-rdna2` (HIP RDNA2) is the one installed for `gfx1031` (re-indexed from displaced `S11` on `2026-12-12`) |
| S41 | https://github.com/Niko1221/Strata/releases | repo | 2026-11-13 | Strata desktop 0.2.13 is the installed app version (`components/.updates/state.json`; re-indexed from displaced `S12` on `2026-12-12`) |
| S42 | local `ENDO` host digest (`REPORTS/FULL_BENCHMARK_SUITE_RESULTS.md`, `llama-bench` Vulkan `-fa 1`, 3-run mean) | primary | 2026-11-16 | Bare-metal `llama-bench.exe` Vulkan `-fa 1` measurements on RX 6700 XT: `DeepSeek-R1-Distill-Qwen-7B` (`74.16` / `726.5 t/s`), `Qwen2.5-Coder-7B` (`74.77` / `725.5 t/s`), `Llama-3.1-8B` (`69.03` / `652.3 t/s`), `Qwen2.5-14B` (`34.72` full VRAM / `22.68` `-ngl 44` / `16.23` `-ngl 40` / `32.13` 8K `Q8_0` KV) |

## Housekeeping

- `[S3]` and `[S10]` are historical `2026-10-10` provenance notes whose original web URLs were not archived; both are past the 30-day freshness window (`⚠️ STALE — re-verify`).
- `[S12]` points at the repo, not a specific release page — the exact release tag is recorded locally in `UNSLOTH_PREBUILT_INFO.json` (`binary_release_tag: b11539-mix-2500203`).
- On `2026-12-12`, `[S10]`–`[S12]` were restored to their original `2026-10-10` definitions (WSL, OpenCode V2, Unsloth `b11539-mix-2500203`), and the `2026-11-13` Strata rows that had overwritten them were moved to `[S39]`–`[S41]`.
- Rows S13–S21, S24–S25, S29, and S42 are local artifacts; they are evidence of what this machine measured on those dates, not of upstream behaviour.
- Add one row per new source. Prefer `primary`/`repo` over `forum`.
