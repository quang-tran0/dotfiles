#!/bin/bash
# Chạy cuối cùng ở lần cài đầu tiên: dọn phiên sudo và nhắc những việc
# script không tự làm được (vd. chuyển terminal hiện tại sang zsh).

set -uo pipefail

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'

# Huỷ phiên sudo của 00_sudo-keepalive; vòng lặp nền sẽ tự thoát theo.
sudo -k 2>/dev/null || true

echo
echo -e "${CYAN}==> Cài đặt hoàn tất${RESET}"

todo=()

zsh_path="$(command -v zsh || true)"
login_shell="$(getent passwd "$USER" | cut -d: -f7)"
if [ -n "$zsh_path" ] && [ "$login_shell" = "$zsh_path" ] && [ "${SHELL:-}" != "$zsh_path" ]; then
    todo+=("Shell mặc định đã là zsh nhưng phiên hiện tại vẫn là ${SHELL:-?}: chạy 'exec zsh' để dùng ngay, đăng xuất/đăng nhập lại để áp dụng cho mọi ứng dụng.")
fi

if pgrep -x dolphin >/dev/null 2>&1; then
    todo+=("Dolphin đang mở: đóng và mở lại để thấy Places mới.")
fi

if [ ${#todo[@]} -eq 0 ]; then
    echo -e "${GREEN}Không còn việc gì cần làm thêm.${RESET}"
else
    echo -e "${YELLOW}Việc cần làm tiếp:${RESET}"
    for item in "${todo[@]}"; do
        echo -e "  - $item"
    done
fi
echo
