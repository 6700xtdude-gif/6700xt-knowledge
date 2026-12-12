# Recipe — Dual-GPU Display Offload (Headless RX 6700 XT on Windows 11)

**Verified:** 2026-12-11 · `✅ Verified` · `[S37]`

Goal: move Windows desktop compositing (`dwm.exe`), browser/IDE surfaces, and RDP VRAM (`~398–915 MiB`) off the `RX 6700 XT` onto a cheap slot-powered secondary GPU (`GTX 1050 Ti` 4 GB on `PCIEX4`), leaving `~100%` of the 6700 XT's `12 GB` VRAM for MoE experts and KV cache.

## Hardware & BIOS Checklist

1. **Install secondary card in `PCIEX4`:** A slot-powered 75 W card (`GTX 1050 Ti`) needs zero extra PCIe power cables.
   - *Motherboard lane gotcha (`B550 AORUS PRO AC`):* Keep `M2B_SB` empty so the `PCIEX4` slot stays active; put a second NVMe in an adapter on `PCIEX2` if needed.
2. **Plug the monitor into the secondary GPU** (`HDMI` / `DisplayPort` on the `GTX 1050 Ti`, not the `RX 6700 XT`).
3. **Set BIOS primary display output:** Set `Initial Display Output = PCIe 2 Slot` (keeps `Above 4G Decoding = Enabled`, `CSM = Disabled`, `Re-Size BAR = Auto` so the 6700 XT keeps its `16,384 MiB` BAR0 `MemLarge` aperture).
4. **Driver note on Pascal (`GTX 1050 Ti`):** `nvidia-smi` reports `CUDA 13.0` as the driver runtime ceiling, while CUDA 13 toolkit dropped Pascal (`sm_61`) — use driver `582.78` (`R580`) and Vulkan / CUDA 12.x / DirectML binaries if running tiny helper models on it.

## Measured Result on Bare Metal (`2026-12-11`)

- **DXGI Adapter Order:** `#0` NVIDIA GeForce GTX 1050 Ti (`4,004 MiB`, `1920×1200`) · `#1` AMD Radeon RX 6700 XT (`12,242 MiB`, headless).
- **Idle Dedicated VRAM:** `RX 6700 XT` dropped from `881–915 MiB` to **`0.00–9.27 MiB`** (`strata` sees `18–24 MiB`, **`-890 MiB` reclaimed**), lifting initial loaded MoE experts from `3,585` to **`4,072`** (`+487` experts, `+13.6%`).
- **Device Index Shift:**
  - **PolyStrata (`--backend hip --gpu 0`):** Unchanged — HIP enumerates AMD GPUs only, so `--gpu 0` still targets the `RX 6700 XT`.
  - **`llama.cpp` Vulkan (`--device Vulkan1`):** Shifts from `Vulkan0` to `Vulkan1` because the display GPU (`GTX 1050 Ti`) becomes `Vulkan0` / `DXGI #0`.

## Verification (PowerShell)

```powershell
# Verify DXGI dedicated GPU memory per adapter (non-admin)
Get-Counter '\GPU Adapter Memory(*)\Dedicated Usage' |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object InstanceName, @{N='MiB';E={[math]::Round($_.CookedValue/1MB,2)}}
```

## Related

- [`../hardware/6700xt.md`](../hardware/6700xt.md)
- [`../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md`](../benchmarks/2026-12-11-polystrata-qwen4-128k-and-display-offload.md)
