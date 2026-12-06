#!/bin/bash
# Dựng lại thanh taskbar (panel) của KDE Plasma theo bố cục bên dưới.
# Chạy lại tự động mỗi khi nội dung file này thay đổi (run_once theo nội dung),
# nên muốn đổi app ghim / thứ tự widget thì sửa ở đây rồi `chezmoi apply`.
# Cần một phiên Plasma đang chạy; nếu không có thì bỏ qua và in lệnh để chạy lại sau.

set -euo pipefail

qdbus="$(command -v qdbus6 || command -v qdbus || true)"
# Đường dẫn file script trong repo (chezmoi chạy bản copy tạm nên $0 không dùng được)
if [ -n "${CHEZMOI_SOURCE_DIR:-}" ] && [ -n "${CHEZMOI_SOURCE_FILE:-}" ]; then
    self="$CHEZMOI_SOURCE_DIR/$CHEZMOI_SOURCE_FILE"
else
    self="$0"
fi

if [ -z "$qdbus" ] || ! "$qdbus" org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; then
    echo "Không thấy phiên Plasma đang chạy (hoặc thiếu qdbus6), bỏ qua dựng panel."
    echo "Sau khi đăng nhập KDE, chạy: bash $self"
    exit 0
fi

echo "==> Dựng lại panel Plasma"

"$qdbus" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
// Xoá mọi panel hiện có rồi tạo lại từ đầu
panels().forEach(function (p) { p.remove(); });

var panel = new Panel;
panel.location = "bottom";
panel.height = 46;
panel.floating = true;
panel.hiding = "autohide";        // none | autohide | dodgewindows | windowsgobelow
panel.alignment = "center";
panel.lengthMode = "fill";

// Từ trái sang phải
var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "archlinux");

var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:systemsettings.desktop",
    "applications:org.kde.plasma-systemmonitor.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.dolphin.desktop",
    "preferred://browser"
]);

panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");
'

echo "Đã dựng lại panel."
