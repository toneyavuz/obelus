# Obelus

[![check](https://github.com/toneyavuz/obelus/actions/workflows/check.yml/badge.svg)](https://github.com/toneyavuz/obelus/actions/workflows/check.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/toneyavuz/obelus/badge)](https://scorecard.dev/viewer/?uri=github.com/toneyavuz/obelus)
[![License: AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue)](LICENSE)

AI writes much of your code. Obelus shows you what became of it, explains it to you aloud, and keeps
what you approved.

Open a project after a day or a month of work with AI. Obelus knows which files you never reviewed
and which ones changed since you approved them. Claude, Codex or Gemini takes you through them,
tells what each change does for the people who use your product, and answers you. The judgement is
yours, and so is the approval.

![The assistant explains two lines. The example is Alice, who buys two coffees, and beside the lines stand the values 45.1, 45.2 and 90.30000000000001.](docs/picture/walk.png)

- **You talk, it answers aloud.** Ask, disagree, change the subject. With a headset you can simply
  talk over it, with loudspeakers you press space. When you did not follow, say so, and it explains
  more simply or with an example.
- **You see how long it will talk, and can go back.** What it says stands below the code as a wave, in
  steps, with the time that is left. Click a sentence to hear it again, and the light returns to its
  lines. Every earlier answer can be heard again too.
- **What waits for you has a colour.** A file is not reviewed until you approve it, and changed when it
  became different after that. This does not depend on git or on a date.
- **Every review stays.** The clock beside a file shows each time you approved it and what had changed
  since the time before. A file that only moved keeps its reviews.
- **Nothing is approved but by you.** Press the button or say it. The assistant cannot approve for you.
- **Try it.** Ask what happens in a case, and it writes a test and runs it in a throwaway copy, without
  network, `.env` files or a database. This works on macOS so far.
- **A map of the whole project.** As a wave, as squares or as a list, whichever you read best.
- **Stories instead of files.** It takes you through the code the way things happen in it: a sale is
  made, a day is closed. One concrete example goes along, with its values beside the lines.
- **Names are links.** Click a file, a folder or a function in what it said and you are there.
- **Notes write themselves.** Say "note that down". A note can carry new code, and you decide whether
  it goes into the file.
- **It knows your project.** It reads the `CLAUDE.md` or `AGENTS.md` of the part you are in. Say
  "remember this" and it keeps your word for every later talk.
- **The look of your editor.** Obelus opens in Dark 2026, the dark theme of VS Code. You can choose
  One Dark Pro, Dracula, GitHub, Monokai and 33 more, the file icons and your own code font.

![The map shows all files of the project as one long wave. Orange ones changed and wait, green ones are approved, grey ones are not reviewed. Above them two stories run as coloured lines that cross in two files.](docs/picture/map.png)

## Install

There is no release yet. Until then, [build it yourself](#build-it-yourself).

You need [git](https://git-scm.com) and one of these, signed in with your plan:
[Claude Code](https://claude.com/claude-code), [Codex](https://openai.com/codex) or, for Gemini, the
[Antigravity CLI](https://antigravity.google). Obelus finds the one you have and starts it on your
computer, so what you say counts toward the limit of your own plan. When you have several, choose
between them under Settings > AI. There you also change the account: the program opens its own
sign-in page in your browser, and Obelus never sees your password.

Obelus takes no API key, not even one that it finds in the environment, and it does not start a
program that is signed in with one. Before each question it looks at how much of the plan is left, and
it stops at the limit.

These are the ways to get the first release once it is out:

| | |
|---|---|
| macOS 14 or later | `brew install --cask toneyavuz/tap/obelus` or the `.dmg` from the [latest release](https://github.com/toneyavuz/obelus/releases/latest) |
| Windows 10 or later | `winget install toneyavuz.Obelus` or the `-setup.exe` from the latest release |
| Linux | the `.deb`, `.rpm` or `.tar.gz` from the latest release |
| Any of them, with Node 22 | `npx obelus-review` in the folder of your project |

## Use

Start Obelus and open a project, or run `obelus` in its folder. Then press the microphone, or space,
and talk. You can also write.

| | |
|---|---|
| Space | talk, or make it stop |
| Enter | write instead. In the empty field it takes you to the next step |
| Escape | silence, or stop pointing at lines |
| Left and right | back to where you were, and forward. On the map, left goes out of a folder |
| J, K and L | hear the sentence before, pause or go on, skip to the next sentence |
| Ctrl or ⌘ with 1 to 4 | code, map, notes, conversation |
| Ctrl or ⌘ with + and − | font size |
| Ctrl or ⌘ with a comma | settings: theme, file icons, language, font, model, voice |

On a Mac the settings and the microphone are in the menu bar too, under the ÷.

`obelus notes` prints the notes of a project. Hand them to your coding agent when you want them carried
out.

You can also say "again", "wait" or "go on".

Obelus speaks English, Chinese, Hindi, Spanish, Arabic, French, Bengali, Portuguese, Russian,
Indonesian and Turkish.

## The voice

The first time you talk, Obelus offers to download two speech models: Whisper for speech-to-text and
Supertonic for text-to-speech, 720 MB on a Mac with Apple silicon and 336 MB elsewhere. Both run
locally. There are ten voices, and in the settings each of them introduces itself. On a Mac you can
begin without the models, with the voice and the dictation of the system.

The screen stays on while the two of you talk. After twenty minutes without a word Obelus closes the
microphone.

## What leaves your computer

Your words as text and the code that the assistant reads go to its maker: Anthropic for Claude, OpenAI
for Codex, Google for Gemini. The sound of your voice does not leave your computer. Obelus itself
has no account, no server and no tracking.

Notes, stories, the files you talked about and the last lines of your talk are kept outside your
projects:

| | |
|---|---|
| macOS | `~/Library/Application Support/Obelus` |
| Windows | `%APPDATA%\Obelus` |
| Linux | `~/.local/share/obelus` |

The assistant can read every file of the project that you open. Codex reads with commands, in a sandbox
that cannot write and has no network. The assistant can propose new code, and the program refuses to
write that code before you had the chance to see it and answer. What was written can be taken back, by
you or by saying so.

## Build it yourself

You need [Flutter 3.50](https://docs.flutter.dev/get-started/install) and the desktop tools it asks
for.

```sh
flutter pub get
flutter run -d macos          # or windows, linux
flutter test && (cd packages/obelus_core && dart test)
packaging/build-macos.sh      # or build-linux.sh, build-windows.ps1
```

The themes and icons come from VS Code and its marketplace. `dart run tool/theme/gather-themes.dart`
and `dart run tool/theme/gather-icons.dart` fetch them again.

`packages/obelus_core` reads projects, keeps the record and talks to the assistants, without a window.
`lib` is the window. `native` holds the two programs that listen. `tool/talk` has a conversation with
a real assistant and writes down what a person would see and hear, which is the way to try a change of
[the instructions](lib/companion/instruction.dart):

```sh
TALK_PROJECT=~/my-project TALK_SAY="what happens on a sale|go on" flutter test tool/talk/talk_test.dart
```

## Take part

Report a bug or propose an idea in the [issues](https://github.com/toneyavuz/obelus/issues), questions are welcome there
too. [CONTRIBUTING.md](CONTRIBUTING.md) says how to send a change, [GOVERNANCE.md](GOVERNANCE.md) how decisions are made
and [SECURITY.md](SECURITY.md) how to report a vulnerability. What changed in each version stands under
[releases](https://github.com/toneyavuz/obelus/releases).

## The name

The obelus is one of the oldest review marks. More than two thousand years ago, scholars in
Alexandria put it beside lines of Homer that they doubted. They did not delete the line, they marked
it for the reader to judge. It began as a plain stroke and later became ÷.

## License

Copyright (C) 2026 toneyavuz. Obelus is free software under the
[GNU Affero General Public License, version 3 only](LICENSE). You may use, change and share it. Who
passes on a changed Obelus, or lets others use one over a network, has to give them its source under
the same license.

The license covers the code. It gives no right to the name Obelus or to its mark, so a changed version
needs a name of its own. Obelus is built with the work of others, see
[Third-party notices](THIRD-PARTY-NOTICES.md).
