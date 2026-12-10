$wg   = 'C:\Program Files\WireGuard\wireguard.exe'
$wgx  = 'C:\Program Files\WireGuard\wg.exe'
$conf = 'YOUR_WIREGUARD_CLIENT_CONF_PATH'
$tunnelName = 'relay'
Write-Host "VPN - starting..." -ForegroundColor Cyan

if(-not (Get-Process udp2raw_mp -ErrorAction SilentlyContinue)){
  Write-Host "Starting the udp2raw client (minimized window)..."
  Start-Process 'start-vpn-client.cmd' -WindowStyle Minimized
  Start-Sleep 6
}
if(-not (Get-Process udp2raw_mp -ErrorAction SilentlyContinue)){
  Write-Host "FAILED: the udp2raw client did not start. Nothing was changed." -ForegroundColor Red
  pause; exit 1
}
if(Get-Service "WireGuardTunnel`$$tunnelName" -ErrorAction SilentlyContinue){ & $wg /uninstalltunnelservice $tunnelName | Out-Null; Start-Sleep 2 }

Write-Host "Installing the WireGuard tunnel..."
& $wg /installtunnelservice $conf | Out-Null
$ok = $false
foreach($i in 1..10){ Start-Sleep 3
  $hs = (& $wgx show $tunnelName latest-handshakes 2>$null)
  if($hs){ $t = ($hs.Trim() -split '\s+')[-1]; if($t -match '^\d+$' -and [int64]$t -gt 0){ $ok = $true; break } } }

if($ok){
  $ip = (curl.exe -s --max-time 15 https://www.cloudflare.com/cdn-cgi/trace | Select-String '^ip=').Line
  Write-Host "VPN IS ON.  $ip   (should match your relay's IP)" -ForegroundColor Green
  Write-Host "Keep the minimized 'udp2raw client' window open. To turn off: run vpn-stop.ps1"
} else {
  & $wg /uninstalltunnelservice $tunnelName | Out-Null
  Write-Host "No connection (the network may be blocking it right now). VPN was removed, your internet is normal." -ForegroundColor Yellow
}
pause
