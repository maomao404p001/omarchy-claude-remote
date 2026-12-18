#!/bin/bash
# 移除 Claude Remote Control 常駐服務與休眠設定。
set -uo pipefail
UNIT="claude-remote-control.service"

systemctl --user disable --now "$UNIT" 2>/dev/null
rm -f "$HOME/.config/systemd/user/$UNIT"
systemctl --user daemon-reload

if [[ -f /etc/systemd/logind.conf.d/90-claude-remote-no-suspend.conf ]]; then
  sudo rm /etc/systemd/logind.conf.d/90-claude-remote-no-suspend.conf
  echo "已移除休眠設定（下次開機恢復原本的休眠行為）"
fi

echo "已移除服務。linger 保持開啟；要關閉請執行：sudo loginctl disable-linger $USER"
