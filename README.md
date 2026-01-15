# PulseKeeper

**English** | [正體中文](README.zh-TW.md) | [日本語](README.ja.md)

A lightweight PowerShell utility designed to maintain Windows session activity. PulseKeeper prevents system sleep and keeps communication applications (Microsoft Teams, Slack, Skype) from marking your status as "Away" or "Idle".

Unlike basic mouse movers, PulseKeeper combines Windows API calls with randomized input simulation for effective and unobtrusive operation.

## Table of Contents

- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Technical Details](#technical-details)
- [Disclaimer](#disclaimer)
- [License](#license)

## Features

- **System Sleep Prevention** - Utilizes Windows Kernel API (`SetThreadExecutionState`) to prevent display timeout and system sleep
- **Idle Timer Reset** - Simulates F15 keystrokes to reset application idle timers
- **Randomized Intervals** - Employs random delays (default: 45-200 seconds) to mimic natural user behavior
- **Command-Line Parameters** - Configurable intervals, quiet mode, and file logging without editing the script
- **Session Statistics** - Displays runtime duration and total pulse count on exit
- **No Elevated Privileges** - Runs entirely in user mode without administrator rights
- **Zero Installation** - Portable single-file script with no dependencies

### Why F15?

F15 is a valid key code that has no assigned function in virtually all applications, ensuring it won't interfere with your workflow or media playback.

## Requirements

| Component | Requirement |
|-----------|-------------|
| Operating System | Windows 10 / Windows 11 |
| PowerShell | Version 5.1 or later (pre-installed on Windows 10/11) |

## Installation

1. Download `PulseKeeper.ps1` to your preferred directory
2. No additional installation steps required

## Usage

### Method 1: Context Menu Execution

1. Right-click `PulseKeeper.ps1`
2. Select **Run with PowerShell**
3. Press `Ctrl + C` to terminate

### Method 2: Terminal Execution

```powershell
# Navigate to the script directory
cd C:\path\to\PulseKeeper

# Execute the script
.\PulseKeeper.ps1
```

### Method 3: Desktop Shortcut (Recommended for Regular Use)

1. Right-click `PulseKeeper.ps1` and select **Create shortcut**
2. Right-click the shortcut and select **Properties**
3. Modify the **Target** field:
   ```
   powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File "C:\full\path\to\PulseKeeper.ps1"
   ```
4. Click **OK** to save
5. Double-click the shortcut to launch

### Method 4: Bypass Execution Policy (One-Time)

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

## Configuration

### Command-Line Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `-MinSeconds` | Integer | 45 | Minimum interval between pulses (1-3600) |
| `-MaxSeconds` | Integer | 200 | Maximum interval between pulses (1-3600) |
| `-Quiet` | Switch | False | Suppress console output except errors and summary |
| `-LogFile` | String | None | Path to write log output |

### Usage Examples

```powershell
# Default settings (45-200 second intervals)
.\PulseKeeper.ps1

# Custom interval range
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120

# Quiet mode (minimal output)
.\PulseKeeper.ps1 -Quiet

# With file logging
.\PulseKeeper.ps1 -LogFile "C:\Logs\pulse.log"

# Combined options
.\PulseKeeper.ps1 -MinSeconds 60 -MaxSeconds 180 -Quiet -LogFile "pulse.log"
```

### Recommended Configurations

| Profile | Command | Use Case |
|---------|---------|----------|
| Aggressive | `-MinSeconds 30 -MaxSeconds 120` | Strict idle detection environments |
| Default | *(no parameters)* | Balanced performance and naturalness |
| Conservative | `-MinSeconds 120 -MaxSeconds 250` | Reduced activity for less strict environments |

> **Note:** Microsoft Teams typically marks users as "Away" after 5 minutes (300 seconds) of inactivity. Keep `MaxSeconds` below 250 to maintain "Available" status.

## Troubleshooting

### Execution Policy Error

**Symptom:**
```
File cannot be loaded because running scripts is disabled on this system.
```

**Solution A:** Modify execution policy for current user (persistent):
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Solution B:** Bypass policy for single execution:
```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

### Teams Status Still Shows "Away"

| Possible Cause | Resolution |
|----------------|------------|
| Interval too long | Reduce `MaxSeconds` to 120 |
| Teams configuration | Check Teams Settings > Privacy > Idle time settings |
| Organization policy | Contact IT department for idle timeout policies |

### PowerShell Window Closes Immediately

Execute from an existing PowerShell session to view error messages:

```powershell
cd "C:\path\to\script"
.\PulseKeeper.ps1
```

### Invalid Parameter Error

**Symptom:**
```
MinSeconds (200) must be less than MaxSeconds (50)
```

**Resolution:** Ensure `MinSeconds` is always less than `MaxSeconds`:
```powershell
# Correct usage
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120
```

## Technical Details

PulseKeeper operates on two levels to maintain system activity:

### Hardware Level: Sleep Prevention

Utilizes `SetThreadExecutionState` from Kernel32.dll:

```csharp
SetThreadExecutionState(
    ES_CONTINUOUS |        // Persist until explicitly cleared
    ES_SYSTEM_REQUIRED |   // Prevent system sleep
    ES_DISPLAY_REQUIRED    // Prevent display timeout
);
```

### Software Level: Idle Timer Reset

Simulates F15 keypress via WScript.Shell COM object:

```powershell
$wsh = New-Object -ComObject WScript.Shell
$wsh.SendKeys("{F15}")
```

### Cleanup Handler

Upon termination (normal exit or `Ctrl+C`), system power management is automatically restored:

```powershell
[KeepAwake]::SetThreadExecutionState(ES_CONTINUOUS)
```

## Sample Output

```
==========================================
   PulseKeeper - System Activity Guard
==========================================
Mode      : Random Interval (45 - 200 seconds)
Quiet     : False
Log File  : None
Status    : Active (Press Ctrl+C to stop)
==========================================

[14:32:15] System sleep prevention enabled.
[14:32:15] WScript.Shell COM object initialized.
[14:32:15] Pulse #1 sent (F15). Next pulse in 87 sec.
[14:33:42] Pulse #2 sent (F15). Next pulse in 156 sec.
[14:36:18] Pulse #3 sent (F15). Next pulse in 63 sec.
^C
==========================================
   PulseKeeper - Session Summary
==========================================
Start Time   : 2024-01-15 14:32:15
End Time     : 2024-01-15 14:37:21
Duration     : 00h 05m 06s
Total Pulses : 3
==========================================
System power management restored.
```

## Disclaimer

- **Organizational Compliance** - Verify compliance with your organization's IT policies before use
- **Power Consumption** - Extended use prevents power-saving modes and increases energy consumption
- **Platform Support** - Windows-only; not compatible with macOS or Linux
- **Responsible Use** - This tool is intended for legitimate productivity purposes

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

## Contributing

Issues and pull requests are welcome. Please ensure any contributions align with the project's scope and coding standards.
