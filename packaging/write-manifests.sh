#!/bin/bash
# Writes what npm, Homebrew and winget need to know about a release, from the folder that holds its
# archives: packaging/write-manifests.sh <folder>. The result goes to build/manifests.
set -euo pipefail

archives="$(cd "$1" && pwd)"
cd "$(dirname "$0")/.."
version="$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)"
home="https://github.com/toneyavuz/obelus"
base="$home/releases/download/v$version"
target="build/manifests"
winget="$target/winget/manifests/t/toneyavuz/Obelus/$version"
summary="See what AI changed in your code and approve it, talking aloud"

sha_of() {
  local file="$archives/Obelus-$version-$1"
  [ -f "$file" ] || { echo "missing: $file" >&2 && exit 1; }
  shasum -a 256 "$file" | cut -d ' ' -f 1
}

rm -rf "$target"
mkdir -p "$winget"

entry() { printf '    "%s": { "url": "%s/Obelus-%s-%s", "sha256": "%s" }' "$1" "$base" "$version" "$2" "$(sha_of "$2")"; }
{
  printf '{\n  "version": "%s",\n  "archives": {\n' "$version"
  entry darwin-arm64 macos-arm64.zip && printf ',\n'
  entry darwin-x64 macos-x64.zip && printf ',\n'
  entry linux-arm64 linux-arm64.tar.gz && printf ',\n'
  entry linux-x64 linux-x64.tar.gz && printf ',\n'
  entry win32-arm64 windows-arm64.zip && printf ',\n'
  entry win32-x64 windows-x64.zip && printf '\n  }\n}\n'
} > "$target/archives.json"

cat > "$target/obelus.rb" <<CASK
cask "obelus" do
  arch arm: "arm64", intel: "x64"

  version "$version"
  sha256 arm:   "$(sha_of macos-arm64.dmg)",
         intel: "$(sha_of macos-x64.dmg)"

  url "$home/releases/download/v#{version}/Obelus-#{version}-macos-#{arch}.dmg"
  name "Obelus"
  desc "$summary"
  homepage "$home"

  depends_on macos: :sonoma

  app "Obelus.app"
  binary "#{appdir}/Obelus.app/Contents/Helpers/obelus"

  zap trash: "~/Library/Application Support/Obelus"
end
CASK

cat > "$winget/toneyavuz.Obelus.yaml" <<MANIFEST
PackageIdentifier: toneyavuz.Obelus
PackageVersion: $version
DefaultLocale: en-US
ManifestType: version
ManifestVersion: 1.10.0
MANIFEST

cat > "$winget/toneyavuz.Obelus.locale.en-US.yaml" <<MANIFEST
PackageIdentifier: toneyavuz.Obelus
PackageVersion: $version
PackageLocale: en-US
Publisher: toneyavuz
PackageName: Obelus
PackageUrl: $home
License: AGPL-3.0-only
ShortDescription: $summary
ManifestType: defaultLocale
ManifestVersion: 1.10.0
MANIFEST

cat > "$winget/toneyavuz.Obelus.installer.yaml" <<MANIFEST
PackageIdentifier: toneyavuz.Obelus
PackageVersion: $version
InstallerType: inno
Scope: user
Commands: [obelus]
Installers:
  - Architecture: x64
    InstallerUrl: $base/Obelus-$version-windows-x64-setup.exe
    InstallerSha256: $(sha_of windows-x64-setup.exe | tr a-f A-F)
  - Architecture: arm64
    InstallerUrl: $base/Obelus-$version-windows-arm64-setup.exe
    InstallerSha256: $(sha_of windows-arm64-setup.exe | tr a-f A-F)
ManifestType: installer
ManifestVersion: 1.10.0
MANIFEST
find "$target" -type f
