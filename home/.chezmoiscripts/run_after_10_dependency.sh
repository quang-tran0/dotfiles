#!/bin/bash

# packages.txt nằm ở gốc repo, ngoài thư mục source (.chezmoiroot = home).
# Không gọi `chezmoi` ở đây: trong lúc apply, chezmoi đang giữ khoá state nên lệnh con sẽ bị treo.
# CHEZMOI_WORKING_TREE do chezmoi truyền vào; khi chạy tay thì lấy theo vị trí script.
repo_root="${CHEZMOI_WORKING_TREE:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}"
packages_file="$repo_root/packages.txt"

if [ ! -f "$packages_file" ]; then
    echo "Không tìm thấy $packages_file"
    exit 1
fi

helper=$(command -v paru || command -v yay)

if [ -z "$helper" ]; then
    echo "No supported AUR helper found (paru or yay)."
    exit 1
fi

mapfile -t packages < <(
    sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$packages_file"
)

mapfile -t missing < <(
    pacman -T "${packages[@]}"
)

if [ ${#missing[@]} -eq 0 ]; then
    echo "All dependencies are installed."
    exit 0
fi

echo "Missing dependencies:"
printf '  - %s\n' "${missing[@]}"

# --sudoloop: paru/yay tự giữ sudo trong lúc build gói AUR lâu, không hỏi lại mật khẩu giữa chừng
"$helper" -S --needed --noconfirm --sudoloop "${missing[@]}"
