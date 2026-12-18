# omarchy-claude-remote

在 [Omarchy](https://omarchy.org) 上，用手機的 Claude App 隨時操控電腦上的 Claude Code。

它使用 Claude Code 內建的 [Remote Control](https://code.claude.com/docs/en/remote-control) 功能，並幫你設定好：

- **常駐服務**：開機自動啟動，當掉 10 秒後自動重啟
- **linger**：沒登入桌面也會執行
- **信任資料夾**：不用每次手動按 y
- **不自動休眠**：闔上筆電、閒置都不會休眠，螢幕照常關閉和鎖定（可略過這項）

修改任何設定之前，都會先備份到 `~/backups/claude-remote-日期時間/`。

## 需要

- Omarchy（Arch Linux + Hyprland）
- 已安裝並登入 Claude Code（`claude` 指令能用）
- `jq`
- 手機上的 Claude App，登入同一個帳號

## 安裝

```bash
git clone https://github.com/maomao404p001/omarchy-claude-remote.git
cd omarchy-claude-remote
./install.sh ~/我的專案 我的電腦
```

- 第一個參數：手機連進來時 Claude 所在的資料夾（預設是家目錄）
- 第二個參數：手機上看到的電腦名稱（預設是 hostname）
- 不想改休眠設定：`./install.sh --no-sleep-tweak ~/我的專案`

## 手機上使用

1. 打開 Claude App，進入 **Code**
2. 找到你設定的電腦名稱，點進去就能下指令

## 確認有沒有在跑

```bash
systemctl --user status claude-remote-control
journalctl --user -u claude-remote-control -f
```

手機上看不到電腦時，重新啟動服務：

```bash
systemctl --user restart claude-remote-control
```

## 移除

```bash
./uninstall.sh
```

## 注意

電腦不休眠會比較耗電。筆電用電池時，請記得手動休眠（Super+P）。
