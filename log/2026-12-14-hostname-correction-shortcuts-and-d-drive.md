# 2026-12-14 — Hostname correction, shortcut elevation, and D: BitLocker diagnosis

**Machine:** `HMS_6700XT` (active) → `HMS-6700XT` (pending reboot) · Windows 11 Pro · RX 6700 XT
**Goal:** Apply the intended dash hostname, make the OpenCode/Antigravity desktop shortcuts run elevated, and diagnose the "yellow caution" on the second SSD (`D:`, `RUFUS_BOOT`).
**Result:** ⚠️ partial — rename queued (reboot required); shortcuts elevated; `D:` is healthy and mid-BitLocker-decryption, so **no format was performed**; 3D2A share still pending.

## Context

`COMPACT.md` recorded the host as `HMS-6700XT` "verified post-reimage `2026-12-08`". The live machine reported `HMS_6700XT` (underscore), so the earlier rename did not stick. The Principal requested the dash spelling, elevated desktop shortcuts, and believed `D:` was locked and needed a move-to-`C:` / format / move-back cycle.

## Steps

```powershell
hostname
Get-CimInstance Win32_ComputerSystem | Select-Object Name
manage-bde -status D:
Get-Disk | Select-Object Number,FriendlyName,HealthStatus,OperationalStatus
Rename-Computer -NewName 'HMS-6700XT' -Force
```

Shortcut elevation (per-user, reversible; `.lnk.bak` backups kept):

```powershell
$b=[IO.File]::ReadAllBytes($p); $b[0x15]=$b[0x15] -bor 0x20; [IO.File]::WriteAllBytes($p,$b)
```

## Output

```text
Active: HMS_6700XT
Pending: HMS_6700XT
Rename-Computer OK -> registry pending now: HMS-6700XT
WARNING: The changes will take effect after you restart the computer HMS_6700XT.

Volume D: [RUFUS_BOOT]
  Conversion Status:    Decryption in Progress
  Percentage Encrypted: 51.4% -> 50.5% (sampled over ~2 min)
  Protection Status:    Protection Off
  Lock Status:          Unlocked
  Key Protectors:       None Found

Disk 1  SPCC M.2 PCIe SSD  931.5 GB  Healthy  Online  GPT
```

## Findings

- **Hostname was wrong in the record (`✅ Verified: 2026-12-14`):** active name was `HMS_6700XT`; `Rename-Computer` to `HMS-6700XT` succeeded and is pending reboot.
- **`D:` is not locked or failing (`✅ Verified: 2026-12-14`):** BitLocker reports `Unlocked`, `Protection Off`, `Decryption in Progress`; the Explorer yellow-caution overlay is the decryption-in-progress indicator. The second SSD is `Healthy`/`Online`.
- **Decryption is progressing (`✅ Verified: 2026-12-14`):** `51.4% → 50.5%` over ~2 minutes. No format is needed; the overlay clears when it reaches 0%.
- **`D:` holds live work (`✅ Verified: 2026-12-14`):** `Shared_3D2A` (2.48 GB), `backups`, `promethevs`, `taylormade_m4`; ~616 GB used of 1 TB.
- **Shortcuts elevated (`✅ Verified: 2026-12-14`):** `OpenCode.lnk` and `Antigravity.lnk` `LinkFlags` bit 13 (`RunAsUser`) set; a UAC prompt will appear on launch.

## 3D2A share setup (2026-12-14)

Set up on the Principal's approval ("Both" — direct link + SSH/scp and SMB):

```powershell
# Direct link: Ethernet static 10.10.10.1/24, no gateway, profile Private
New-NetIPAddress -InterfaceAlias 'Ethernet' -IPAddress '10.10.10.1' -PrefixLength 24
Set-NetConnectionProfile -InterfaceAlias 'Ethernet' -NetworkCategory Private

# Dedicated local account + SMB share of D:\Shared_3D2A
New-LocalUser -Name '3d2a' -PasswordNeverExpires -AccountNeverExpires
New-SmbShare -Name 'Shared_3D2A' -Path 'D:\Shared_3D2A' -ChangeAccess '3d2a'
New-NetFirewallRule -DisplayName 'Shared_3D2A SMB (direct link)' -Direction Inbound `
    -Action Allow -Protocol TCP -LocalPort 445 -RemoteAddress '10.10.10.0/24' -Profile Any
```

Results (`✅ Verified: 2026-12-14`):

- `10.10.10.1/24` reached `Preferred`; `10.10.10.2` (3D2A) answers ping and TCP `22`/`139`/`445`.
- `\\10.10.10.1\Shared_3D2A` maps and lists files when authenticated as `3d2a`.
- Firewall rule for TCP `445` is enabled and scoped to `10.10.10.0/24`.
- No private key existed locally, so a new ed25519 key was generated at
  `C:\Users\6700xt\.ssh\id_ed25519`; its public key is staged at
  `D:\Shared_3D2A\3d2a_worker\hms6700xt_id_ed25519.pub`, and `~/.ssh/config` defines alias `3d2a`.
- `ssh 3d2a` resolves to `WLH@10.10.10.2` (the 3D2A account is `WLH`); auth returns
  `Permission denied (publickey)` until the new public key is authorized on 3D2A.
- **Gotcha (`✅ Verified: 2026-12-14`):** PowerShell refuses to execute a `.ps1` directly from a UNC
  path (`\\host\share\x.ps1` → "not recognized as the name of a cmdlet"). Copy it to a local path
  first. Also, an elevated window does not see drive mappings made in a non-elevated window, so
  authenticate to the share with `net use` **inside** the elevated session.

## SMB identity troubleshooting (2026-12-14, later the same evening)

- **The share works; the client identity was wrong (`✅ Verified: 2026-12-14`):** an active SMB
  session `10.10.10.2 → HMS-6700XT\3d2a` exists, and a server-side `New-SmbMapping` as `3d2a`
  succeeds. The failing `4625` events are attempts as `3D2A-STUDIO\WLH` (`0xc0000064`, no such
  local user) and `HMS-6700XT\6700XT` (`0xc000006a`, bad password). Explorer defaults to the
  logged-in Windows account, which does not exist on this host.
- **Fix (`✅ Verified: 2026-12-14`):** on 3D2A, `net use * /delete /y`, remove stale `cmdkey`
  entries for `10.10.10.1` / `HMS-6700XT` / `3d2a_share`, then remap with
  `net use Z: \\10.10.10.1\Shared_3D2A /user:3d2a <password>`. An existing session causes error
  1219, so clear it first.

## Follow-ups

- [ ] Reboot to apply `HMS-6700XT`; re-read with `hostname` and update `COMPACT.md` status.
- [ ] Let `manage-bde -status D:` reach `Fully Decrypted`; do **not** format.
- [ ] On 3D2A-STUDIO (`WLH`), in an **elevated** PowerShell: `net use` the share, copy
      `Setup-3D2A-OpenSSH.ps1` + `hms6700xt_id_ed25519.pub` to a local folder, then run the script
      with `-PubKeyPath` pointing at the local `.pub`. Do not execute the script from the UNC path.
      Alternatively append the public key to `C:\ProgramData\ssh\administrators_authorized_keys`
      (ACL: Administrators + SYSTEM only) and `Restart-Service sshd`.
- [ ] Rotate the `3d2a` SMB password (delivered in-session, not stored in this KB).
