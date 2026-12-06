#!/bin/bash
# Đặt terminal và trình duyệt mặc định của KDE (System Settings → Default Applications).
# Liên kết file → app (PDF, text, http...) nằm ở ~/.config/mimeapps.list, chezmoi quản lý riêng.
# Chỉ ghi đúng vài khoá trong kdeglobals thay vì quản lý cả file,
# vì kdeglobals còn chứa màu, icon, trạng thái hộp thoại... KDE ghi lại liên tục.

set -euo pipefail

kwrite="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
if [ -z "$kwrite" ]; then
    echo "Không có kwriteconfig6, bỏ qua đặt app mặc định của KDE."
    exit 0
fi

set_default() {
    "$kwrite" --file kdeglobals --group General --key "$1" "$2"
    echo "kdeglobals [General] $1=$2"
}

echo "==> Đặt app mặc định của KDE"
set_default TerminalApplication kitty
set_default TerminalService kitty.desktop
set_default BrowserApplication brave-browser.desktop
