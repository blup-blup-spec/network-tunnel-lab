@echo off
title udp2raw client - keep this window open
set PATH=%PATH%;C:\Windows\System32\Npcap
cd /d %~dp0
udp2raw_mp.exe -c "-l127.0.0.1:3333" "-r YOUR_RELAY_IP:4444" -k "YOUR_UDP2RAW_PASSWORD" --raw-mode easy-faketcp
pause
