# Getting a VPS

[← Back to main README](../README.md)

This project needs one thing before anything else: a small server that sits **outside** the restricted network. That's a VPS (Virtual Private Server) - a cheap or free Linux machine rented from a cloud provider, with its own public IP address.

Any VPS provider works for this - AWS Lightsail, DigitalOcean, Linode/Akamai, Hetzner, Vultr. This guide walks through **Oracle Cloud's Always Free tier**, because it's free forever (not a trial) and was what this project actually used. The steps below apply to Oracle specifically; the end goal on any provider is the same: a running Ubuntu VM with a public IP you can SSH into.

> [!WARNING]
> Keep your VPS's real IP address out of anything you share publicly - a repo, a post, a screenshot. If whoever runs the network you're tunneling past ever sees it, they can block that one address and the whole setup stops working. This guide uses `YOUR_VPS_IP` as a placeholder everywhere.

## Part 1 - Create the account

1. Go to **oracle.com/cloud/free** and click **Start for free**.
2. Fill in email, country, name. Verify the email (a code arrives in your inbox).
3. Fill in a phone number, verify it with the SMS code.
4. Pick a home region close to you - this decides which region your free VM lives in.
5. Enter a card for **identity verification only**. It is not charged unless you manually upgrade later - this step is required even for the free tier.
6. Wait for account setup to finish. You land on the Cloud Console.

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
7. Wait until the status says **Running**, and note the **Public IP address** shown on that page (call it `YOUR_VPS_IP` everywhere below).

## Part 4 - First connection

```powershell
ssh -i "C:\path\to\your-key.key" ubuntu@YOUR_VPS_IP
```

Fix a "bad permissions" warning once:
```powershell
icacls "C:\path\to\your-key.key" /inheritance:r
icacls "C:\path\to\your-key.key" /grant:r "$($env:USERNAME):(R)"
```

Type `yes` on the first fingerprint prompt. A prompt like `ubuntu@instance-...:~$` means you are in.

## Part 5 - Move SSH to port 443

Most restrictive networks block the default SSH port (22) but allow 443, since that's the standard HTTPS port. So SSH is set to also listen on 443.

**On the VPS:**
```bash
printf 'Port 22\nPort 443\n' | sudo tee /etc/ssh/sshd_config.d/99-port443.conf
sudo iptables -I INPUT 1 -p tcp --dport 443 -j ACCEPT && sudo netfilter-persistent save
sudo systemctl restart ssh
```

**In the cloud console:** Networking → your VCN → Security → Default Security List → Add Ingress Rules: Source `0.0.0.0/0`, Protocol **TCP**, Destination port `443`.

**Test from your own machine:**
```powershell
Test-NetConnection YOUR_VPS_IP -Port 443
```

If that returns `True`, your VPS is ready. Next: [02-ssh-tunnel](../02-ssh-tunnel) or [03-vpn-tunnel](../03-vpn-tunnel).

## Keeping it alive, not blocked

- Never post, paste, or screenshot the real IP anywhere outside your own local files.
- Stop/Start the VM from the console as needed; never **Terminate** it.
