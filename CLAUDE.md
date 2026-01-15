# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

PulseKeeper 是一個單檔案 PowerShell 工具，用於防止 Windows 系統進入睡眠模式並保持通訊應用程式（Teams、Slack、Skype）的在線狀態。

**技術棧：** PowerShell 5.1+, Windows API (kernel32.dll), COM Objects (WScript.Shell)

## Commands

### 執行腳本
```powershell
# 預設設定執行
.\pulsekeeper.ps1

# 自訂參數執行
.\pulsekeeper.ps1 -MinSeconds 30 -MaxSeconds 120 -Quiet -LogFile "pulse.log"

# 繞過執行策略
powershell.exe -ExecutionPolicy Bypass -File ".\pulsekeeper.ps1"
```

### 參數說明
| 參數 | 預設值 | 範圍 | 說明 |
|------|--------|------|------|
| `-MinSeconds` | 45 | 1-3600 | 最小脈衝間隔（秒）|
| `-MaxSeconds` | 200 | 1-3600 | 最大脈衝間隔（秒）|
| `-Quiet` | False | - | 靜默模式 |
| `-LogFile` | None | - | 日誌檔案路徑 |

## Architecture

### 雙層防閒置機制

1. **硬體層（睡眠防止）**
   - 使用 `kernel32.dll` 的 `SetThreadExecutionState` API
   - 設定標誌：`ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED`
   - 防止系統和顯示器進入睡眠

2. **軟體層（閒置計時器重置）**
   - 透過 `WScript.Shell` COM 物件模擬 F15 按鍵
   - 隨機間隔避免被偵測為自動化行為

### 程式結構 (pulsekeeper.ps1)

```
行 1-49     : 文件頭和參數文檔
行 51-61    : 參數定義（MinSeconds, MaxSeconds, Quiet, LogFile）
行 63-66    : 輸入驗證
行 68-81    : Windows API 定義（Add-Type C# interop）
行 83-115   : Write-Log 函式
行 117-131  : 執行時間統計函式
行 133-145  : 啟動橫幅顯示
行 147-156  : 睡眠防止初始化
行 158-166  : COM 物件初始化
行 168-183  : 主迴圈（無限循環發送脈衝）
行 184-212  : 清理和會話摘要（Finally 區塊）
```

### 關鍵技術點

- **F15 按鍵選擇**：F15 是有效的按鍵碼但幾乎所有應用程式都未使用，不會干擾工作流程
- **隨機延遲**：避免完美週期性輸入被偵測
- **清理機制**：程式終止時自動恢復系統電源管理設定
- **無需管理員權限**：完全在使用者模式下執行

## Important Notes

- Microsoft Teams 預設在 5 分鐘（300 秒）無活動後標記為「離開」，MaxSeconds 應保持在 250 以下
- 此工具僅支援 Windows 平台
- 開發環境在 macOS，但目標平台為 Windows 10/11
