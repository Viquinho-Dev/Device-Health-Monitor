@echo off
setlocal enabledelayedexpansion
title System Diagnostics Monitor 2.0
color 0E

set "OUT_DIR=%USERPROFILE%\Desktop\System_Diagnostics"
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
set "REPORT=%OUT_DIR%\Full_Report.txt"

(
echo ============================================================================
echo                  COMPREHENSIVE DEVICE DIAGNOSTICS REPORT
echo ============================================================================
echo Computer : %COMPUTERNAME%  ^|  User : %USERNAME%
echo Date     : %DATE% %TIME%
echo ============================================================================
echo.

echo [1/8] BIOS, MOTHERBOARD ^& SYSTEM MODEL
echo ----------------------------------------------------------------------------
wmic computersystem get Manufacturer, Model, SystemType, TotalPhysicalMemory /format:list
wmic bios get Manufacturer, SMBIOSBIOSVersion, ReleaseDate /format:list
wmic baseboard get Manufacturer, Product, SerialNumber /format:list
echo.

echo [2/8] CPU DETAILS ^& LIVE LOAD
echo ----------------------------------------------------------------------------
wmic cpu get Name, Manufacturer, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed, CurrentClockSpeed, L2CacheSize, L3CacheSize, LoadPercentage /format:list
echo.

echo [3/8] MEMORY MODULES (RAM STICKS)
echo ----------------------------------------------------------------------------
wmic memorychip get BankLabel, Capacity, Speed, Manufacturer, PartNumber /format:table
wmic OS get FreePhysicalMemory, FreeVirtualMemory, TotalVirtualMemorySize /format:list
echo.

echo [4/8] GRAPHICS CARD (GPU) ^& MONITOR
echo ----------------------------------------------------------------------------
wmic path win32_VideoController get Name, AdapterRAM, DriverVersion, VideoModeDescription /format:list
wmic desktopmonitor get ScreenWidth, ScreenHeight, Status /format:table
echo.

echo [5/8] STORAGE DRIVES, PARTITIONS ^& SMART STATUS
echo ----------------------------------------------------------------------------
wmic logicaldisk get DeviceID, DriveType, FileSystem, FreeSpace, Size, VolumeName /format:table
wmic diskdrive get Model, InterfaceType, Size, Status /format:table
echo.

echo [6/8] BATTERY ^& POWER PLAN
echo ----------------------------------------------------------------------------
wmic path Win32_Battery get Name, EstimatedChargeRemaining, EstimatedRunTime, BatteryStatus, DesignCapacity /format:list
powercfg /getactivescheme
echo.

echo [7/8] NETWORK INTERFACES, DNS ^& ACTIVE CONNECTIONS
echo ----------------------------------------------------------------------------
ipconfig /all | findstr /i "Description Physical Address DHCP Enabled IPv4 Subnet Mask Default Gateway DNS Servers"
netstat -ano | findstr "ESTABLISHED" | find /c /v "" > "%TEMP%\conn_count.txt"
set /p CONN_COUNT=<"%TEMP%\conn_count.txt"
echo Active Established Connections: !CONN_COUNT!
del "%TEMP%\conn_count.txt" >nul 2>&1
echo.

echo [8/8] STARTUP APPS, TOP MEMORY APPS ^& RECENT ERRORS
echo ----------------------------------------------------------------------------
echo -- Startup Commands --
wmic startup get Name, Command, Location /format:table
echo.
echo -- Top 10 Processes by Memory (KB) --
powershell -NoProfile -Command "Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name, Id, @{N='Mem_MB';E={[math]::Round($_.WorkingSet64/1MB,1)}} | Format-Table -AutoSize"
echo.
echo -- Last 5 System Error Events --
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System'; Level=2} -MaxEvents 5 -ErrorAction SilentlyContinue | Format-Table TimeCreated, ProviderName, Id, Message -Wrap"
echo.
echo ============================================================================
echo                         DIAGNOSTICS COMPLETE
echo ============================================================================
) > "%REPORT%"

type "%REPORT%"
echo.
echo Full report saved to: "%REPORT%"
pause
