#!/bin/bash
# Builds Obelus for Linux and packs it as .tar.gz, .deb and .rpm.
set -euo pipefail
cd "$(dirname "$0")/.."

version="$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)"
machine="$(uname -m)"
case "$machine" in
  x86_64) arch=x64 debian=amd64 ;;
  aarch64) arch=arm64 debian=arm64 ;;
  *) echo "no build for $machine" >&2 && exit 1 ;;
esac
bundle="build/linux/$arch/release/bundle"
target="$PWD/build/release"
name="Obelus-$version-linux-$arch"

flutter build linux --release
mkdir -p "$bundle/bin" "$target"
dart compile exe packages/obelus_core/bin/obelus.dart \
  --define="OBELUS_VERSION=$version" --output "$bundle/bin/obelus"

cmake -S native/whisper -B build/whisper -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/whisper --target obelus-whisper --parallel "${JOBS:-$(nproc)}"
strip -o "$bundle/bin/obelus-whisper" build/whisper/obelus-whisper

cp LICENSE THIRD-PARTY-NOTICES.md "$bundle/"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

cp -a "$bundle" "$stage/obelus"
tar -C "$stage" -czf "$target/$name.tar.gz" obelus

root="$stage/root"
install -d "$root/usr/bin" "$root/usr/lib" "$root/usr/share/applications"
cp -a "$bundle" "$root/usr/lib/obelus"
ln -s ../lib/obelus/bin/obelus "$root/usr/bin/obelus"
install -m 644 packaging/linux/io.github.toneyavuz.obelus.desktop "$root/usr/share/applications/"
for size in 128 512; do
  install -D -m 644 "packaging/obelus-$size.png" \
    "$root/usr/share/icons/hicolor/${size}x$size/apps/obelus.png"
done

rpmbuild --quiet -bb packaging/linux/obelus.spec --target "$machine" \
  --define "obelus_version $version" --define "obelus_root $root" --define "_topdir $stage/rpm"
mv "$stage/rpm/RPMS/$machine/"*.rpm "$target/$name.rpm"

install -d "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<CONTROL
Package: obelus
Version: $version
Architecture: $debian
Maintainer: toneyavuz <toneyavuz@users.noreply.github.com>
Section: devel
Priority: optional
Depends: git, libgtk-3-0t64 | libgtk-3-0
Recommends: pulseaudio-utils, speech-dispatcher
Homepage: https://github.com/toneyavuz/obelus
Description: See what AI changed in your code and approve it, talking aloud
 Claude, Codex or Gemini walks you through a project and talks with you. Its light falls on
 the lines it means, one example runs through the code, and it keeps your notes.
 Needs Claude Code, Codex or Antigravity on the same computer.
CONTROL
dpkg-deb --build --root-owner-group "$root" "$target/$name.deb" > /dev/null
ls -la "$target"
