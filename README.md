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
| Specific third-party sites unreachable | Packets to their IPs were dropped with no response at all (different behavior from the "reset" seen on the VPN provider - suggesting two separate filtering mechanisms: a static IP/domain blocklist, plus active fingerprinting of known VPN traffic) |

Fixing the DNS resolver (switching to a public resolver) immediately removed the multi-second page-load delays - that part was a configuration problem, not a deliberate block.

The VPN failures were a different story: both a well-known VPN client and a commercial VPN provider failed in ways that pointed to deliberate, signature-based detection rather than a generic block. That ruled out "just use any VPN" as a fix, and is what led to the next part.

A closer breakdown of exactly how this firewall behaves - the two distinct blocking mechanisms, and what product category typically does this - is in [`docs/firewall-behavior.md`](docs/firewall-behavior.md).

## Why known VPNs don't work, but a private relay does

Any traffic to a **known, published VPN provider's IP range or server hostnames** is easy for a firewall to fingerprint and block - those addresses are public knowledge. A **private relay server with no public reputation** has no signature to match against. That's the entire trick: it isn't a more clever protocol, it's that nobody has listed it anywhere.

## Architecture

```mermaid
flowchart LR
    PC["Client device<br/>(on the restrictive network)"]
    FW{{"Network firewall<br/>(drops unlisted IPs,<br/>resets known VPN providers)"}}
    VM["Private relay VM<br/>(free-tier cloud instance,<br/>outside the restrictive network)"]
    NET["Open internet"]

    PC -- "Path A: SSH dynamic port forward (TCP/443)" --> FW
    PC -- "Path B: WireGuard wrapped in fake-TCP (TCP/custom port)" --> FW
    FW --> VM
    VM --> NET
```

Two independent paths were built to the same relay VM, each solving the problem differently:

### Path A - SSH dynamic port forwarding (the fast one)

- A single SSH connection to the relay VM, running on port 443 instead of the default port 22 (which was blocked outright)
- SSH's `-D` flag turns the local machine into a SOCKS proxy; the OS/browser proxy setting then routes browser traffic through it
- On the wire this looks exactly like an ordinary HTTPS connection to a web server - there is no protocol fingerprint to match against
- Covers browser traffic only; does not touch other applications
- A small watchdog script restarts the SSH process automatically if the connection drops, since a dead tunnel with the proxy setting still pointed at it causes total connection failure until noticed

### Path B - WireGuard wrapped in fake-TCP (the whole-device one)

- WireGuard is a modern VPN protocol, but it runs over UDP, which was being dropped outright
- `udp2raw` wraps the UDP packets so they present as ordinary TCP on the wire, carried over a separate port that was first tested in isolation to confirm it passes the firewall before building anything on top of it
- Covers every application on the device, not just the browser
- Noticeably slower than Path A in testing, due to the extra wrapping/unwrapping and double encryption overhead
- The VPN interior's routing table deliberately excludes the relay VM's own address, otherwise the VM's own return traffic would loop back into the tunnel it's trying to deliver

## Verifying it actually works

Rather than trust "it looks connected," the result was checked three ways:

1. **An external IP check** (`https://www.cloudflare.com/cdn-cgi/trace`) confirmed outbound requests arrived from the relay VM's address, not the local network's address
2. **Packet captures** on both sides confirmed:
   - The SSH tunnel's traffic is high-entropy ciphertext from the very first packet - no identifiable banner, no readable content, indistinguishable from ordinary HTTPS at a glance
   - The fake-TCP wrapper's traffic shows up as generic, undissectable TCP payload - no WireGuard or UDP signature visible on the wire
   - Traffic captured *inside* the tunnel (post-decryption) showed real destination servers being reached, confirming the relay is actually forwarding requests end-to-end rather than just terminating a dead connection
3. **Throughput measurements**, same file, both paths, compared against the direct (unfiltered) connection:

| Path | Measured throughput | Notes |
|---|---|---|
| Direct connection (where unblocked) | ~18-31 Mbps (varied by time of day) | Baseline |
| SSH dynamic port forward | ~27-34 Mbps (on previously-blocked endpoints) | Browser only |
| WireGuard over fake-TCP | ~12-16 Mbps | Whole device, but slower due to wrapping overhead |

## Honest limitations

- **This does not increase bandwidth.** It only reaches endpoints the local network was blocking; where a site was already reachable, the relay path is typically slower than going direct, because of the extra hop.
- **UDP-dependent traffic (live voice/video calls) does not work over the SSH path at all**, since SSH only carries TCP. The WireGuard path is more likely to carry it but was not fully verified for that use case.
- **A relay server only works as long as it stays unlisted.** If its address were ever published or flagged, the same fingerprint-and-block approach that defeated the well-known VPN providers would apply to it too.
- **This is a technical exercise in network diagnostics and firewall traversal, run against a network the author has legitimate access to as a user.** It is not a tool for attacking or compromising systems, and using something like this against a network's acceptable-use policy is a separate question from whether it is technically possible - readers should check their own network's policy before doing something similar.

## Stack

`OpenSSH` (dynamic port forwarding / SOCKS) · `WireGuard` · `udp2raw` (UDP-to-fake-TCP wrapping) · a free-tier cloud VM as the relay · `Wireshark` / `tshark` for verification

---

*Educational write-up of a personal networking project. No real hostnames, IP addresses, or credentials are included above or in this repository.*
