@echo off
setlocal EnableDelayedExpansion
color 0A
title Python CMD Security Tool

:: ============================================================
::         PYTHON CMD SECURITY TOOL  v1.0
::         Advanced Antivirus & System Protection
:: ============================================================

:MAIN_MENU
cls
echo.
echo  ==========================================
echo   PYTHON CMD SECURITY TOOL
echo  ==========================================
echo.
echo  [1]  Full Scan
echo  [2]  System Integrity Check
echo  [3]  Enable Network Proxy
echo  [4]  Enable Real-Time Protection
echo  [5]  Emergency Recovery
echo  [6]  USB Device Refresh
echo  [7]  Network ^& USB Diagnostics
echo  [8]  Quick Scan
echo  [9]  Malware Scan
echo  [10] Emergency Shutdown
echo  [11] Privacy Lock
echo  [0]  Exit
echo.
echo  ==========================================
set /p CHOICE="  Select an option: "

if "%CHOICE%"=="1"  goto FULL_SCAN
if "%CHOICE%"=="2"  goto SYSTEM_INTEGRITY
if "%CHOICE%"=="3"  goto NETWORK_PROXY
if "%CHOICE%"=="4"  goto REALTIME_PROTECTION
if "%CHOICE%"=="5"  goto EMERGENCY_RECOVERY
if "%CHOICE%"=="6"  goto USB_REFRESH
if "%CHOICE%"=="7"  goto NET_USB_DIAGNOSTICS
if "%CHOICE%"=="8"  goto QUICK_SCAN
if "%CHOICE%"=="9"  goto MALWARE_SCAN
if "%CHOICE%"=="10" goto EMERGENCY_SHUTDOWN
if "%CHOICE%"=="11" goto PRIVACY_LOCK
if "%CHOICE%"=="0"  goto EXIT_TOOL
echo  [!] Invalid option. Try again.
timeout /t 2 >nul
goto MAIN_MENU


:: ============================================================
:: [1] FULL SCAN
:: ============================================================
:FULL_SCAN
cls
echo.
echo  ==========================================
echo   [1] FULL SCAN
echo  ==========================================
echo.
echo  [*] Scanning files, startup entries, and running processes...
echo.

echo  --- Running Processes ---
tasklist /fo table 2>nul | findstr /v "Image Name" | findstr /v "==="

echo.
echo  --- Startup Entries ---
reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run 2>nul
reg query HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run 2>nul

echo.
echo  --- Scanning Common Directories ---
set SCAN_DIRS=%USERPROFILE%\Downloads %USERPROFILE%\Desktop %USERPROFILE%\Documents %TEMP% %SystemRoot%\Temp

for %%D in (%SCAN_DIRS%) do (
    echo  Scanning: %%D
    if exist "%%D" (
        dir /s /b "%%D\*.exe" "%%D\*.bat" "%%D\*.vbs" "%%D\*.ps1" "%%D\*.cmd" 2>nul
    )
)

echo.
echo  [+] Full Scan complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [2] SYSTEM INTEGRITY CHECK
:: ============================================================
:SYSTEM_INTEGRITY
cls
echo.
echo  ==========================================
echo   [2] SYSTEM INTEGRITY CHECK
echo  ==========================================
echo.
echo  [*] Running System File Checker (SFC)...
echo.
sfc /verifyonly 2>nul
if %errorlevel% equ 0 (
    echo  [+] No integrity violations found.
) else (
    echo  [!] Integrity issues detected. Run: sfc /scannow as Administrator to repair.
)

echo.
echo  [*] Checking DISM health status...
DISM /Online /Cleanup-Image /CheckHealth 2>nul

echo.
echo  [*] Checking Host File for unexpected modifications...
echo  Location: %SystemRoot%\System32\drivers\etc\hosts
echo  --- Contents ---
type %SystemRoot%\System32\drivers\etc\hosts 2>nul

echo.
echo  [*] Checking Windows Firewall status...
netsh advfirewall show allprofiles state 2>nul

echo.
echo  [+] System Integrity Check complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [3] NETWORK PROXY
:: ============================================================
:NETWORK_PROXY
cls
echo.
echo  ==========================================
echo   [3] NETWORK PROXY SETTINGS
echo  ==========================================
echo.
echo  Current Proxy Status:
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable 2>nul
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer 2>nul

echo.
echo  [1] Set a new proxy
echo  [2] Disable proxy
echo  [3] Back to menu
set /p PCHOICE="  Select: "

if "%PCHOICE%"=="1" (
    set /p PROXYADDR="  Enter proxy address (e.g. 127.0.0.1:8080): "
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 1 /f >nul
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyServer /t REG_SZ /d "!PROXYADDR!" /f >nul
    echo  [+] Proxy set to: !PROXYADDR!
)
if "%PCHOICE%"=="2" (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 0 /f >nul
    echo  [+] Proxy disabled.
)
if "%PCHOICE%"=="3" goto MAIN_MENU

echo.
pause
goto MAIN_MENU


:: ============================================================
:: [4] REAL-TIME PROTECTION
:: ============================================================
:REALTIME_PROTECTION
cls
echo.
echo  ==========================================
echo   [4] REAL-TIME PROTECTION
echo  ==========================================
echo.
echo  [*] Checking Windows Defender Real-Time Protection...
sc query WinDefend 2>nul | findstr "STATE"

echo.
echo  [*] Checking monitored folders (Windows Security)...
powershell -Command "Get-MpPreference | Select-Object -ExpandProperty ExclusionPath" 2>nul

echo.
echo  [*] Attempting to enable Real-Time Monitoring via Windows Defender...
powershell -Command "Set-MpPreference -DisableRealtimeMonitoring $false" 2>nul
if %errorlevel% equ 0 (
    echo  [+] Real-Time Protection ENABLED.
) else (
    echo  [!] Could not modify setting. Please run as Administrator.
)

echo.
echo  [*] Current Threat History:
powershell -Command "Get-MpThreatDetection | Select-Object -First 5 | Format-List" 2>nul

echo.
echo  [+] Real-Time Protection check complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [5] EMERGENCY RECOVERY
:: ============================================================
:EMERGENCY_RECOVERY
cls
echo.
echo  ==========================================
echo   [5] EMERGENCY RECOVERY
echo  ==========================================
echo.
echo  [!] WARNING: Use this if you suspect severe system compromise.
echo.
echo  [1] Create a System Restore Point
echo  [2] Launch System Restore
echo  [3] Open Windows Recovery Environment info
echo  [4] Schedule a Restart (60 seconds)
echo  [5] Back to Menu
echo.
set /p RCHOICE="  Select: "

if "%RCHOICE%"=="1" (
    echo  [*] Creating Restore Point...
    powershell -Command "Checkpoint-Computer -Description 'SecurityTool_Restore' -RestorePointType MODIFY_SETTINGS" 2>nul
    if !errorlevel! equ 0 (
        echo  [+] Restore point created successfully.
    ) else (
        echo  [!] Failed. Run as Administrator.
    )
)
if "%RCHOICE%"=="2" (
    echo  [*] Launching System Restore...
    start rstrui.exe
)
if "%RCHOICE%"=="3" (
    echo  [*] To access Windows Recovery Environment:
    echo      - Restart your PC and press F8 or F11 during boot
    echo      - Or go to: Settings > Update ^& Security > Recovery
    echo      - Or run: reagentc /info
    reagentc /info 2>nul
)
if "%RCHOICE%"=="4" (
    echo  [*] Scheduling restart in 60 seconds...
    shutdown /r /t 60 /c "SecurityTool: Scheduled restart for recovery."
    echo  [+] Type 'shutdown /a' to cancel.
)
if "%RCHOICE%"=="5" goto MAIN_MENU

echo.
pause
goto MAIN_MENU


:: ============================================================
:: [6] USB DEVICE REFRESH
:: ============================================================
:USB_REFRESH
cls
echo.
echo  ==========================================
echo   [6] USB DEVICE REFRESH
echo  ==========================================
echo.
echo  [*] Detecting connected USB devices...
wmic logicaldisk where drivetype=2 get deviceid, volumename, size, freespace 2>nul

echo.
echo  [*] USB Storage devices (via PnP):
pnputil /enum-devices /class "DiskDrive" 2>nul | findstr /i "usb"

echo.
echo  [*] Scanning USB drives for suspicious files...
for /f "tokens=1" %%D in ('wmic logicaldisk where drivetype^=2 get deviceid ^| findstr ":"') do (
    echo  Scanning drive: %%D
    dir /s /b "%%D\*.exe" "%%D\*.bat" "%%D\*.vbs" "%%D\*.lnk" "%%D\*.ps1" 2>nul
    echo  [+] Done scanning %%D
)

echo.
echo  [+] USB Device Refresh complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [7] NETWORK & USB DIAGNOSTICS
:: ============================================================
:NET_USB_DIAGNOSTICS
cls
echo.
echo  ==========================================
echo   [7] NETWORK ^& USB DIAGNOSTICS
echo  ==========================================
echo.
echo  --- Network Connectivity Test ---
echo  [*] Pinging 8.8.8.8 (Google DNS)...
ping -n 4 8.8.8.8 2>nul
echo.
echo  [*] Pinging 1.1.1.1 (Cloudflare DNS)...
ping -n 2 1.1.1.1 2>nul

echo.
echo  --- Network Adapter Info ---
ipconfig /all 2>nul | findstr /i "IPv4 IPv6 Gateway DNS Subnet"

echo.
echo  --- Active Connections ---
netstat -ano 2>nul | findstr "ESTABLISHED LISTENING"

echo.
echo  --- USB Device Status ---
wmic logicaldisk where drivetype=2 get deviceid, status, size 2>nul
pnputil /enum-devices /class "USB" 2>nul

echo.
echo  [+] Diagnostics complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [8] QUICK SCAN
:: ============================================================
:QUICK_SCAN
cls
echo.
echo  ==========================================
echo   [8] QUICK SCAN
echo  ==========================================
echo.
echo  [*] Scanning common threat locations...
echo.

set QDIRS=%USERPROFILE%\Downloads %USERPROFILE%\Desktop %USERPROFILE%\Documents
set QSTARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
set QSTARTUP2=%ProgramData%\Microsoft\Windows\Start Menu\Programs\Startup

echo  --- Downloads, Desktop, Documents ---
for %%D in (%QDIRS%) do (
    echo  Scanning: %%D
    dir /s /b "%%D\*.exe" "%%D\*.bat" "%%D\*.vbs" "%%D\*.cmd" "%%D\*.ps1" 2>nul
)

echo.
echo  --- Startup Folders ---
echo  User Startup:
dir /b "%QSTARTUP%" 2>nul
echo  All Users Startup:
dir /b "%QSTARTUP2%" 2>nul

echo.
echo  --- Registry Startup Entries ---
reg query HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run 2>nul
reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run 2>nul

echo.
echo  [+] Quick Scan complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [9] MALWARE SCAN
:: ============================================================
:MALWARE_SCAN
cls
echo.
echo  ==========================================
echo   [9] MALWARE SCAN
echo  ==========================================
echo.
echo  [*] Searching for known suspicious file names and processes...
echo.

:: Known suspicious process names
set SUSPECTS=netcat.exe ncat.exe nc.exe mimikatz.exe meterpreter.exe pwdump.exe fgdump.exe psexec.exe prorat.exe darkcomet.exe njrat.exe

echo  --- Checking for suspicious processes ---
for %%S in (%SUSPECTS%) do (
    tasklist 2>nul | findstr /i "%%S" >nul
    if !errorlevel! equ 0 (
        echo  [!!!] SUSPICIOUS PROCESS FOUND: %%S
    )
)

echo.
echo  --- Windows Defender Quick Scan ---
echo  [*] Running Windows Defender scan (requires Admin)...
powershell -Command "Start-MpScan -ScanType QuickScan" 2>nul
if %errorlevel% equ 0 (
    echo  [+] Windows Defender scan launched.
) else (
    echo  [!] Could not start Defender scan. Run as Administrator.
)

echo.
echo  --- Checking Quarantine ---
powershell -Command "Get-MpThreat | Select-Object -First 10 | Format-List" 2>nul

echo.
echo  --- Unusual Hidden Files in Temp ---
dir /a:h /b %TEMP% 2>nul

echo.
echo  [+] Malware Scan complete.
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [10] EMERGENCY SHUTDOWN
:: ============================================================
:EMERGENCY_SHUTDOWN
cls
echo.
echo  ==========================================
echo   [10] EMERGENCY SHUTDOWN
echo  ==========================================
echo.
echo  [!!!] WARNING: This will shut down your computer immediately.
echo  [!!!] Use ONLY if a critical threat has been detected.
echo.
set /p CONFIRM="  Type YES to confirm emergency shutdown: "
if /i "%CONFIRM%"=="YES" (
    echo  [*] Initiating emergency shutdown in 10 seconds...
    echo  [*] To cancel, type: shutdown /a in a new CMD window.
    shutdown /s /f /t 10 /c "SECURITY TOOL: Emergency shutdown triggered due to detected threat."
    echo  [+] Shutdown command issued.
) else (
    echo  [*] Shutdown cancelled.
)
echo.
pause
goto MAIN_MENU


:: ============================================================
:: [11] PRIVACY LOCK
:: ============================================================
:PRIVACY_LOCK
cls
echo.
echo  ==========================================
echo   [11] PRIVACY LOCK
echo  ==========================================
echo.
echo  [1] Lock Workstation (Windows Key + L)
echo  [2] Enable Privacy Screen (Blank display via screensaver)
echo  [3] Check background processes ^& continue monitoring
echo  [4] Back to Menu
echo.
set /p PLCHOICE="  Select: "

if "%PLCHOICE%"=="1" (
    echo  [*] Locking workstation...
    rundll32.exe user32.dll,LockWorkStation
    echo  [+] Workstation locked.
)
if "%PLCHOICE%"=="2" (
    echo  [*] Activating screensaver / display off...
    powershell -Command "(Add-Type '[DllImport(\"user32.dll\")]public static extern int SendMessage(int hWnd,int hMsg,int wParam,int lParam);' -Name 'Scr' -PassThru)::SendMessage(-1,0x0112,0xF170,2)" 2>nul
    echo  [+] Display turned off. Move mouse to restore.
)
if "%PLCHOICE%"=="3" (
    echo  [*] Monitoring active processes in the background...
    echo  Press CTRL+C to stop monitoring.
    echo.
    :MONITOR_LOOP
    cls
    echo  [*] Live Process Monitor - Press CTRL+C to stop
    echo  ================================================
    tasklist /fo table 2>nul | findstr /v "System Idle"
    timeout /t 5 /nobreak >nul
    goto MONITOR_LOOP
)
if "%PLCHOICE%"=="4" goto MAIN_MENU

echo.
pause
goto MAIN_MENU


:: ============================================================
:: EXIT
:: ============================================================
:EXIT_TOOL
cls
echo.
echo  ==========================================
echo   Thank you for using Python CMD Security Tool
echo   Stay safe. Stay protected.
echo  ==========================================
echo.
timeout /t 3 >nul
exit
