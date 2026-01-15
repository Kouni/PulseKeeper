# PulseKeeper

[English](README.md) | [正體中文](README.zh-TW.md) | **日本語**

Windowsセッションのアクティブ状態を維持するために設計された軽量なPowerShellユーティリティです。PulseKeeperはシステムのスリープを防止し、通信アプリケーション（Microsoft Teams、Slack、Skype）のステータスが「退席中」や「アイドル」に変わるのを防ぎます。

基本的なマウスムーバーとは異なり、PulseKeeperはWindows API呼び出しとランダム化された入力シミュレーションを組み合わせ、効果的かつ目立たない動作を実現します。

## 目次

- [機能](#機能)
- [システム要件](#システム要件)
- [インストール](#インストール)
- [使用方法](#使用方法)
- [設定](#設定)
- [トラブルシューティング](#トラブルシューティング)
- [技術詳細](#技術詳細)
- [免責事項](#免責事項)
- [ライセンス](#ライセンス)

## 機能

- **システムスリープ防止** - Windows Kernel API（`SetThreadExecutionState`）を使用してディスプレイのタイムアウトとシステムスリープを防止
- **アイドルタイマーリセット** - F15キーストロークをシミュレートしてアプリケーションのアイドルタイマーをリセット
- **ランダム間隔** - ランダムな遅延（デフォルト：45〜200秒）を採用し、自然なユーザー行動を模倣
- **コマンドラインパラメータ** - スクリプトを編集せずに、間隔、クワイエットモード、ファイルログを設定可能
- **セッション統計** - 終了時に実行時間と総パルス数を表示
- **管理者権限不要** - ユーザーモードで完全に動作し、管理者権限は不要
- **インストール不要** - 依存関係のないポータブルな単一ファイルスクリプト

### なぜF15キーなのか？

F15は有効なキーコードですが、ほぼすべてのアプリケーションで機能が割り当てられていないため、ワークフローやメディア再生に干渉しません。

## システム要件

| 項目 | 要件 |
|------|------|
| オペレーティングシステム | Windows 10 / Windows 11 |
| PowerShell | バージョン5.1以降（Windows 10/11にプリインストール済み）|

## インストール

1. `PulseKeeper.ps1`をお好みのディレクトリにダウンロード
2. 追加のインストール手順は不要

## 使用方法

### 方法1：コンテキストメニューから実行

1. `PulseKeeper.ps1`を右クリック
2. **PowerShellで実行**を選択
3. `Ctrl + C`で終了

### 方法2：ターミナルから実行

```powershell
# スクリプトのディレクトリに移動
cd C:\path\to\PulseKeeper

# スクリプトを実行
.\PulseKeeper.ps1
```

### 方法3：デスクトップショートカット（日常使用に推奨）

1. `PulseKeeper.ps1`を右クリックして**ショートカットの作成**を選択
2. ショートカットを右クリックして**プロパティ**を選択
3. **リンク先**フィールドを変更：
   ```
   powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File "C:\full\path\to\PulseKeeper.ps1"
   ```
4. **OK**をクリックして保存
5. ショートカットをダブルクリックして起動

### 方法4：実行ポリシーをバイパス（単発実行）

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

## 設定

### コマンドラインパラメータ

| パラメータ | 型 | デフォルト | 説明 |
|------------|------|------------|------|
| `-MinSeconds` | 整数 | 45 | パルス間の最小間隔（1〜3600）|
| `-MaxSeconds` | 整数 | 200 | パルス間の最大間隔（1〜3600）|
| `-Quiet` | スイッチ | False | エラーとサマリー以外のコンソール出力を抑制 |
| `-LogFile` | 文字列 | なし | ログ出力のパス |

### 使用例

```powershell
# デフォルト設定（45〜200秒間隔）
.\PulseKeeper.ps1

# カスタム間隔範囲
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120

# クワイエットモード（最小出力）
.\PulseKeeper.ps1 -Quiet

# ファイルログ付き
.\PulseKeeper.ps1 -LogFile "C:\Logs\pulse.log"

# オプションの組み合わせ
.\PulseKeeper.ps1 -MinSeconds 60 -MaxSeconds 180 -Quiet -LogFile "pulse.log"
```

### 推奨設定

| プロファイル | コマンド | 使用ケース |
|--------------|----------|------------|
| アグレッシブ | `-MinSeconds 30 -MaxSeconds 120` | 厳格なアイドル検出環境 |
| デフォルト | *（パラメータなし）* | パフォーマンスと自然さのバランス |
| コンサバティブ | `-MinSeconds 120 -MaxSeconds 250` | 緩い環境でのアクティビティ削減 |

> **注意：** Microsoft Teamsは通常、5分（300秒）の非アクティブ後にユーザーを「退席中」としてマークします。「連絡可能」ステータスを維持するには、`MaxSeconds`を250未満に保ってください。

## トラブルシューティング

### 実行ポリシーエラー

**症状：**
```
File cannot be loaded because running scripts is disabled on this system.
```

**解決策A：** 現在のユーザーの実行ポリシーを変更（永続的）：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**解決策B：** 単発実行時にポリシーをバイパス：
```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\PulseKeeper.ps1"
```

### Teamsのステータスがまだ「退席中」と表示される

| 考えられる原因 | 解決策 |
|----------------|--------|
| 間隔が長すぎる | `MaxSeconds`を120に減らす |
| Teamsの設定 | Teams設定 > プライバシー > アイドル時間設定を確認 |
| 組織ポリシー | IT部門にアイドルタイムアウトポリシーを確認 |

### PowerShellウィンドウがすぐに閉じる

既存のPowerShellセッションから実行してエラーメッセージを確認：

```powershell
cd "C:\path\to\script"
.\PulseKeeper.ps1
```

### 無効なパラメータエラー

**症状：**
```
MinSeconds (200) must be less than MaxSeconds (50)
```

**解決策：** `MinSeconds`が常に`MaxSeconds`より小さいことを確認：
```powershell
# 正しい使用法
.\PulseKeeper.ps1 -MinSeconds 30 -MaxSeconds 120
```

## 技術詳細

PulseKeeperは2つのレベルでシステムアクティビティを維持します：

### ハードウェアレベル：スリープ防止

Kernel32.dllの`SetThreadExecutionState`を使用：

```csharp
SetThreadExecutionState(
    ES_CONTINUOUS |        // 明示的にクリアされるまで持続
    ES_SYSTEM_REQUIRED |   // システムスリープを防止
    ES_DISPLAY_REQUIRED    // ディスプレイタイムアウトを防止
);
```

### ソフトウェアレベル：アイドルタイマーリセット

WScript.Shell COMオブジェクト経由でF15キー押下をシミュレート：

```powershell
$wsh = New-Object -ComObject WScript.Shell
$wsh.SendKeys("{F15}")
```

### クリーンアップハンドラ

終了時（正常終了または`Ctrl+C`）、システムの電源管理が自動的に復元されます：

```powershell
[KeepAwake]::SetThreadExecutionState(ES_CONTINUOUS)
```

## 出力サンプル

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

## 免責事項

- **組織コンプライアンス** - 使用前に組織のITポリシーへの準拠を確認してください
- **消費電力** - 長時間の使用は省電力モードを妨げ、エネルギー消費を増加させます
- **プラットフォームサポート** - Windowsのみ対応；macOSやLinuxとは互換性がありません
- **責任ある使用** - このツールは正当な生産性目的のために設計されています

## ライセンス

このプロジェクトはGNU General Public License v3.0の下でライセンスされています。詳細は[LICENSE](LICENSE)を参照してください。

## コントリビューション

IssueやPull Requestを歓迎します。コントリビューションはプロジェクトの範囲とコーディング標準に沿ったものであることを確認してください。
