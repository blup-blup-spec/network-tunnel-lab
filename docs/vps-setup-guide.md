# VPS setup guide - account to connected

[← Back to README](../README.md)

> [!NOTE]
> The complete process, start to finish: making the free cloud account, creating the VPS, and connecting to it. This is the exact process used for the relay in this project.

> [!WARNING]
> Every address below is `YOUR_RELAY_IP` - a placeholder. The real IP of a working relay should never be written in a note, screenshot, or commit - if whoever runs the network you're tunneling past ever saw it, they could block that one address and the whole thing stops working. Keep it only in your own local scripts, never in anything shared or public.

---

## Part 1 - Create the cloud account

1. Go to **oracle.com/cloud/free** and click **Start for free**.
2. Fill in email, country, name. Verify the email (a code arrives in your inbox).
3. Fill in a phone number, verify it with the SMS code.
4. Pick a home region close to you - this decides which region your free VM lives in.
5. Enter a card for **identity verification only**. It is not charged unless you manually upgrade later - this step is required even for the free tier.
6. Wait for account setup to finish. You land on the Cloud Console.

If an account already exists, skip to Part 2 and create a second instance in it - the free tier allows more than one Always Free VM.

## Part 2 - Create the network (one-time)

1. On the Console home page, under **Build**, click **Set up a network with a wizard**.
2. Choose **Create VCN with Internet Connectivity** → **Start VCN Wizard**.
3. Name it anything (e.g. `myvcn`). Leave every other field as filled in.
4. Click **Next**, then **Create**. Wait for all green ticks.

## Part 3 - Create the VM

1. **Compute → Instances → Create instance**.
2. Name: anything.
3. **Image:** Change image → Ubuntu → **Canonical Ubuntu 22.04** (not "Minimal").
4. **Shape:** Change shape → **VM.Standard.E2.1.Micro** - confirm it says **"Always Free-eligible"**.
5. **Next** to Networking:
   - Select the existing VCN from Part 2
   - Select its **public** subnet
   - Turn **on** "Assign a public IPv4 address"
   - SSH keys: **Generate a key pair for me** → **Download private key** - save it, it cannot be downloaded again
6. **Next** on Storage (no changes), then **Create**.
7. Wait until the status says **Running**, and note the **Public IP address** shown on that page (call it `YOUR_RELAY_IP` everywhere below).

## Part 4 - First connection

```powershell
ssh -i "C:\path\to\your-key.key" ubuntu@YOUR_RELAY_IP
```

Fix a "bad permissions" warning once:
```powershell
icacls "C:\path\to\your-key.key" /inheritance:r
icacls "C:\path\to\your-key.key" /grant:r "$($env:USERNAME):(R)"
```

Type `yes` on the first fingerprint prompt. A prompt like `ubuntu@instance-...:~$` means you are in.

## Part 5 - Move SSH to port 443

The default port 22 is often blocked on restrictive networks, so SSH is also set to listen on 443 (the one port that behaves like ordinary web traffic).

**On the VPS:**
```bash
printf 'Port 22\nPort 443\n' | sudo tee /etc/ssh/sshd_config.d/99-port443.conf
sudo iptables -I INPUT 1 -p tcp --dport 443 -j ACCEPT && sudo netfilter-persistent save
sudo systemctl restart ssh
```

**In the cloud console:** Networking → your VCN → Security → Default Security List → Add Ingress Rules: Source `0.0.0.0/0`, Protocol **TCP**, Destination port `443`.

**Test from the client machine:**
```powershell
Test-NetConnection YOUR_RELAY_IP -Port 443
```

From here, the two tunnel methods described in the [main README](../README.md) (SSH dynamic port forwarding, and WireGuard over fake-TCP) build on top of this exact VPS - see [`scripts/`](../scripts/) for the automation.

## Keeping it alive, not blocked

- Never post, paste, or screenshot the real IP anywhere outside your own local files.
- Stop/Start the VM from the console as needed; never **Terminate** it.
