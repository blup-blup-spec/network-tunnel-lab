@echo off
title SSH-TUNNEL-LOOP
:loop
"%SystemRoot%\System32\OpenSSH\ssh.exe" -i "YOUR_SSH_KEY_PATH" -p 443 -D 1080 -N -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes youruser@YOUR_RELAY_IP
timeout /t 3 /nobreak >nul
goto loop
