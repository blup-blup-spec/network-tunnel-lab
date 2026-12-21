# VPN (WireGuard over fake-TCP)

[← Back to main README](../README.md) · Needs a VPS first: [01-vps-setup](../01-vps-setup)

Slower than the SSH tunnel, but covers every application on the device, not just the browser.

## How it works

WireGuard is a modern VPN protocol, but it runs over UDP - which most restrictive networks drop outright. `udp2raw` wraps the UDP packets so they present as ordinary TCP on the wire.

```
Any app → WireGuard (encrypts everything) → udp2raw client (disguises as fake-TCP)
        → port 4444 → VPS → udp2raw server (unwraps) → WireGuard (decrypts) → real internet
```

## Client setup (your machine)

1. Install [WireGuard for Windows](https://www.wireguard.com/install/).
2. Download [`udp2raw-multiplatform`](https://github.com/wangyu-/udp2raw-multiplatform/releases) and install [Npcap](https://npcap.com/#download) (tick "WinPcap API-compatible Mode").
3. Edit [`start-vpn-client.cmd`](start-vpn-client.cmd): replace `YOUR_VPS_IP` and `YOUR_UDP2RAW_PASSWORD`.
4. Edit [`vpn-start.ps1`](vpn-start.ps1): replace `YOUR_WIREGUARD_CLIENT_CONF_PATH` with the path to your WireGuard config (generate it using the server template below - `wg genkey` / `wg pubkey`).
5. Run `vpn-start.ps1` to turn it on (auto-rolls back if the handshake fails), `vpn-stop.ps1` to turn it off.

## Server setup (the VPS)

1. Install WireGuard: `sudo apt install wireguard`
2. Generate keys: `wg genkey | tee server.key | wg pubkey > server.pub` (do the same for a client keypair)
3. Fill in [`wireguard-server.conf.example`](wireguard-server.conf.example) with your keys, save as `/etc/wireguard/wg0.conf`, then `sudo systemctl enable --now wg-quick@wg0`
4. Install [`udp2raw`](https://github.com/wangyu-/udp2raw/releases) on the VPS, fill in a password in [`udp2raw-server.service.example`](udp2raw-server.service.example), save as `/etc/systemd/system/udp2raw.service`, then `sudo systemctl enable --now udp2raw`
5. Open port 4444 (TCP) in your cloud provider's firewall console **and** test it's actually reachable before building anything on top - see the main README for why this matters.

## Proof it works

- [`evidence/vpn-faketcp-proof.txt`](evidence/vpn-faketcp-proof.txt) - the disguised outer traffic: `tshark` cannot recognize it as WireGuard or UDP at all, classified as plain, meaningless "data." That's the disguise working.
- [`evidence/inside-tunnel-proof.txt`](evidence/inside-tunnel-proof.txt) - captured on the WireGuard virtual interface: shows real destination IPs being reached, proving the relay actually forwards traffic rather than holding a dead connection.
- Measured throughput: **~12-16 Mbps** (slower than the SSH tunnel, due to the extra wrapping/encryption layer).

## Limits

- The VPN's routing table (`AllowedIPs`) must exclude the VPS's own address, or its return traffic loops back into the tunnel it's trying to deliver.
- Slower than [02-ssh-tunnel](../02-ssh-tunnel) - use this only when you need coverage beyond the browser.
- While it's on, the local network's own internal sites (intranet, etc.) stop resolving, since everything routes out through the VPS.
