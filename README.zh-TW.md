# PulseKeeper

[English](README.md) | **正體中文** | [日本語](README.ja.md)

一款輕量級 PowerShell 工具，專為維持 Windows 工作階段活動狀態而設計。PulseKeeper 可防止系統進入睡眠模式，並讓通訊應用程式（Microsoft Teams、Slack、Skype）維持「在線」狀態，避免被標記為「離開」或「閒置」。

有別於基本的滑鼠移動工具，PulseKeeper 結合 Windows API 呼叫與隨機輸入模擬，實現高效且不引人注目的運作方式。

## 目錄

- [功能特色](#功能特色)
- [系統需求](#系統需求)
- [安裝方式](#安裝方式)
- [使用方法](#使用方法)
- [參數設定](#參數設定)
- [疑難排解](#疑難排解)
- [技術細節](#技術細節)
- [免責聲明](#免責聲明)
- [授權條款](#授權條款)

## 功能特色

- **防止系統睡眠** - 使用 Windows Kernel API（`SetThreadExecutionState`）防止螢幕逾時和系統睡眠
- **重置閒置計時器** - 模擬 F15 按鍵以重置應用程式的閒置計時器
- **隨機間隔** - 採用隨機延遲（預設：45-200 秒）模擬自然的使用者行為
- **命令列參數** - 可設定間隔時間、靜默模式和檔案記錄，無需編輯腳本
- **工作階段統計** - 結束時顯示執行時間和總脈衝次數
- **無需管理員權限** - 完全以使用者模式執行，不需要系統管理員權限
- **免安裝** - 可攜式單檔腳本，無任何相依性

### 為何選擇 F15？

F15 是一個有效的按鍵碼，但在幾乎所有應用程式中都沒有指定功能，因此不會干擾您的工作流程或媒體播放。

## 系統需求

| 項目 | 需求 |
|------|------|
| 作業系統 | Windows 10 / Windows 11 |
| PowerShell | 5.1 版或更新版本（Windows 10/11 已預先安裝）|

## 安裝方式

1. 下載 `PulseKeeper.ps1` 至您偏好的目錄
2. 無需其他安裝步驟

## 使用方法

### 方法一：右鍵選單執行

1. 在 `PulseKeeper.ps1` 上按右鍵
2. 選擇**使用 PowerShell 執行**
3. 按 `Ctrl + C` 終止程式

### 方法二：終端機執行

```powershell
# 切換至腳本所在目錄
cd C:\path\to\PulseKeeper

# 執行腳本
.\PulseKeeper.ps1
```

### 方法三：桌面捷徑（建議日常使用）

1. 在 `PulseKeeper.ps1` 上按右鍵，選擇**建立捷徑**
2. 在捷徑上按右鍵，選擇**內容**
3. 修改**目標**欄位：
   ```
   powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File "C:\完整\路徑\PulseKeeper.ps1"
   ```
4. 點擊**確定**儲存
5. 雙擊捷徑即可啟動

### 方法四：略過執行原則（單次執行）

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

## 參數設定

### 命令列參數

| 參數 | 類型 | 預設值 | 說明 |
|------|------|--------|------|
| `-MinSeconds` | 整數 | 45 | 脈衝之間的最小間隔（1-3600）|
| `-MaxSeconds` | 整數 | 200 | 脈衝之間的最大間隔（1-3600）|
| `-Quiet` | 開關 | False | 抑制主控台輸出，僅顯示錯誤和摘要 |
| `-LogFile` | 字串 | 無 | 記錄檔輸出路徑 |

### 使用範例

```powershell
# 預設設定（45-200 秒間隔）
.\PulseKeeper.ps1

# 自訂間隔範圍
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120

# 靜默模式（最少輸出）
.\PulseKeeper.ps1 -Quiet

# 啟用檔案記錄
.\PulseKeeper.ps1 -LogFile "C:\Logs\pulse.log"

# 組合選項
.\PulseKeeper.ps1 -MinSeconds 60 -MaxSeconds 180 -Quiet -LogFile "pulse.log"
```

### 建議設定

| 設定檔 | 指令 | 使用情境 |
|--------|------|----------|
| 積極型 | `-MinSeconds 30 -MaxSeconds 120` | 嚴格閒置偵測環境 |
| 預設型 | *（無參數）* | 平衡效能與自然度 |
| 保守型 | `-MinSeconds 120 -MaxSeconds 250` | 較寬鬆環境下減少活動頻率 |

> **注意：** Microsoft Teams 通常在 5 分鐘（300 秒）無活動後將使用者標記為「離開」。請將 `MaxSeconds` 保持在 250 以下以維持「在線」狀態。

## 疑難排解

### 執行原則錯誤

**症狀：**
```
File cannot be loaded because running scripts is disabled on this system.
```

**解決方案 A：** 修改目前使用者的執行原則（永久生效）：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**解決方案 B：** 單次執行時略過原則：
```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

### Teams 狀態仍顯示「離開」

| 可能原因 | 解決方式 |
|----------|----------|
| 間隔時間過長 | 將 `MaxSeconds` 降至 120 |
| Teams 設定問題 | 檢查 Teams 設定 > 隱私權 > 閒置時間設定 |
| 組織原則 | 聯繫 IT 部門了解閒置逾時政策 |

### PowerShell 視窗立即關閉

從現有的 PowerShell 工作階段執行以檢視錯誤訊息：

```powershell
cd "C:\path\to\script"
.\PulseKeeper.ps1
```

### 無效參數錯誤

**症狀：**
```
MinSeconds (200) must be less than MaxSeconds (50)
```

**解決方式：** 確保 `MinSeconds` 始終小於 `MaxSeconds`：
```powershell
# 正確用法
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120
```

## 技術細節

PulseKeeper 透過兩個層級來維持系統活動：

### 硬體層級：睡眠防止

使用 Kernel32.dll 的 `SetThreadExecutionState`：

```csharp
SetThreadExecutionState(
    ES_CONTINUOUS |        // 持續生效直到明確清除
    ES_SYSTEM_REQUIRED |   // 防止系統睡眠
    ES_DISPLAY_REQUIRED    // 防止螢幕逾時
);
```

### 軟體層級：閒置計時器重置

透過 WScript.Shell COM 物件模擬 F15 按鍵：

```powershell
$wsh = New-Object -ComObject WScript.Shell
$wsh.SendKeys("{F15}")
```

### 清理處理器

當程式終止時（正常結束或按 `Ctrl+C`），系統電源管理會自動恢復：

```powershell
[KeepAwake]::SetThreadExecutionState(ES_CONTINUOUS)
```

## 輸出範例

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

## 免責聲明

- **組織合規性** - 使用前請確認符合您組織的 IT 政策
- **電力消耗** - 長時間使用會阻止省電模式，增加能源消耗
- **平台支援** - 僅支援 Windows；不相容於 macOS 或 Linux
- **負責任使用** - 本工具僅供正當的生產力用途

## 授權條款

本專案採用 GNU 通用公共授權條款第 3 版（GPLv3）。詳情請參閱 [LICENSE](LICENSE)。

## 貢獻指南

歡迎提出問題和發送 Pull Request。請確保任何貢獻符合專案範圍和程式碼標準。
