#!/bin/bash
# Mở cổng trên ufw cho các app cần thấy nhau trong mạng nội bộ.
# ufw (mặc định trên CachyOS) chặn mọi kết nối vào, nên LocalSend không tìm thấy máy khác.
# Chỉ mở cho 3 dải IP nội bộ (nhà, trường, quán...), Internet vẫn bị chặn.
# ufw allow không tạo luật trùng, chạy lại nhiều lần vẫn an toàn.
# run_onchange: thêm cổng mới vào đây rồi `chezmoi apply` là script tự chạy lại.

set -euo pipefail

if ! command -v ufw >/dev/null; then
    echo "Không có ufw, bỏ qua cấu hình tường lửa."
    exit 0
fi

LAN_NETS=(192.168.0.0/16 10.0.0.0/8 172.16.0.0/12)

allow_lan() { # <cổng> <ghi chú>
    for net in "${LAN_NETS[@]}"; do
        sudo ufw allow from "$net" to any port "$1" comment "$2"
    done
}

echo "==> Tường lửa (ufw)"

# LocalSend: 53317 TCP (gửi file) + UDP (multicast tìm thiết bị)
allow_lan 53317 LocalSend
