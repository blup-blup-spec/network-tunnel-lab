# Scripts

These are the real automation scripts used in this project, with every
identifying value replaced by a placeholder (`YOUR_RELAY_IP`,
`YOUR_UDP2RAW_PASSWORD`, etc). Fill in your own values before using
them - nothing here will work as-is, by design.

## client/ - runs on the local machine

| File | Purpose |
|---|---|
| `start-tunnel.bat` / `stop-tunnel.bat` | One-click start/stop for Path A (SSH SOCKS proxy + OS proxy setting) |
| `tunnel-loop.cmd` | Keeps the SSH tunnel alive, auto-restarting it if it drops |
| `start-vpn-client.cmd` | Starts the udp2raw client for Path B (fake-TCP wrapper) |
| `vpn-start.ps1` / `vpn-stop.ps1` | One-click start/stop for Path B (WireGuard + udp2raw), with automatic rollback if the handshake never completes |

## relay/ - runs on the cloud VM

| File | Purpose |
|---|---|
| `wireguard-server.conf.example` | WireGuard server config template (keys and IP are placeholders) |
| `udp2raw-server.service.example` | systemd unit that runs the udp2raw server as a background service |

## Required substitutions

| Placeholder | Replace with |
|---|---|
| `YOUR_RELAY_IP` | your relay VM's public IP |
| `YOUR_UDP2RAW_PASSWORD` | a password you generate yourself (12+ chars, letters/digits only) |
| `YOUR_SSH_KEY_PATH` | path to your own SSH private key |
| `YOUR_WG_SERVER_PRIVATE_KEY` / `YOUR_WG_CLIENT_PUBLIC_KEY` | generate with `wg genkey` / `wg pubkey` - never reuse the examples below |
