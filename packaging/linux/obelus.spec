Name: obelus
Version: %{obelus_version}
Release: 1
Summary: See what AI changed in your code and approve it, talking aloud
License: AGPL-3.0-only
URL: https://github.com/toneyavuz/obelus
Requires: git, gtk3
Recommends: pulseaudio-utils, speech-dispatcher-utils
AutoReqProv: no
%global __strip /bin/true
%global debug_package %{nil}
%global _build_id_links none

%description
Claude, Codex or Gemini walks you through a project and talks with you. Its light falls on the
lines it means, one example runs through the code, and it keeps your notes.
Needs Claude Code, Codex or Antigravity on the same computer.

%install
cp -a %{obelus_root}/. %{buildroot}/

%files
/usr/bin/obelus
/usr/lib/obelus
/usr/share/applications/io.github.toneyavuz.obelus.desktop
/usr/share/icons/hicolor/128x128/apps/obelus.png
/usr/share/icons/hicolor/512x512/apps/obelus.png
