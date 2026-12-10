@echo off
rem Stops the tunnel (and its auto-restart) AND turns the Windows proxy off.
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 0 /f >nul
taskkill /fi "WINDOWTITLE eq SSH-TUNNEL-LOOP*" /f >nul 2>&1
taskkill /im ssh.exe /f >nul 2>&1
echo Tunnel stopped and proxy turned OFF. Normal internet is back.
echo Restart your browser if a tab still looks stuck.
pause
