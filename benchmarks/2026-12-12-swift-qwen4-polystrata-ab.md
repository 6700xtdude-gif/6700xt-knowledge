# UkisAI Swift-Qwen4-35B-A3B (`Q4_K_M` & `Q8_0`) vs. Stock Qwen4-35B-A3B on PolyStrata HIP

**Verified:** 2026-12-12 · `✅ Verified` · `[S34]` `[S36]` `[S38]`

> **Run Parameters:** `seed=6700`, `effort=xhigh`, `max_output_tokens=4096` (plus resolved `8192` re-run for `code_lru`), `n=1` single runs on headless `RX 6700 XT` (`PCIEX16`, desktop on `GTX 1050 Ti`), `PolyStrata 0.1.66` HIP, `Q8_0` KV, `STRATA_WDDM_BUDGET=0`, `STRATA_WDDM_MARGIN_MIB=256`.

---

## 1. Model Artifacts Verified (`GGUF` & Tensors)

- **Swift `Q4_K_M`** (`bartowski/ukisai_Swift-Qwen4-35B-A3B-GGUF`, single file, `33.65 GiB`): `qwen4exp`, `912` tensors, `30` `blk.40` (`6` `nextn`) MTP tensors, `7` PLE tensors `[S34]`.
- **Swift `Q8_0`** (`bartowski/ukisai_Swift-Qwen4-35B-A3B-GGUF`, 2 shards, `55.88 GiB`): `qwen4exp`, `912` tensors, `30` `blk.40` (`6` `nextn`) MTP tensors (`Q8_0`), `7` PLE tensors (`Q8_0`) `[S34]`.
- **Note:** `--mtp-hnorm` does not exist in `PolyStrata 0.1.66` (`strata-poly.exe`).

---

## 2. 4-Way Aggregate Comparison (5-Prompt Native Suite, `4K` Cap & Resolved `8K` `code_lru`)

| Config | 4K Wall (s) | 8K Wall (s) | 4K / 8K Think Toks | 4K / 8K Total Toks | Weighted Decode | 4.5K Prefill | Draft Accept | Peak VRAM / RAM | Strict Quality |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Control: Stock `UD-Q4_K_M` + MTP | 281.70 | 303.42 | 11,270 / 11,408 | 16,231 / 17,601 | 61.3 tok/s | 583.3 tok/s | 79.98% | 10.63 / 37.9 GiB | 3/5 |
| **Swift `Q4_K_M` + MTP (Speed)** | **167.89 (-40.4%)** | **207.23 (-31.7%)** | **7,490 / 9,293** | **10,945 / 14,193** | **72.1 tok/s** | **605.8 tok/s** | 80.26% | 10.66 / 38.1 GiB | **5/5** |
| Swift `Q4_K_M` + Stock DFlash2 | 188.41 (-33.1%) | 195.61 (-35.5%) | 8,108 / 7,836 | 12,484 / 12,950 | 70.2 tok/s | 595.9 tok/s | 58.28% | 10.66 / 38.5 GiB | 4/5 |
| **Swift `Q8_0` + MTP (Precision)** | **260.92 (-7.4%)** | **289.00 (-4.8%)** | **8,653 / 9,918** | **13,932 / 15,808** | **56.2–57.3 tok/s** | **530.1 tok/s** | **84.98–85.37%** | **10.75 / 61.6 GiB** | **5/5** |

---

## 3. Per-Prompt Breakdown (`4096` Cap + `8192` `code_lru` Re-Run)

### 3.1 `4096`-Token Cap Suite

| Prompt | Config | Wall (s) | Think / Out / Total | Decode (tok/s) | Prefill (tok/s) | Draft Accept | Peak VRAM (MiB) | Quality Check |
|---|---|---:|---:|---:|---:|---:|---:|---|
| `code_lru` | `stock_mtp` | 64.88 | 2631 / 1465 / 4096 | 63.8 | 111.6 | 86.2% (2536/2942) | 10509.0 | FAIL: hit 4096 cap |
| `code_lru` | `swift_mtp` | 63.72 | 3088 / 1008 / 4096 | 71.3 | 11.2 | 83.84% (2474/2951) | 10918.9 | FAIL: hit 4096 cap |
| `code_lru` | `swift_dflash2` | 54.91 | 2616 / 1480 / 4096 | 75.6 | 114.2 | 60.38% (2746/4548) | 10511.0 | FAIL: hit 4096 cap |
| `code_lru` | `swift_q8_mtp` | 74.66 | 1830 / 2266 / 4096 | 55.9 | 60.1 | 89.10% (2526/2835) | 10456.2 | FAIL: hit 4096 cap |
| `prose_hw` | `stock_mtp` | 71.32 | 3088 / 718 / 3806 | 54.1 | 92.7 | 65.46% (1963/2999) | 10444.7 | PASS (3 paras, 3455 chars) |
| `prose_hw` | `swift_mtp` | 42.49 | 2003 / 807 / 2810 | 67.3 | 127.7 | 69.14% (1512/2187) | 10403.0 | PASS (3 paras, 3194 chars) |
| `prose_hw` | `swift_dflash2` | 53.72 | 2103 / 939 / 3042 | 57.5 | 128.2 | 50.41% (1410/2797) | 10510.9 | PASS (3 paras, 3851 chars) |
| `prose_hw` | `swift_q8_mtp` | 69.63 | 2517 / 1043 / 3560 | 51.9 | 88.2 | 72.40% (1889/2609) | 10391.9 | PASS (3 paras, 4545 chars) |
| `reason_math` | `stock_mtp` | 69.46 | 3088 / 1008 / 4096 | 64.7 | 12.8 | 84.17% (2510/2982) | 10882.6 | FAIL: hit 4096 cap |
| `reason_math` | `swift_mtp` | 33.37 | 1677 / 897 / 2574 | 78.9 | 158.6 | 85.27% (1580/1853) | 10354.8 | PASS (`FINAL: 42`) |
| `reason_math` | `swift_dflash2` | 29.36 | 1604 / 881 / 2485 | 86.8 | 142.8 | 67.94% (1748/2573) | 10510.9 | PASS (`FINAL: 42`) |
| `reason_math` | `swift_q8_mtp` | 64.67 | 2904 / 1090 / 3994 | 62.7 | 99.0 | **91.59%** (2525/2757) | 10391.9 | PASS (`FINAL: 42`) |
| `code_algo` | `stock_mtp` | 58.91 | 2110 / 1557 / 3667 | 63.1 | 185.7 | 83.98% (2234/2660) | 10495.5 | PASS (7/7 edge cases) |
| `code_algo` | `swift_mtp` | 15.33 | 559 / 543 / 1102 | 75.8 | 230.3 | 85.8% (683/796) | 10354.6 | PASS (7/7 edge cases) |
| `code_algo` | `swift_dflash2` | 33.78 | 1463 / 897 / 2360 | 71.7 | 194.2 | 57.13% (1495/2617) | 10510.9 | PASS (7/7 edge cases) |
| `code_algo` | `swift_q8_mtp` | 35.76 | 1217 / 696 / 1913 | 55.4 | 136.5 | 86.51% (1161/1342) | 10391.9 | PASS (7/7 edge cases) |
| `haystack_4_5k` | `stock_mtp` | 17.14 | 353 / 213 / 566 | 59.9 | 583.3 | 85.11% (343/403) | 10369.7 | PASS (`ALPHA-31415` + `#0142`) |
| `haystack_4_5k` | `swift_mtp` | 12.97 | 163 / 200 / 363 | 65.7 | 605.8 | 80.52% (215/267) | 10357.1 | PASS (`ALPHA-31415` + `#0142`) |
| `haystack_4_5k` | `swift_dflash2` | 16.65 | 322 / 179 / 501 | 54.4 | 595.9 | 43.13% (267/619) | 10915.2 | PASS (`ALPHA-31415` + `#0142`) |
| `haystack_4_5k` | `swift_q8_mtp` | 16.19 | 185 / 184 / 369 | 48.2 | 530.1 | 88.24% (225/255) | 11002.9 | PASS (`ALPHA-31415` + `#0142`) |

### 3.2 Resolved `code_lru` at `8192` Max Output Tokens

| Arm (`code_lru` @ 8K) | Wall (s) | Think / Out / Total | Decode (tok/s) | Draft Accept (%) | Peak VRAM / RAM | Independent Harness | Self-Tests (`__main__`) |
|---|---:|---:|---:|---:|---:|---|---|
| `stock_mtp` | 86.60 | 2769 / 2697 / 5466 | 63.6 | 85.78% (3396/3959) | 10509.0 MiB / 38.03 GiB | **PASS** | **FAIL** (9/10 — `_head.prev` sentinel bug) |
| `swift_mtp` | 103.06 | 4891 / 2453 / 7344 | 71.7 | 85.56% (4503/5263) | 10515.2 MiB / 38.92 GiB | **PASS** | **PASS** (10/10 OK) |
| `swift_dflash2` | 62.11 | 2344 / 2218 / 4562 | 74.3 | 59.21% (3027/5112) | 10511.0 MiB / 38.60 GiB | **PASS** | **FAIL** (7/8 — MRU/LRU order mismatch) |
| `swift_q8_mtp` | 102.74 | 3095 / 2877 / 5972 | 58.8 | 88.84% (3694/4158) | 10422.3 MiB / 61.62 GiB | **PASS** | **PASS** (core harness + own tests OK) |

---

## 4. KVMem Long-Context Stress Test: 32K & 128K Needles (`xhigh` Thinking ON)

Same Phase 13 KVMem flags (`--context 262144 --budget 16384 --reserve 2048 --prefill 256 --host-mib 12288 --kv-type q8_0 --draft-method mtp --mtp-drafts 2`, `STRATA_WDDM_BUDGET=0`, `STRATA_WDDM_MARGIN_MIB=256`), `xhigh` thinking ON, `seed=6700`, `max_output_tokens=1536`, 32K (`BRAVO-67009` @ 35% depth) & 128K (`CHARLIE-94217` @ 25% depth):

| Config | 32K T1 pp / tg | 32K T2 tg / TTFT / Cached | 128K T1 pp / tg (Wall) | 128K T2 tg / TTFT / Cached (Wall) | 128K MTP (T1 / T2) | Peak VRAM / Shared | Peak RAM / Pagefile | Needles |
|---|---|---|---|---|---|---|---|---|
| **Swift `Q4_K_M` + KVMem** | **538.6 / 60.5 tok/s** | **68.2 tok/s** / 2.04 s / 32,122 | **467.9 / 58.2 tok/s** (285.7 s) | **61.1 tok/s** / 2.71 s / 128,474 (8.72 s) | 79.3% / 64.1% | 10,910 / 1,024 MiB | **39.84 GiB** / 16 MB | **2/2 PASS** |
| **Swift `Q8_0` + KVMem** | 413.7 / 48.5 tok/s | 48.9 tok/s / 5.39 s / 31,605 | 386.7 / 46.1 tok/s (342.8 s) | 47.8 tok/s / 3.20 s / 128,474 (11.00 s) | **81.5% / 77.8%** | 11,159 / 1,024 MiB | **62.91 GiB** / 16 MB | **2/2 PASS** |

---

## 5. Verified Takeaways

1. **Speed Winner (`Swift Q4_K_M + MTP`):** Cut 5-prompt wall-clock by `-40.4%` (`4K`) / `-31.7%` (`8K`) via `-33.5%` / `-18.5%` fewer thinking tokens and `72.1 tok/s` weighted decode (`5/5` strict pass). Bartowski `Q4_K_M` settled at `4,221` VRAM experts (`7.06 GiB`) vs Unsloth `UD-Q4_K_M` at `3,902` (`7.00 GiB`), compounding Swift's shorter reasoning trace. At 128K KVMem, it ran faster than `Unbound-BF16` (`467.9` pp, `58.2 / 61.1 tok/s`) using `25.6 GiB` less RAM (`39.84 GiB`).
2. **Precision Tier (`Swift Q8_0 + MTP`):** Still beat Stock `UD-Q4_K_M` end-to-end (`260.92 s` vs `281.70 s` on 4K; `289.00 s` vs `303.42 s` on 8K) with `5/5` strict pass and the highest MTP acceptance (`85.37%` overall, `91.59%` peak) while staying at `62.91 GiB` RAM / `16 MB` pagefile at 128K.
3. **Launcher:** [`../scripts/windows/Start-PolyStrataQwen4.ps1`](../scripts/windows/Start-PolyStrataQwen4.ps1).
