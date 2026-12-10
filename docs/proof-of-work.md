# Proof of work - both approaches, verified

[← Back to README](../README.md) · [VPS setup guide](vps-setup-guide.md)

> [!NOTE]
> Two independent paths were built through the VPS described in the [setup guide](vps-setup-guide.md). Both were verified with real packet captures (Wireshark/tshark), not just "it looks connected." Full evidence below - real IP replaced with `YOUR_RELAY_IP` throughout.

---

## Approach 1 - SSH dynamic port forward (the fast one)

**What it is:** a single SSH connection on port 443, turned into a local SOCKS proxy (`-D 1080`), which the browser is pointed at via the OS proxy setting.

**Status: working.** A previously-blocked site opened through it; the exit IP seen externally matched the relay VM.

**Evidence:** [`evidence/1-ssh-tunnel-proof.txt`](evidence/1-ssh-tunnel-proof.txt)
- One stream, client ↔ `YOUR_RELAY_IP:443`, carried **39 MB** in this capture
- On the wire it is pure ciphertext from the very first packet - no readable banner, no site names
- Indistinguishable from an ordinary HTTPS connection to any web server

---

## Approach 2 - WireGuard over fake-TCP (the whole-device one)

**What it is:** WireGuard (a VPN protocol) wrapped in `udp2raw`'s fake-TCP disguise, since the network dropped UDP outright. Covers every application on the device, not just the browser.

**Status: working.** Real handshake confirmed, measured throughput, verified against a live listener before building anything on top.

**Evidence, two parts:**

**(a) The disguised outer traffic** - [`evidence/2-vpn-faketcp-proof.txt`](evidence/2-vpn-faketcp-proof.txt)
- One stream, client ↔ `YOUR_RELAY_IP:4444`, carried **521 KB**
- tshark cannot recognize it as WireGuard or UDP at all - classified as plain, meaningless "data"
- That's the fake-TCP wrapper working as intended: hides the real protocol from anything inspecting the traffic

**(b) The real traffic inside the tunnel** - [`evidence/3-inside-tunnel-proof.txt`](evidence/3-inside-tunnel-proof.txt)
- Captured on the WireGuard virtual interface (address `10.8.0.2`), not the real network-facing address
- Shows real destination IPs (Google/CDN ranges) being reached on port 443
- Proves the relay is actually fetching and forwarding real traffic end-to-end, not just holding a dead connection open

---

## Measured results (both paths)

| Path | Measured throughput | Covers |
|---|---|---|
| Direct, unfiltered (baseline) | ~18-31 Mbps (varies by time of day) | n/a |
| SSH dynamic port forward | ~27-34 Mbps on sites the network already blocks | Browser only |
| WireGuard over fake-TCP | ~12-16 Mbps | Every application |

> [!WARNING]
> Neither path makes the connection faster than the underlying network allows - they only reach destinations the network was blocking. Where a site is already reachable directly, the tunneled path is typically slower because of the extra hop through the relay.

---

## Why this held up

Both paths were tested **before** anything was built on top of them - the firewall rule, the port, and the handshake were each confirmed working in isolation first (see [setup guide, Part 5](vps-setup-guide.md#part-5---move-ssh-to-port-443)). Everything above is a real, repeatable test result pulled from the capture files with `tshark`, with only the relay's IP address removed from the written evidence.
