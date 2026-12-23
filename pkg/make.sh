#!/bin/bash
# Builds the single binary, the .deb and the portable archive into dist/.
set -euo pipefail
cd "$(dirname "$0")/.."
zig=${ZIG:-zig}
v=$(sed -n 's/^pub const version = "\(.*\)";/\1/p' build.zig)
"$zig" build --release=safe
rm -rf dist; mkdir -p dist
install -m 755 zig-out/bin/den-task-manager dist/den-task-manager
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
r=$d/deb; chmod 755 "$d"
install -Dm 755 dist/den-task-manager "$r/usr/bin/den-task-manager"
install -Dm 644 pkg/den-task-manager.desktop "$r/usr/share/applications/den-task-manager.desktop"
for f in pkg/icons/*.png; do s=$(basename "$f" .png); install -Dm 644 "$f" "$r/usr/share/icons/hicolor/${s}x$s/apps/den-task-manager.png"; done
install -Dm 644 pkg/io.github.wolf_g88.den_task_manager.metainfo.xml "$r/usr/share/metainfo/io.github.wolf_g88.den_task_manager.metainfo.xml"
grep -q "version=\"$v\"" pkg/io.github.wolf_g88.den_task_manager.metainfo.xml || { echo "add $v to the releases in pkg/io.github.wolf_g88.den_task_manager.metainfo.xml"; exit 1; }
install -Dm 644 pkg/copyright "$r/usr/share/doc/den-task-manager/copyright"
# Software centers such as Discover only show an app's own page when they know
# which package it belongs to. The metainfo file can't say that; this list can.
cat_dir=$r/usr/share/swcatalog
mkdir -p "$cat_dir/xml"
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo '<components version="0.16" origin="den-task-manager">'
    sed -e '/^<?xml/d' -e '/<metadata_license>/d' \
        -e 's|^  <launchable|  <pkgname>den-task-manager</pkgname>\n&|' \
        -e 's|^  <icon type="stock">.*|&\n  <icon type="cached" width="64" height="64">den-task-manager.png</icon>\n  <icon type="cached" width="128" height="128">den-task-manager.png</icon>|' \
        pkg/io.github.wolf_g88.den_task_manager.metainfo.xml
    echo '</components>'
} > "$cat_dir/xml/den-task-manager.xml"
for s in 64 128; do install -Dm 644 pkg/icons/$s.png "$cat_dir/icons/den-task-manager/${s}x$s/den-task-manager.png"; done
mkdir -p "$r/DEBIAN"
cat > "$r/DEBIAN/control" <<C
Package: den-task-manager
Version: $v
Architecture: amd64
Maintainer: Wolf Tech <Wolf-G88@users.noreply.github.com>
Homepage: https://github.com/Wolf-G88/Den-Task-Manager
Section: utils
Priority: optional
Installed-Size: $(du -sk "$r/usr" | cut -f1)
Recommends: fonts-dejavu-core | fonts-noto-core
Suggests: den-penthouse, pkexec, xdg-utils
Description: small, fast task manager
 Den Task Manager shows processes, applications, services and the load of
 every part of the computer in one static program, with no background services.
C
dpkg-deb --root-owner-group -Zxz --build "$r" "dist/den-task-manager_${v}_amd64.deb" >/dev/null
t=$d/den-task-manager-$v; mkdir -p "$t"
cp -r dist/den-task-manager pkg/install.sh pkg/den-task-manager.desktop pkg/io.github.wolf_g88.den_task_manager.metainfo.xml pkg/icons README.md LICENSE "$t/"; chmod 755 "$t/install.sh"
tar -C "$d" --owner=0 --group=0 -czf "dist/den-task-manager-$v-linux-x86_64.tar.gz" "den-task-manager-$v"
# Discover titles a downloaded package after its file name, so this copy has a
# proper one.
cp "dist/den-task-manager_${v}_amd64.deb" "dist/Den Task Manager.deb"
ls -l dist
