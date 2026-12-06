#!/bin/bash
# Cài paru (AUR helper) trước mọi thứ khác, để các script sau (10_dependency) dùng được.
# Chạy một lần; nếu máy đã có paru hoặc yay thì bỏ qua.

set -euo pipefail

if command -v paru >/dev/null 2>&1 || command -v yay >/dev/null 2>&1; then
    echo "Đã có AUR helper ($(command -v paru || command -v yay)), bỏ qua cài paru."
    exit 0
fi

if [ "$(id -u)" -eq 0 ]; then
    echo "Không chạy script này bằng root: makepkg không cho build gói với root."
    exit 1
fi

echo "==> Cài base-devel và git"
sudo pacman -S --needed --noconfirm base-devel git

build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT

echo "==> Build paru-bin từ AUR"
git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$build_dir/paru-bin"
(cd "$build_dir/paru-bin" && makepkg -si --noconfirm)

echo "==> Đã cài $(paru --version | head -n1)"
