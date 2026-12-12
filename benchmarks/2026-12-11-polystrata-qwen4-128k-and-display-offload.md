# PolyStrata (ROCm 10.2 HIP + KVMem) on Qwen4-35B-A3B: 128K Scaling, Dual-GPU Display Offload & WDDM Sweeps

**Verified:** 2026-12-11 · `✅ Verified` · `[S31]` `[S32]` `[S33]` `[S35]` `[S36]` `[S37]`

> **Variance Note:** All timings, VRAM/RAM readings, and recall outcomes below were measured directly on bare-metal Windows 11 (`seed=6700`, `temperature=0.0`, `Q8_0` KV, `MTP=2`). Single runs (`n=1`) carry run-to-run variance unless repeated.

---

## 1. Test Rig & Software Stack

| Component | Measured Configuration |
|---|---|
| **Host / OS** | Windows 11 Pro 26H2 (`26300.9457`), Gigabyte `B550 AORUS PRO AC` (`F19a`), fixed `16,384 MB` `C:\pagefile.sys` |
| **CPU / RAM** | AMD Ryzen 5 5600 (6C/12T) · `96 GB DDR4-3200` (`2×16 GB` + `2×32 GB`, 4×2R) |
| **Compute GPU** | AMD Radeon RX 6700 XT (`gfx1031`, RDNA 2, `12,242 MiB` DXGI VRAM, `16,384 MiB` ReBAR `MemLarge` verified, Adrenalin `26.11.2` / `32.0.21045.29003`) |
| **Display GPU (Phase 11+)** | NVIDIA GeForce GTX 1050 Ti (`PCIEX4`, `4,004 MiB`, `DXGI #0`, `1920×1200`) carrying 100% desktop + RDP (`398–894 MiB`) |
| **Engine** | `kvmem v0.20.poly1` (`PolyStrata 0.1.66`, ROCm 10.2 HIP, `strata-poly.exe`, `--context 262144 --budget 16384 --reserve 2048 --prefill 256 --host-mib 12288 --kv-type q8_0 --draft-method mtp --mtp-drafts 2`) `[S36]` |
| **Comparison Engine** | `llama.cpp b13171` (`win-vulkan-x64`, commit `88405c1af`, `-ngl 99 -ncmoe 32 -np 1 -c 131072 -ctk q8_0 -ctv q8_0 -fa on --spec-type draft-mtp --spec-draft-n-max 2 -t 8`) `[S35]` |

---

## 2. Same-Model Head-to-Head: PolyStrata HIP vs. `llama.cpp b13171` Vulkan (Phase 6)

Identical `unsloth/Qwen4-35B-A3B-GGUF` (`UD-Q4_K_M`, 2 shards, `35.18 GB`, embedded `blk.40` MTP) `[S31]`, `Q8_0` KV, `MTP=2`, `8` CPU threads, `seed=6700`, `reasoning_effort=off`, identical deterministic engineering logbooks (`ALPHA-31415` @ 4.5K, `BRAVO-67009` @ 32K, `CHARLIE-94217` @ 25% depth of 128K):

| Benchmark Metric | PolyStrata HIP + KVMem | `llama.cpp b13171` Vulkan | Speedup / Delta |
|---|---:|---:|---|
| **Cold Model Load** | 9.3 s | **7.1 s** | `llama.cpp` 2.2 s faster |
| **Test A (4.5K) — Seed Prefill** | **587.2 tok/s** (`7.64 s` TTFT) | 165.3 tok/s (`27.12 s` TTFT) | **PolyStrata 3.55×** |
| **Test A (4.5K) — Decode (T1 / T2 / T3)** | **46.9 / 54.3 / 65.1 tok/s** | 35.2 / 30.7 / 32.0 tok/s | **PolyStrata 1.33×–2.03×** |
| **Test A (4.5K) — Cached Recall TTFT** | **450.3 ms** | 1,629.9 ms | **PolyStrata 3.62× faster** |
| **Test B (32K) — Seed Prefill** | **500.9 tok/s** (`64.2 s` TTFT) | 98.6 tok/s (`325.7 s` / 5m 26s) | **PolyStrata 5.08×** |
| **Test B (32K) — Decode (T1 / T2)** | **53.8 / 54.1 tok/s** | 32.6 / 30.7 tok/s | **PolyStrata 1.65×–1.76×** |
| **Test B (32K) — Cached Recall TTFT** | **854.3 ms** | 1,983.1 ms | **PolyStrata 2.32× faster** |
| **Test C (128K) — Seed Prefill** | **449.7 tok/s** (**4m 46s** TTFT) | 53.3 tok/s (**40m 10s** TTFT) | **PolyStrata 8.44×** |
| **Test C (128K) — Decode (T1 / T2)** | **43.0 / 49.3 tok/s** | 33.2 / 30.6 tok/s | **PolyStrata 1.30×–1.61×** |
| **Test C (128K) — Cached Recall TTFT** | **1,031.9 ms** | 2,436.1 ms | **PolyStrata 2.36× faster** |
| **Needle Recall (4.5K / 32K / 128K)** | **3 / 3 PASS** | **3 / 3 PASS** | Tie (100% verbatim) |
| **MTP Acceptance Range** | **63.6% – 91.7%** | 56.1% – 72.9% | PolyStrata higher |
| **Peak RX 6700 XT Dedicated VRAM** | **11,418.7 MiB** (auto-guarded) | 11,938.3 MiB (+`843.2 MiB` shared) | **PolyStrata 520 MiB lower** |

**Why PolyStrata scales at 128K:** On `llama.cpp b13171` Vulkan, Qwen4 triggers `resolve_fused_ops: Flash Attention over K/V rows not supported, set to disabled`, causing quadratic prefill decay (`165.3 → 98.6 → 53.3 tok/s`). PolyStrata's HIP backend + bounded `16K` GPU KVMem budget keeps prefill near `450 tok/s` while paging `2.73 GiB` of `Q8_0` KV state in host RAM (`disk_bytes=0`, `errors=0`) and recalling `CHARLIE-94217` at 25% depth verbatim in `1.03 s` TTFT.

---

## 3. Embedded MTP (`--mtp-drafts 2`) vs. DFlash2 (`Q8_0`, `block=8`) (Phase 7)

Note: `strata-poly.exe --dflash2` rejects `.gguf` drafters and requires the upstream safetensors directory (`RadixArk/Qwen4-35B-A3B-Dflash2`) `[S32]`, which it auto-quantizes to `Q8_0` (`542.1 MiB` VRAM). `--dflash2` is mutually exclusive with KVMem, so 7A/7B ran on native `serve.server` (`--max-context 49152 --kv q8_0 --lookup 0`).

| Workload | **7A:** PolyStrata + DFlash2 (`Q8_0`) | **7B:** PolyStrata + Emb. MTP | **7C:** `llama.cpp` + DFlash2 (`Q8_0`) | **7D:** `llama.cpp` + Emb. MTP |
|---|---:|---:|---:|---:|
| **Code256 (Decode / Accept)** | 51.5 tok/s (`64.4%`) | **55.5 tok/s** (`85.9%`) | 19.5 tok/s (`21.6%`) | 32.8 tok/s (`64.4%`) |
| **Prose256 (Decode / Accept)** | 45.6 tok/s (`47.3%`) | **51.0 tok/s** (`64.5%`) | 16.5 tok/s (`13.8%`) | 32.0 tok/s (`56.5%`) |
| **4.5K T1 (Prefill / Decode)** | 583.6 / 46.0 tok/s | **587.6 / 57.2 tok/s** | 200.1 / 15.7 tok/s | 192.4 / 35.5 tok/s |
| **4.5K T3 (Decode / TTFT)** | 45.4 tok/s (`558 ms`) | **57.0 tok/s** (`508 ms`) | 15.9 tok/s (`1,621 ms`) | 32.0 tok/s (`1,575 ms`) |
| **32K T1 (Prefill / Decode)** | **671.7** / 47.6 tok/s | 659.9 / **56.5 tok/s** | 106.5 / 13.1 tok/s | 98.6 / 32.6 tok/s |
| **32K T2 (Decode / TTFT)** | **49.1 tok/s** (`1,039 ms`) | 37.7 tok/s (`518 ms`) | 14.2 tok/s (`2,006 ms`) | 30.7 tok/s (`1,983 ms`) |

**Verdict:** Embedded MTP beat DFlash2 on **6 of 7** PolyStrata workloads by `+7.8%` to `+25.6%` (`DFlash2` costs `542.1 MiB` VRAM, evicting `~326–493` resident routed experts) and by `1.68×–2.49×` on `llama.cpp b13171`, while keeping `262K` KVMem compatibility.

---

## 4. Engram Precision (`Q5_0` vs. `Q8_0` vs. Lossless `BF16`) & Pagefile Discipline (Phases 8–10)

- **Fixed Pagefile (`16,384 MB` on `C:`, Phase 8):** Across 4.5K–128K runs, `C:\pagefile.sys` stayed at **`0 MB` peak swap** (`Phase 8`, `Phase 9`, `Phase 11`, `Phase 13`).
- **Host-Streamed Engram (`per_layer_token_embd.weight`, Phases 9–10):** Swapping Shard 2 of `Qwen4-35B-A3B-Unbound` `[S33]` from `Q5_0` (`14.08 GB`) → `Q8_0` (`21.76 GB`) → lossless `BF16` (`40.96 GB`) incurred **zero VRAM penalty** (`3,587` vs `3,592` vs `3,596` initial VRAM experts; `11,517.6` vs `11,518.9 MiB` peak dedicated VRAM) and speed parity (`501–590 tok/s` prefill, `53.6–63.4 tok/s` decode). System RAM rose from `46.92 GiB` (`Q8_0`) to `64.13 GiB` (`BF16`), leaving `~31.9 GiB` free on `96 GB` DDR4.
- **Cold-Boot Prewarm (`Phase 13`):** Right after reboot, demand-paging `BF16` Shard 2 dragged first turns (`45.7 / 43.3 tok/s` in Phase 11). A sequential pre-read of Shards 1 + 2 (`64.19 GB` in `62.2 s`) eliminated the drag (`60.2` Code256, `58.5` Prose256, `66.9` 4.5K T1, `0 MB` pagefile).

---

## 5. Display Offload (`GTX 1050 Ti` `PCIEX4`) & WDDM Guard Sweeps (Phases 11–17)

Moving the monitor cable to a slot-powered `GTX 1050 Ti` (`PCIEX4`, BIOS `Initial Display Output = PCIe 2 Slot`) dropped idle `RX 6700 XT` dedicated VRAM from `881–915 MiB` to **`0.00–9.27 MiB`** (`strata` sees `18–24 MiB`), reclaiming `~890 MiB` and lifting initial loaded experts from `3,585` to **`4,072`** (`+487` experts, `+13.6%`). See [`../recipes/dual-gpu-display-offload.md`](../recipes/dual-gpu-display-offload.md).

Sweeping PolyStrata's environment flags on headless `RX 6700 XT` (`Unbound Q4_K_M` + lossless `BF16` Engram, `seed=6700`) mapped the exact WDDM guard behavior:

| Phase / Config | VRAM Behavior | 32K T2 Recall | 128K T1 Prefill | 128K T2 Recall | Needles | Verdict |
|---|---|---:|---:|---:|---|---|
| **Phase 13 (`BUDGET=0, m=256`)** | `11,754 MiB` at load (`4,497` exp), runtime guard trims to `10.5–11.1 GiB` | **`62.1 tok/s`** | `456.2 tok/s` | `53.7 tok/s` (`875 ms`) | **3/3 PASS** | **Interactive winner** |
| **Phase 14 (`FREEZE=1, m=0`)** | Guard disabled; `4,646` exp pinned at **`12,115–12,131 MiB`** (`99%`) | `43.4 tok/s` | `418.6 tok/s` (`46.1 tg`) | `41.7 tok/s` (`1,464 ms`) | **3/3 PASS** | Fast T1, slower warm recall |
| **Phase 15 (`+ STRATA_NO_SPILL=1`)** | Identical to Phase 14 (`12,125–12,131 MiB`) | `43.8 tok/s` | `420 tok/s` (`46.6 tg`) | `42.2 tok/s` (`1,448 ms`) | **3/3 PASS** | **Falsified** (kernel reg/smem flag, not WDDM) |
| **Phase 16 (`MARGIN 512/768/1024/1536` w/ freeze)** | Ignored under freeze (`4,646` exp all arms) | `41.2–41.9 tok/s` | — | `42.3 tok/s` (`m=512`) | **PASS** | **Falsified** (no margin middle ground) |
| **Phase 17 (`GPU_EXPERTS=3800`)** | Static `3,800` exp (`10.9 GiB`, `~1.3 GiB` headroom) | `41.5 tok/s` | — | — | **PASS** | **Headroom hypothesis falsified** |
| **Phase 17 (`GPU_EXPERTS=4200`)** | Static `4,200` exp (`11.6 GiB`) | `43.0 / 41.6 tok/s` | **`502.8 tok/s`** (`255.8 s`) | `42.0 tok/s` (`1,467 ms`) | **3/3 PASS** | **One-shot prefill champion** |
| **Phase 17 (`GPU_EXPERTS=4600`)** | Static `4,600` exp (`12.0 GiB`) | `38.6 tok/s` | — | — | **PASS** | Worst of both |

### Two-Mode Operating Map

1. **Interactive / Multi-Turn Chat:** Use **Phase 13** (`STRATA_WDDM_BUDGET=0`, `STRATA_WDDM_MARGIN_MIB=256`, no freeze/cap). Even `3,800` frozen experts with `~1.3 GiB` of spare VRAM failed to recover warm recall (`41.5` vs `62.1 tok/s`), proving the runtime guard's request-adaptive hot-expert cache (`KVMEM_SCORING`) drives warm-turn speed.
2. **One-Shot Long-Context Ingestion:** Set `STRATA_FREEZE_EXPERTS=1`, `STRATA_WDDM_BUDGET=0`, `STRATA_WDDM_MARGIN_MIB=0`, `STRATA_WDDM_OTHERS=0`, and `STRATA_GPU_EXPERTS=4200` (`502.8 tok/s` 128K prefill).
