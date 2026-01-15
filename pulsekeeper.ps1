#Requires -Version 5.1
<#
.SYNOPSIS
    PulseKeeper - Keeps your Windows session active and Microsoft Teams status available.

.DESCRIPTION
    PulseKeeper prevents the operating system from entering sleep mode and prevents applications
    (like Microsoft Teams, Slack, Skype) from marking the user as "Away" or "Idle".

    It achieves this by:
    1. Using the Windows API (SetThreadExecutionState) to prevent system/display sleep.
    2. Simulating a harmless keystroke (F15) at random intervals to reset the idle timer.

    The random interval ensures the activity pattern looks natural and avoids detection
    mechanisms that look for perfectly periodic input.

.PARAMETER MinSeconds
    Minimum interval in seconds between pulses. Default: 45

.PARAMETER MaxSeconds
    Maximum interval in seconds between pulses. Default: 200

.PARAMETER Quiet
    Suppress console output except for errors and exit summary.

.PARAMETER LogFile
    Path to a log file. If specified, all output will be written to this file.

.EXAMPLE
    .\PulseKeeper.ps1
    Run with default settings (45-200 second intervals).

.EXAMPLE
    .\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120
    Run with custom interval range.

.EXAMPLE
    .\PulseKeeper.ps1 -Quiet
    Run in quiet mode with minimal output.

.EXAMPLE
    .\PulseKeeper.ps1 -LogFile "C:\Logs\pulse.log"
    Run with logging to file.

.NOTES
    File Name      : PulseKeeper.ps1
    Prerequisite   : PowerShell 5.1 or later (Pre-installed on Windows 10/11)
    License        : GPLv3
#>

param(
    [ValidateRange(1, 3600)]
    [int]$MinSeconds = 45,

    [ValidateRange(1, 3600)]
    [int]$MaxSeconds = 200,

    [switch]$Quiet,

    [string]$LogFile
)

# --- INPUT VALIDATION ---
if ($MinSeconds -ge $MaxSeconds) {
    throw "MinSeconds ($MinSeconds) must be less than MaxSeconds ($MaxSeconds)"
}

# --- WINDOWS API DEFINITION ---
Add-Type @"
using System;
using System.Runtime.InteropServices;

public class KeepAwake {
    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    public static extern uint SetThreadExecutionState(uint esFlags);

    public const uint ES_CONTINUOUS = 0x80000000;
    public const uint ES_SYSTEM_REQUIRED = 0x00000001;
    public const uint ES_DISPLAY_REQUIRED = 0x00000002;
}
"@

# --- LOGGING FUNCTION ---
function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO",
        [ConsoleColor]$Color = [ConsoleColor]::Gray
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"

    # Write to console if not in quiet mode (or if it's an important message)
    if (-not $Quiet -or $Level -in @("ERROR", "WARN", "SUMMARY")) {
        $displayMessage = "[$($timestamp.Substring(11))] $Message"
        switch ($Level) {
            "ERROR"   { Write-Host $displayMessage -ForegroundColor Red }
            "WARN"    { Write-Host $displayMessage -ForegroundColor Yellow }
            "SUMMARY" { Write-Host $displayMessage -ForegroundColor Cyan }
            "SUCCESS" { Write-Host $displayMessage -ForegroundColor Green }
            default   { Write-Host $displayMessage -ForegroundColor $Color }
        }
    }

    # Write to log file if specified
    if ($LogFile) {
        try {
            Add-Content -Path $LogFile -Value $logEntry -ErrorAction Stop
        }
        catch {
            Write-Host "Failed to write to log file: $_" -ForegroundColor Red
        }
    }
}

# --- RUNTIME STATISTICS ---
$script:StartTime = Get-Date
$script:PulseCount = 0

function Get-RuntimeStatistics {
    $duration = (Get-Date) - $script:StartTime
    $durationStr = "{0:D2}h {1:D2}m {2:D2}s" -f $duration.Hours, $duration.Minutes, $duration.Seconds

    return @{
        Duration    = $durationStr
        PulseCount  = $script:PulseCount
        StartTime   = $script:StartTime.ToString("yyyy-MM-dd HH:mm:ss")
        EndTime     = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    }
}

# --- BANNER ---
if (-not $Quiet) {
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host "   PulseKeeper - System Activity Guard    " -ForegroundColor Cyan
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host "Mode      : Random Interval ($MinSeconds - $MaxSeconds seconds)" -ForegroundColor Gray
    Write-Host "Quiet     : $Quiet" -ForegroundColor Gray
    Write-Host "Log File  : $(if ($LogFile) { $LogFile } else { 'None' })" -ForegroundColor Gray
    Write-Host "Status    : Active (Press Ctrl+C to stop)" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host ""
}

# --- INITIALIZE SLEEP PREVENTION (HARDWARE LEVEL) ---
$executionState = [KeepAwake]::ES_CONTINUOUS -bor [KeepAwake]::ES_SYSTEM_REQUIRED -bor [KeepAwake]::ES_DISPLAY_REQUIRED
$result = [KeepAwake]::SetThreadExecutionState($executionState)

if ($result -eq 0) {
    Write-Log "Failed to set thread execution state. Sleep prevention may not work." -Level "WARN"
}
else {
    Write-Log "System sleep prevention enabled." -Level "SUCCESS" -Color Green
}

# --- INITIALIZE COM OBJECT (SOFTWARE LEVEL) ---
try {
    $wsh = New-Object -ComObject WScript.Shell -ErrorAction Stop
    Write-Log "WScript.Shell COM object initialized." -Level "SUCCESS" -Color Green
}
catch {
    Write-Log "Failed to create WScript.Shell COM object: $_" -Level "ERROR"
    throw "Cannot initialize keystroke simulation. Exiting."
}

# --- MAIN LOOP ---
try {
    while ($true) {
        # Simulate F15 key press
        $wsh.SendKeys("{F15}")
        $script:PulseCount++

        # Calculate next random delay
        $randomDelay = Get-Random -Minimum $MinSeconds -Maximum ($MaxSeconds + 1)

        # Log status
        Write-Log "Pulse #$($script:PulseCount) sent (F15). Next pulse in $randomDelay sec." -Color DarkGray

        # Wait
        Start-Sleep -Seconds $randomDelay
    }
}
catch {
    Write-Log "An error occurred: $_" -Level "ERROR"
}
finally {
    # --- CLEANUP ---
    # Restore normal power management
    [KeepAwake]::SetThreadExecutionState([KeepAwake]::ES_CONTINUOUS) | Out-Null

    # Display runtime statistics
    $stats = Get-RuntimeStatistics

    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Yellow
    Write-Host "   PulseKeeper - Session Summary          " -ForegroundColor Yellow
    Write-Host "==========================================" -ForegroundColor Yellow
    Write-Host "Start Time   : $($stats.StartTime)" -ForegroundColor Gray
    Write-Host "End Time     : $($stats.EndTime)" -ForegroundColor Gray
    Write-Host "Duration     : $($stats.Duration)" -ForegroundColor Gray
    Write-Host "Total Pulses : $($stats.PulseCount)" -ForegroundColor Gray
    Write-Host "==========================================" -ForegroundColor Yellow
    Write-Host "System power management restored." -ForegroundColor Green
    Write-Host ""

    # Log summary to file if specified
    if ($LogFile) {
        Write-Log "Session ended. Duration: $($stats.Duration), Total Pulses: $($stats.PulseCount)" -Level "SUMMARY"
    }
}
