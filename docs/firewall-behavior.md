# What the firewall is actually doing

[← Back to README](../README.md)

This documents the specific blocking mechanism observed from the client side - inferred purely from connection behavior, since the firewall device itself was never accessed. No vendor or product is confirmed; this is pattern-matching against publicly known firewall feature categories.

## Two distinct behaviors, not one

| Target | Observed behavior | What it implies |
|---|---|---|
| A blocked third-party site, over plain HTTP and HTTPS | Connection attempt just hangs, then times out - **no response packet at all** | A static IP/destination blocklist, enforced at the stateful-firewall layer. The simplest and oldest form of blocking - the packet is silently dropped. |
| A well-known VPN client's own servers (both a consumer VPN client and a commercial VPN provider) | TLS connection **resets abruptly mid-handshake** - gets further than the blocked site above, then is actively killed | SNI/TLS-fingerprint-based detection - the firewall inspects the handshake itself (specifically the hostname or certificate pattern), recognizes a known VPN provider, and kills that specific connection. This requires deep packet inspection (DPI), not just an IP list. |
| The private relay built for this project | Connects normally, no interference | Not on any blocklist and has no recognizable VPN signature to match against - see below for why. |

## What kind of firewall does this

A static destination blocklist *combined with* active, signature-based detection of known VPN providers is a standard feature set of commercial "next-generation firewall" / UTM appliances marketed for educational institutions - these typically bundle content filtering with a dedicated "anonymizer / VPN detection" module. Common product families seen in Indian institutional networks that offer this combination include Fortinet FortiGate, Sophos XG (formerly Cyberoam), Palo Alto, and Cisco's security appliances.

**This is an inference from behavior, not a confirmed identification** - the device itself was never accessed or fingerprinted directly, and different products can produce similar symptoms.

## Why the relay in this project isn't caught by it

VPN-detection features work by matching traffic against a database of known VPN providers' server addresses and protocol fingerprints. A privately hosted relay on a generic cloud VM has no such signature - it has never been published anywhere as "a VPN server," so there is nothing for the detection engine to match against. It isn't a cleverer protocol defeating the firewall; it's simply unlisted. The same detection that defeated the well-known VPN providers in testing would very likely catch this relay too, the moment its address appeared on any list the firewall's vendor maintains.
