# Builds Obelus for the processor of this computer, puts its programs inside, and packs it as a setup
# program and a .zip.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Set-Location (Join-Path $PSScriptRoot '..')

$version = (Select-String -Path pubspec.yaml -Pattern '^version: ([0-9.]+)').Matches[0].Groups[1].Value
$isArm = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq 'Arm64'
$arch = if ($isArm) { 'arm64' } else { 'x64' }
$bundle = "build/windows/$arch/runner/Release"
$target = 'build/release'
$stage = 'build/windows-stage/Obelus'

flutter build windows --release
New-Item -ItemType Directory -Force "$bundle/bin", $target | Out-Null
dart compile exe packages/obelus_core/bin/obelus.dart "--define=OBELUS_VERSION=$version" --output "$bundle/bin/obelus.exe"

$generator = if ($isArm) { @('-A', 'ARM64', '-T', 'ClangCL') } else { @('-A', 'x64') }
cmake -S native/whisper -B build/whisper @generator
cmake --build build/whisper --config Release --target obelus-whisper --parallel
Copy-Item build/whisper/Release/obelus-whisper.exe "$bundle/bin/"

$studio = & "${env:ProgramFiles(x86)}/Microsoft Visual Studio/Installer/vswhere.exe" -latest -products * -property installationPath
$runtime = Get-ChildItem "$studio/VC/Redist/MSVC/*/$arch/Microsoft.VC*.CRT" -Directory | Sort-Object FullName | Select-Object -Last 1
Get-ChildItem "$($runtime.FullName)/*" -Include 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll' | Copy-Item -Destination $bundle

if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force (Split-Path $stage) | Out-Null
Copy-Item -Recurse $bundle $stage
Copy-Item LICENSE, THIRD-PARTY-NOTICES.md $stage
Compress-Archive -Force -Path $stage -DestinationPath "$target/Obelus-$version-windows-$arch.zip"

$compiler = Get-Command iscc -ErrorAction SilentlyContinue
$inno = if ($compiler) { $compiler.Source } else { "${env:ProgramFiles(x86)}/Inno Setup 6/ISCC.exe" }
& $inno /Q "/DVersion=$version" "/DArch=$arch" packaging/windows/obelus.iss
Get-ChildItem $target
