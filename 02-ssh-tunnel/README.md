# SSH tunnel (SOCKS proxy)

[← Back to main README](../README.md) · Needs a VPS first: [01-vps-setup](../01-vps-setup)

The fastest of the two methods. Covers browser traffic only. One SSH connection, running on port 443, turned into a local SOCKS proxy.

## How it works

```
Browser → OS proxy setting (127.0.0.1:1080) → ssh -D 1080 (on your machine)
        → encrypted SSH, port 443 → VPS → real site
```

On the wire this looks exactly like an ordinary HTTPS connection to a web server - no banner, no site names visible, nothing to fingerprint.

## Setup

1. Edit [`tunnel-loop.cmd`](tunnel-loop.cmd): replace `YOUR_SSH_KEY_PATH` and `YOUR_VPS_IP` with your own values from [01-vps-setup](../01-vps-setup).
2. Put `tunnel-loop.cmd`, `start-tunnel.bat`, and `stop-tunnel.bat` in the same folder.
3. Run `start-tunnel.bat` - it starts the tunnel (self-restarting if it drops) and turns on your OS proxy setting.
4. Run `stop-tunnel.bat` when done - turns the proxy off and closes the tunnel.

| File | Does |
|---|---|
| `tunnel-loop.cmd` | The actual SSH connection, restarts itself if it drops |
| `start-tunnel.bat` | One-click: start the tunnel + turn the Windows proxy on |
| `stop-tunnel.bat` | One-click: turn the proxy off + stop the tunnel |

## Proof it works

[`evidence/ssh-tunnel-proof.txt`](evidence/ssh-tunnel-proof.txt) - real `tshark` output from a live capture.

- One stream, client ↔ `YOUR_VPS_IP:443`, carried **39 MB** in this capture
- Classified as pure ciphertext from the first packet - no readable banner, no site names
- Measured throughput: **~27-34 Mbps** on sites the network was otherwise blocking

## Limits

- Browser only - other apps ignore the OS proxy setting. For whole-device coverage, see [03-vpn-tunnel](../03-vpn-tunnel).
- Carries TCP only. Live voice/video calls (which use UDP) don't work over this.
- Doesn't increase speed on sites that already load directly - it only reaches sites the network was blocking.
