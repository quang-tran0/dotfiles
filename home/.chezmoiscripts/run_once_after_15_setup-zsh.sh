#!/bin/bash
# Cài oh-my-zsh + plugin và đổi shell mặc định sang zsh.
# Chạy sau 10_dependency (đã cài zsh, git, starship).
# Không dùng install.sh chính thức vì nó: dừng khi ~/.oh-my-zsh đã tồn tại
# (chezmoi đã tạo custom/aliases.zsh), ghi đè ~/.zshrc, và mở zsh làm treo chezmoi.

set -euo pipefail

ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM="$ZSH_DIR/custom"

plugins=(
    "zsh-syntax-highlighting|https://github.com/zsh-users/zsh-syntax-highlighting.git"
    "zsh-autosuggestions|https://github.com/zsh-users/zsh-autosuggestions.git"
    "zsh-history-substring-search|https://github.com/zsh-users/zsh-history-substring-search.git"
    "auto-notify|https://github.com/MichaelAquilina/zsh-auto-notify.git"
    "you-should-use|https://github.com/MichaelAquilina/zsh-you-should-use.git"
)

for cmd in zsh git; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Thiếu $cmd (lẽ ra 10_dependency đã cài). Dừng."
        exit 1
    fi
done

# 1. oh-my-zsh
if [ -f "$ZSH_DIR/oh-my-zsh.sh" ]; then
    echo "oh-my-zsh đã có, bỏ qua."
else
    echo "==> Cài oh-my-zsh"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$tmp/ohmyzsh"
    mkdir -p "$ZSH_DIR"
    # -n: không ghi đè file chezmoi đã đặt sẵn (vd. custom/aliases.zsh)
    cp -a -n "$tmp/ohmyzsh/." "$ZSH_DIR/"
fi

# 2. Plugin
mkdir -p "$ZSH_CUSTOM/plugins"
for entry in "${plugins[@]}"; do
    IFS='|' read -r name url <<<"$entry"
    dest="$ZSH_CUSTOM/plugins/$name"
    if [ -d "$dest" ]; then
        echo "Plugin $name đã có, bỏ qua."
    else
        echo "==> Cài plugin $name"
        git clone --depth 1 "$url" "$dest"
    fi
done

# 3. Đổi shell mặc định
zsh_path="$(command -v zsh)"
current_shell="$(getent passwd "$USER" | cut -d: -f7)"

if [ "$current_shell" = "$zsh_path" ]; then
    echo "Shell mặc định đã là $zsh_path."
else
    if ! grep -qx "$zsh_path" /etc/shells; then
        echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
    fi
    # Dùng sudo để tận dụng phiên sudo của 00_sudo-keepalive, khỏi hỏi mật khẩu lần nữa
    sudo chsh -s "$zsh_path" "$USER"
    echo "Đã đổi shell mặc định: $current_shell -> $zsh_path (có hiệu lực từ lần đăng nhập sau)."
fi
