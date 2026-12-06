#!/bin/bash
# Hỏi mật khẩu sudo MỘT lần ở đầu lần cài đặt đầu tiên (chezmoi init --apply),
# rồi giữ phiên sudo còn hiệu lực cho tới khi chezmoi chạy xong,
# để 01_setup-paru, makepkg và 10_dependency không phải hỏi lại.

set -euo pipefail

echo "==> Nhập mật khẩu sudo một lần cho toàn bộ quá trình cài đặt"
sudo -v

# $PPID là tiến trình chezmoi. Vòng lặp chạy nền làm mới sudo mỗi 60 giây
# (thời gian nhớ mặc định của sudo là 5 phút) và tự thoát khi chezmoi kết thúc.
chezmoi_pid=$PPID
(
    while kill -0 "$chezmoi_pid" 2>/dev/null; do
        sudo -n -v 2>/dev/null || exit
        sleep 60
    done
) >/dev/null 2>&1 &
