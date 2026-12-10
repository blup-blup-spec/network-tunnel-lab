$tunnelName = 'relay'
Write-Host "VPN - stopping..." -ForegroundColor Cyan
& 'C:\Program Files\WireGuard\wireguard.exe' /uninstalltunnelservice $tunnelName 2>$null | Out-Null
Get-Process udp2raw_mp -ErrorAction SilentlyContinue | Stop-Process -Force
taskkill /fi "WINDOWTITLE eq udp2raw client*" /f 2>$null | Out-Null
Start-Sleep 2
Write-Host "VPN is OFF. Normal internet is back." -ForegroundColor Green
pause
