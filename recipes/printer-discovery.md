# Printer network discovery — sleep-aware probing

**Verified:** 2026-12-04 · `✅ Verified` · *Scope note: general Windows LAN utility recipe (outside core RX 6700 XT GPU inference)*

## Findings (Example: Canon MF8020WC, `192.168.x.x`, `<YOUR_WIFI_SSID>`)

- ICMP/ARP and naive port sweeps miss the printer in low-power/sleep: ARP entry shows
  `Incomplete` / `00-00-00-00-00-00`, ping 100% loss, all ports closed.
- HTTP/TCP probe on port 80 wakes the web stack; afterward HTTP 200, ports 80/9100/515
  open (~66 ms RTT, 50% ping reply is normal-ish). Industrial/canonical discovery should
  not rely on ICMP as "printer is alive".
- Confirmed ports on the MF8020WC: 80 (web UI), 9100 (JetDirect), 515 (LPD). 631 (IPP) closed.

## Recipe

1. TCP-connect probe to port 80 (wakes the printer).
2. Sweep 9100/515/631/80 after waking.
3. Confirm via HTTP 200 + Canon string match before concluding.

**Confidence: verified 2026-12-04.**
