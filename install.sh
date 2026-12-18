#!/bin/bash
# 在 Omarchy 上把 Claude Code Remote Control 設成常駐服務，讓手機的 Claude App 隨時能操控這台電腦。
#
# 用法：
#   ./install.sh [工作資料夾] [電腦名稱]
#     工作資料夾  手機連進來時 Claude 所在的資料夾（預設：家目錄）
#     電腦名稱    手機上看到的名字（預設：這台電腦的 hostname）
#   ./install.sh --no-sleep-tweak ...   不修改闔蓋/閒置休眠設定
set -euo pipefail

SLEEP_TWEAK=1
if [[ "${1:-}" == "--no-sleep-tweak" ]]; then SLEEP_TWEAK=0; shift; fi

WORKDIR="$(realpath "${1:-$HOME}")"
NAME="${2:-$(hostnamectl hostname 2>/dev/null || cat /etc/hostname)}"
HERE="$(cd "$(dirname "$0")" && pwd)"
UNIT="claude-remote-control.service"
UNIT_DIR="$HOME/.config/systemd/user"
BACKUP="$HOME/backups/claude-remote-$(date +%Y%m%d-%H%M%S)"

[[ -d "$WORKDIR" ]] || { echo "找不到資料夾：$WORKDIR"; exit 1; }

CLAUDE_BIN="$(command -v claude || true)"
[[ -n "$CLAUDE_BIN" ]] || { echo "找不到 claude。請先安裝 Claude Code 並登入（執行一次 claude）。"; exit 1; }
command -v jq >/dev/null || { echo "需要 jq：omarchy pkg add jq"; exit 1; }

echo "工作資料夾：$WORKDIR"
echo "電腦名稱：  $NAME"
echo "claude：    $CLAUDE_BIN"
echo "備份位置：  $BACKUP"
mkdir -p "$BACKUP"

echo "== 1/4 信任工作資料夾（免得每次要按 y）=="
CFG="$HOME/.claude.json"
if [[ -f "$CFG" ]]; then
  cp "$CFG" "$BACKUP/.claude.json"
  tmp="$(mktemp)"
  jq --arg d "$WORKDIR" '.projects[$d].hasTrustDialogAccepted = true' "$CFG" >"$tmp"
  cat "$tmp" >"$CFG" && rm "$tmp"
else
  echo "  找不到 ~/.claude.json，請先執行一次 claude 登入後再裝。"; exit 1
fi

echo "== 2/4 建立 systemd 使用者服務 =="
mkdir -p "$UNIT_DIR"
[[ -f "$UNIT_DIR/$UNIT" ]] && cp "$UNIT_DIR/$UNIT" "$BACKUP/"
sed -e "s|@WORKDIR@|$WORKDIR|g" \
    -e "s|@CLAUDE@|$CLAUDE_BIN|g" \
    -e "s|@NAME@|$NAME|g" \
    -e "s|@PATH@|$PATH|g" \
    "$HERE/systemd/$UNIT.in" >"$UNIT_DIR/$UNIT"
systemctl --user daemon-reload
systemctl --user enable --now "$UNIT"
systemctl --user restart "$UNIT"

echo "== 3/4 啟用 linger（沒登入桌面也會執行）=="
loginctl show-user "$USER" -p Linger >"$BACKUP/linger-before.txt" || true
sudo loginctl enable-linger "$USER"

if [[ $SLEEP_TWEAK == 1 ]]; then
  echo "== 4/4 關閉自動休眠（螢幕關閉和鎖定照常）=="
  [[ -d /etc/systemd/logind.conf.d ]] && cp -r /etc/systemd/logind.conf.d "$BACKUP/etc-logind.conf.d"
  sudo install -Dm644 "$HERE/logind/90-claude-remote-no-suspend.conf" \
    /etc/systemd/logind.conf.d/90-claude-remote-no-suspend.conf
  echo "  設定會在下次開機生效（立即生效需 sudo systemctl restart systemd-logind，會登出桌面）"
else
  echo "== 4/4 略過休眠設定 =="
fi

sleep 3
echo
systemctl --user --no-pager status "$UNIT" | head -n 8
echo
echo "完成！在手機打開 Claude App → Code，找「$NAME」就能操控。"
echo "移除：./uninstall.sh"
