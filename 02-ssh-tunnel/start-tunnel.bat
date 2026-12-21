@echo off
rem Starts the self-restarting SSH tunnel and turns the Windows proxy on.
netstat -ano | findstr "127.0.0.1:1080" | findstr LISTENING >nul
if errorlevel 1 (
  start "SSH-TUNNEL-LOOP" /min cmd /c "tunnel-loop.cmd"
  timeout /t 5 /nobreak >nul
)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer /t REG_SZ /d "socks=127.0.0.1:1080" /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyOverride /t REG_SZ /d "localhost;127.*;10.*;172.16.*;172.17.*;172.18.*;172.19.*;172.2*;172.30.*;172.31.*;192.168.*;<local>" /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 1 /f >nul
echo Tunnel started and proxy is ON. Keep the minimized "SSH-TUNNEL-LOOP" window on the taskbar.
echo To undo everything, run "stop-tunnel.bat".
timeout /t 4 >nul
