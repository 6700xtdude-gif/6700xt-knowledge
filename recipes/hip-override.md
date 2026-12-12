# Recipe — HIP on `gfx1031` with `HSA_OVERRIDE_GFX_VERSION`

**Verified:** 2026-10-10 · `⚠️ Reported` · **`⚠️ STALE — re-verify`** (>30 days old; note that `PolyStrata 0.1.66` / ROCm `10.2` HIP runs natively on `gfx1031` without this override — see [`../stack/strata.md`](../stack/strata.md) `[S36]` `[S37]`)

Use this only when you specifically need a ROCm/HIP runtime (e.g. PyTorch-ROCm, some vLLM builds).
Prefer Vulkan otherwise — see [`../stack/vulkan.md`](../stack/vulkan.md).

## The override

ROCm does not officially support `gfx1031` (see [`../stack/rocm-windows.md`](../stack/rocm-windows.md)),
so you pretend the card is `gfx1030`:

```powershell
# current session
$env:HSA_OVERRIDE_GFX_VERSION = "10.3.0"
```

```powershell
# persistent for your user
[Environment]::SetEnvironmentVariable("HSA_OVERRIDE_GFX_VERSION","10.3.0","User")
```

```bash
# Linux / Omarchy
export HSA_OVERRIDE_GFX_VERSION=10.3.0
```

## Verify ROCm sees the card

```powershell
rocminfo | Select-String 'gfx'
```

You want to see `gfx1030` (the overridden identity) and no fatal HIP errors.

## Cautions

- The override makes the runtime *believe* it's a different part; some kernels will miscompute or
  crash. If you see NaNs, garbage output, or hard crashes, drop the override or drop to Vulkan.
- Whether it is still needed on standalone ROCm 7.15+ / PyTorch-ROCm is an **open question**. Try without it first (`PolyStrata 0.1.66` ROCm 10.2 HIP and Unsloth's bundled ROCm 7.14 `llama.cpp` both run on `gfx1031` without `HSA_OVERRIDE_GFX_VERSION`). `🧪 Untested` (standalone PyTorch/vLLM)

## Related

- Native HIP (no WSL): [`../stack/hip.md`](../stack/hip.md)
- ROCm 7.14 ↔ Adrenalin 26.6.4 coupling: [`../stack/rocm-windows.md`](../stack/rocm-windows.md)
