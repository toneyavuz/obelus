#!/bin/bash
# Builds Obelus.app for the processor of this Mac, puts its programs inside, and packs it as a disk
# image. SIGNING_IDENTITY names a "Developer ID Application" certificate. NOTARY_PROFILE names a
# profile stored with "xcrun notarytool store-credentials", and then Apple checks the image too.
set -euo pipefail
cd "$(dirname "$0")/.."

readonly whisper_build="b5907"
readonly whisper_sha256="2482ad38f3c8f25a0521d284c9ad3e5838aaa812f57c936f32624b9b7b1bc36c"

folder="${OBELUS_FOLDER:-Obelus}"
version="$(sed -n 's/^version: \([0-9.]*\).*/\1/p' pubspec.yaml)"
machine="$(uname -m)"
arch="$([ "$machine" = arm64 ] && echo arm64 || echo x64)"
app="build/macos/Build/Products/Release/Obelus.app"
helpers="$app/Contents/Helpers"
frameworks="$app/Contents/Frameworks"
target="build/release"
cache="build/whisper-macos"

fetch_whisper() {
  local archive="$cache/whisper-$whisper_build.zip"
  if [ -d "$cache/build-apple" ]; then return; fi
  mkdir -p "$cache"
  curl --fail --silent --show-error --location --output "$archive" \
    "https://github.com/ggml-org/whisper.cpp/releases/download/$whisper_build/whisper-$whisper_build-xcframework.zip"
  echo "$whisper_sha256  $archive" | shasum --algorithm 256 --check --status
  unzip -q "$archive" 'build-apple/whisper.xcframework/macos-*' -d "$cache"
  rm "$archive"
}

FLUTTER_XCODE_ARCHS="$machine" FLUTTER_XCODE_ONLY_ACTIVE_ARCH=YES \
  flutter build macos --release --dart-define="OBELUS_FOLDER=$folder"

mkdir -p "$helpers" "$target"
dart compile exe packages/obelus_core/bin/obelus.dart \
  --define="OBELUS_FOLDER=$folder" --define="OBELUS_VERSION=$version" --output "$helpers/obelus"

swiftc -O -swift-version 6 -target "$machine-apple-macosx26.0" \
  native/dictation/*.swift -o "$helpers/obelus-dictation"

keep_only_this_processor() {
  if lipo -archs "$1" 2> /dev/null | grep -q ' '; then lipo "$1" -thin "$machine" -output "$1"; fi
}

cp LICENSE THIRD-PARTY-NOTICES.md "$app/Contents/Resources/"

fetch_whisper
slice="$cache/build-apple/whisper.xcframework/macos-arm64_x86_64"
rm -rf "$frameworks/whisper.framework"
cp -R "$slice/whisper.framework" "$frameworks/"
rm -rf "$frameworks/whisper.framework/Headers" "$frameworks/whisper.framework/Modules" \
  "$frameworks/whisper.framework/Versions/A/Headers" \
  "$frameworks/whisper.framework/Versions/A/Modules"
clang++ -std=c++20 -O2 -arch "$machine" -mmacosx-version-min=14.0 native/whisper/main.cpp \
  -I "$slice/whisper.framework/Headers" -F "$slice" -framework whisper \
  -Wl,-rpath,@executable_path/../Frameworks -o "$helpers/obelus-whisper"

find "$frameworks" -type f -perm +111 -print0 | while IFS= read -r -d '' binary; do
  keep_only_this_processor "$binary"
done

if [ -n "${SIGNING_IDENTITY:-}" ]; then
  sign=(codesign --force --options runtime --timestamp --sign "$SIGNING_IDENTITY")
else
  sign=(codesign --force --sign -)
fi
find "$frameworks" -depth \( -name '*.framework' -o -name '*.dylib' \) -exec "${sign[@]}" {} \;
"${sign[@]}" "$helpers/obelus-dictation"
"${sign[@]}" "$helpers/obelus-whisper"
"${sign[@]}" --entitlements macos/Runner/Command.entitlements "$helpers/obelus"
"${sign[@]}" --entitlements macos/Runner/Release.entitlements "$app"
codesign --verify --deep --strict "$app"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
cp -R "$app" "$stage/"
ln -s /Applications "$stage/Applications"
image="$target/Obelus-$version-macos-$arch.dmg"
hdiutil create -quiet -ov -volname Obelus -srcfolder "$stage" -format ULFO "$image"
if [ -n "${SIGNING_IDENTITY:-}" ]; then
  codesign --force --timestamp --sign "$SIGNING_IDENTITY" "$image"
fi
if [ -n "${NOTARY_PROFILE:-}" ]; then
  xcrun notarytool submit "$image" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$image"
  xcrun stapler staple "$app"
fi
ditto -c -k --keepParent "$app" "$target/Obelus-$version-macos-$arch.zip"
ls -la "$target"
