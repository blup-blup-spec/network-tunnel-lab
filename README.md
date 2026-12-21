# Tunneling out of a restrictive campus-style network

A hands-on networking project: diagnosing why a restrictive local network was slow and partially blocked, then building two independent paths out through a self-hosted relay, verified with packet captures.

## The problem

On a shared institutional Wi-Fi network, several things were broken at once:

- Pages hung for several seconds before loading at all
- A well-known consumer VPN client could not establish a connection
- A major commercial VPN provider's app could reach its login page but not its actual VPN servers
- Certain third-party websites were unreachable, while most of the open internet worked fine

The instinct was "the network is just slow." The real picture turned out to be more specific.

## Diagnosis

| Symptom | Root cause found |
|---|---|
| Pages hanging ~7s before loading | The network's own DNS resolver was not responding; the OS was waiting out a timeout before falling back to a secondary resolver |
| VPN client stuck on "Connecting" forever | The client's UDP-based protocol was being silently dropped |
| VPN provider's API unreachable, but its marketing site loaded fine | TLS connections to the VPN's own API/server hostnames were being reset mid-handshake - a sign of SNI/hostname-based filtering, not a blanket block |
| Specific third-party sites unreachable | Packets to their IPs were dropped with no response at all |

Fixing the DNS resolver (switching to a public resolver) immediately removed the multi-second page-load delays - that part was a configuration problem, not a deliberate block.

The VPN failures were a different story. Both the well-known VPN client and the commercial VPN provider failed in ways that pointed to deliberate, signature-based detection, not a generic block.

## What kind of firewall does this

Two distinct behaviors were observed: a **silent packet drop** for blocked third-party sites (no response at all - a static IP/destination blocklist, the simplest form of blocking), and an **active TLS reset mid-handshake** specifically for known VPN providers (the connection gets further, then is killed the moment the firewall recognizes the hostname or certificate pattern - this needs deep packet inspection, not just an IP list).

That combination - a static blocklist plus signature-based VPN detection - is a standard feature set of commercial "next-generation firewall" appliances marketed to educational institutions (Fortinet FortiGate, Sophos XG, Palo Alto, and similar products all offer this). This is an inference from behavior, not a confirmed vendor identification - the device itself was never accessed.

**Why a private relay gets through where known VPNs don't:** VPN-detection works by matching traffic against a database of known providers' server addresses and protocol fingerprints. A privately hosted relay on a generic cloud VM has never been published anywhere as "a VPN server," so there's nothing for the detection engine to match against. It isn't a cleverer protocol - it's simply unlisted. The same detection that defeated the well-known VPN providers in testing would very likely catch this relay too, the moment its address appeared on any list the firewall's vendor maintains.

## Setup, in order

1. **[01-vps-setup](01-vps-setup)** - get a VPS (a free-tier Oracle Cloud VM is used as the example, any provider works)
2. **[02-ssh-tunnel](02-ssh-tunnel)** - the fast path, browser only (SSH dynamic port forwarding)
3. **[03-vpn-tunnel](03-vpn-tunnel)** - the whole-device path, slower (WireGuard wrapped in fake-TCP)

Each folder has its own README, its own scripts, and its own packet-capture proof that it actually works.

## Measured results

| Path | Measured throughput | Covers |
|---|---|---|
| Direct connection (where unblocked) | ~18-31 Mbps (varied by time of day) | Baseline |
| SSH dynamic port forward | ~27-34 Mbps (on previously-blocked endpoints) | Browser only |
| WireGuard over fake-TCP | ~12-16 Mbps | Whole device |

## Honest limitations

- **This does not increase bandwidth.** It only reaches endpoints the local network was blocking; where a site was already reachable, the relay path is typically slower than going direct, because of the extra hop.
- **UDP-dependent traffic (live voice/video calls) does not work over the SSH path at all**, since SSH only carries TCP.
- **A relay server only works as long as it stays unlisted.** If its address were ever published or flagged, the same fingerprint-and-block approach that defeated the well-known VPN providers would apply to it too.
- **This is a technical exercise in network diagnostics and firewall traversal, run against a network the author has legitimate access to as a user.** It is not a tool for attacking or compromising systems. Using something like this against a network's acceptable-use policy is a separate question from whether it is technically possible - readers should check their own network's policy before doing something similar.

## Stack

`OpenSSH` (dynamic port forwarding / SOCKS) · `WireGuard` · `udp2raw` (UDP-to-fake-TCP wrapping) · a free-tier cloud VM as the relay · `Wireshark` / `tshark` for verification

---

*Educational write-up of a personal networking project. No real hostnames, IP addresses, or credentials are included above or in this repository.*
