#!/bin/bash
# Tạo các thư mục cá nhân (nếu chưa có) và ghim chúng vào Places của Dolphin.
# Chỉ thêm những mục còn thiếu: không xoá, không đổi thứ tự mục đã có.

set -euo pipefail

# Định dạng: "đường dẫn|tên hiện trong Places|icon|tạo thư mục (1/0)"
places=(
    "$HOME/Desktop|Desktop|user-desktop|1"
    "$HOME/Documents|Documents|folder-documents|1"
    "$HOME/Downloads|Downloads|folder-download|1"
    "$HOME/Music|Music|folder-music|1"
    "$HOME/Pictures|Pictures|folder-pictures|1"
    "$HOME/Videos|Videos|folder-videos|1"
    "$HOME/Projects|Projects|folder-development|1"
    "$HOME/Work|Work|folder|1"
    "$HOME/Source|Source|folder|1"
    "$HOME/Scripts|Scripts|folder-script|1"
    "$HOME/.local/share/chezmoi|chezmoi|folder|0"
)

# 1. Tạo thư mục còn thiếu
for entry in "${places[@]}"; do
    IFS='|' read -r path _ _ create <<<"$entry"
    if [ "$create" = 1 ] && [ ! -d "$path" ]; then
        mkdir -p "$path"
        echo "Đã tạo thư mục: $path"
    fi
done

# 2. Thêm vào Places của Dolphin
xbel="${XDG_DATA_HOME:-$HOME/.local/share}/user-places.xbel"

python3 - "$xbel" "${places[@]}" <<'PY'
import os
import sys
import time
from pathlib import Path
from urllib.parse import quote
from xml.etree import ElementTree as ET
from xml.sax.saxutils import escape, quoteattr

xbel = Path(sys.argv[1])
entries = [arg.split("|") for arg in sys.argv[2:]]

if not xbel.exists():
    xbel.parent.mkdir(parents=True, exist_ok=True)
    xbel.write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        "<!DOCTYPE xbel>\n"
        '<xbel xmlns:bookmark="http://www.freedesktop.org/standards/desktop-bookmarks"'
        ' xmlns:kdepriv="http://www.kde.org/kdepriv"'
        ' xmlns:mime="http://www.freedesktop.org/standards/shared-mime-info">\n'
        "</xbel>\n",
        encoding="utf-8",
    )
    print(f"Đã tạo {xbel}")

text = xbel.read_text(encoding="utf-8")
existing = {
    b.get("href", "").rstrip("/") for b in ET.fromstring(text).iter("bookmark")
}

stamp = int(time.time())
blocks = []
for i, (path, title, icon, _create) in enumerate(entries):
    href = "file://" + quote(os.path.normpath(path))
    if href in existing:
        continue
    blocks.append(
        f" <bookmark href={quoteattr(href)}>\n"
        f"  <title>{escape(title)}</title>\n"
        "  <info>\n"
        '   <metadata owner="http://freedesktop.org">\n'
        f"    <bookmark:icon name={quoteattr(icon)}/>\n"
        "   </metadata>\n"
        '   <metadata owner="http://www.kde.org">\n'
        f"    <ID>{stamp}/{i}</ID>\n"
        "   </metadata>\n"
        "  </info>\n"
        " </bookmark>\n"
    )
    print(f"Đã thêm vào Places: {title} ({path})")

if not blocks:
    print("Places của Dolphin đã đủ, không cần thêm.")
    sys.exit(0)

end = text.rfind("</xbel>")
if end == -1:
    sys.exit(f"{xbel} không hợp lệ: thiếu </xbel>")

new_text = text[:end] + "".join(blocks) + text[end:]
ET.fromstring(new_text)  # kiểm tra XML hợp lệ trước khi ghi

backup = xbel.with_name(xbel.name + ".bak")
backup.write_text(text, encoding="utf-8")
xbel.write_text(new_text, encoding="utf-8")
print(f"Đã lưu bản sao lưu: {backup}")
print("Mở lại Dolphin để thấy thay đổi.")
PY
