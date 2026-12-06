#!/bin/bash
# Ghi vài cài đặt KDE nằm trong kdeglobals:
#   - Terminal, trình duyệt mặc định (System Settings → Default Applications)
#   - Tốc độ animation (System Settings → Animations → Global animation speed)
# Liên kết file → app (PDF, text, http...) nằm ở ~/.config/mimeapps.list, chezmoi quản lý riêng.
# Hiệu ứng cửa sổ (Magic Lamp, wobbly, blur...) nằm trong kwinrc, chezmoi cũng quản lý riêng.
# Chỉ ghi đúng vài khoá thay vì quản lý cả kdeglobals,
# vì file đó còn chứa màu, icon, trạng thái hộp thoại... KDE ghi lại liên tục.
# Ghi rõ cả giá trị mặc định để không bị distro (vd. CachyOS) đặt mặc định khác đè lên.

set -euo pipefail

kwrite="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
if [ -z "$kwrite" ]; then
    echo "Không có kwriteconfig6, bỏ qua cài đặt KDE."
    exit 0
fi

set_kde() {
    # --notify: báo cho KDE đang chạy áp dụng ngay, không cần đăng xuất
    "$kwrite" --notify --file kdeglobals --group "$1" --key "$2" "$3"
    echo "kdeglobals [$1] $2=$3"
}

echo "==> Cài đặt KDE"

# App mặc định
set_kde General TerminalApplication kitty
set_kde General TerminalService kitty.desktop
set_kde General BrowserApplication brave-browser.desktop

# Tốc độ animation: 1 = mặc định (nấc giữa); nhỏ hơn = nhanh hơn, 0 = tắt animation
set_kde KDE AnimationDurationFactor 1
