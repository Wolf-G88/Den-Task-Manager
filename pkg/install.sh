#!/bin/sh
# Installs Den Task Manager for the current user only. No root needed.
# Remove it again with: ./install.sh remove
set -e
here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin"
share="${XDG_DATA_HOME:-$HOME/.local/share}"
if [ "$1" = remove ]; then
    rm -f "$bin/den-task-manager" "$share/applications/den-task-manager.desktop" "$share/metainfo/io.github.wolf_g88.den_task_manager.metainfo.xml"
    for s in 16 22 24 32 48 64 128 256 512; do rm -f "$share/icons/hicolor/${s}x$s/apps/den-task-manager.png"; done
    echo "Removed. Settings are still in ~/.config/den-task-manager"
    exit 0
fi
mkdir -p "$bin" "$share/applications" "$share/metainfo"
install -m 644 "$here/io.github.wolf_g88.den_task_manager.metainfo.xml" "$share/metainfo/"
install -m 755 "$here/den-task-manager" "$bin/den-task-manager"
sed "s|^Exec=den-task-manager|Exec=\"$bin/den-task-manager\"|" "$here/den-task-manager.desktop" > "$share/applications/den-task-manager.desktop"
for s in 16 22 24 32 48 64 128 256 512; do
    mkdir -p "$share/icons/hicolor/${s}x$s/apps"
    install -m 644 "$here/icons/$s.png" "$share/icons/hicolor/${s}x$s/apps/den-task-manager.png"
done
echo "Installed. Look for Den Task Manager in your app menu, or run $bin/den-task-manager"
