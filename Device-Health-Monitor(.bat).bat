@echo off
setlocal enabledelayedexpansion
title Device Health Monitor
color 0B

set "REPORT_FILE=%USERPROFILE%\Desktop\Device_Health_Report.txt"

(
echo ============================================================================
echo                            DEVICE HEALTH MONITOR
echo ============================================================================
echo Hostname   : %COMPUTERNAME%
echo User       : %USERNAME%
echo Date/Time  : %DATE% %TIME%
echo ============================================================================
echo.

echo [1/6] OPERATING SYSTEM ^& UPTIME
echo ----------------------------------------------------------------------------
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"System Boot Time"
echo.

echo [2/6] PROCESSOR (CPU)
echo ----------------------------------------------------------------------------
wmic cpu get Name, NumberOfCores, NumberOfLogicalProcessors, MaxClockSpeed, LoadPercentage /format:list
echo.

echo [3/6] MEMORY (RAM)
echo ----------------------------------------------------------------------------
wmic OS get TotalVisibleMemorySize, FreePhysicalMemory /format:list
echo (Note: Values are in kilobytes. 1,048,576 KB = 1 GB.)
echo.

echo [4/6] STORAGE DRIVES
echo ----------------------------------------------------------------------------
wmic logicaldisk get DeviceID, VolumeName, FileSystem, Size, FreeSpace /format:table
echo (Note: Size and FreeSpace are in bytes.)
echo.

echo [5/6] BATTERY STATUS
echo ----------------------------------------------------------------------------
wmic path Win32_Battery get Name, EstimatedChargeRemaining, BatteryStatus /format:list
echo (Note: Desktop PCs may show no battery information.)
echo.

echo [6/6] NETWORK CONNECTIVITY
echo ----------------------------------------------------------------------------
ipconfig | findstr /i "IPv4 Subnet Mask Default Gateway"
ping -n 2 8.8.8.8 >nul 2>&1
if !errorlevel! equ 0 (
    echo Internet Connection : Online ^(Reachable^)
) else (
    echo Internet Connection : Offline or Unreachable
)
echo.
echo ============================================================================
echo                            DIAGNOSTIC COMPLETE
echo ============================================================================
) > "%REPORT_FILE%"

type "%REPORT_FILE%"
echo.
echo Report saved to: "%REPORT_FILE%"
pause
