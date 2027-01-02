# Third-party notices

Obelus is licensed under the GNU AGPL, version 3, see [LICENSE](LICENSE). It is built with the work of others.

## Inside the program

| Part | License | Copyright |
|---|---|---|
| [Flutter](https://github.com/flutter/flutter) and the Dart packages listed in `pubspec.lock` | BSD-3-Clause, MIT, Apache-2.0, MPL-2.0 | Their authors. The full texts are inside the program, in `NOTICES.Z` of its Flutter assets. |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | The ggml authors |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) | Apache-2.0 | Xiaomi Corporation and contributors |
| [ONNX Runtime](https://github.com/microsoft/onnxruntime) | MIT | Microsoft Corporation |
| [SoLoud](https://github.com/jarikomppa/soloud) | zlib | Jari Komppa |
| [miniaudio](https://github.com/mackron/miniaudio) | MIT No Attribution | David Reid |
| [Google Sans](https://github.com/googlefonts/googlesans), [Google Sans Code](https://github.com/googlefonts/googlesans-code), [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono), [Fira Code](https://github.com/tonsky/FiraCode) | SIL Open Font License 1.1 | Their Project Authors, see `assets/font` and `site/font` |
| [Codicons](https://github.com/microsoft/vscode-codicons), the icons of the interface, `@vscode/codicons` 0.0.45, unchanged | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | Microsoft Corporation |
| [Material Icon Theme](https://github.com/material-extensions/vscode-material-icon-theme) | MIT | 2025 Material Extensions |
| [Seti UI](https://github.com/jesseweed/seti-ui), as packed for [VS Code](https://github.com/microsoft/vscode) | MIT | 2014 Jesse Weed, Microsoft Corporation |

## Colour themes

All of them are MIT licensed. They are kept in `assets/theme` in a shorter form.

| Themes | Copyright |
|---|---|
| Dark 2026, Light 2026, Dark Modern, Light Modern, Dark+, Light+, Dark and Light (Visual Studio), Dark and Light High Contrast, Abyss, Kimbie Dark, Monokai, Monokai Dimmed, Quiet Light, Red, Solarized Dark, Solarized Light, Tomorrow Night Blue, from [VS Code](https://github.com/microsoft/vscode) | Microsoft Corporation |
| [GitHub](https://github.com/primer/github-vscode-theme) Dark, Dark Dimmed, Light | 2020 Primer |
| [One Dark Pro](https://github.com/Binaryify/OneDark-Pro) | 2013-2022 Binaryify |
| [Atom One Light](https://github.com/akamud/vscode-theme-onelight) | 2015 Mahmoud Ali |
| [Dracula](https://github.com/dracula/visual-studio-code) | 2016 Dracula Theme |
| [Ayu](https://github.com/ayu-theme/vscode-ayu) Dark, Mirage, Light | 2016 Ike Kurghinyan |
| [Night Owl](https://github.com/sdras/night-owl-vscode-theme), Night Owl Light | 2018 Sarah Drasner |
| [Tokyo Night](https://github.com/tokyo-night/tokyo-night-vscode-theme) | 2018-present Enkia |
| [SynthWave ’84](https://github.com/robb0wen/synthwave-vscode) | 2019 Robb Owen |
| [Andromeda](https://github.com/EliverLara/Andromeda) | 2017 Eliver Lara |
| [Catppuccin](https://github.com/catppuccin/vscode) Mocha, Latte | 2021 Catppuccin |
| [Nord](https://github.com/nordtheme/visual-studio-code) | 2016-present Sven Greb |
| [Gruvbox](https://github.com/jdinhify/vscode-theme-gruvbox) Dark, Light | 2017 JD |

## Downloaded when you ask for the speech models

These files are not part of Obelus. The program downloads them from Hugging Face to your computer and
checks each one against a fixed SHA-256.

| Part | License | Copyright |
|---|---|---|
| [Whisper](https://github.com/openai/whisper) models, [converted for whisper.cpp](https://huggingface.co/ggerganov/whisper.cpp) | MIT | OpenAI |
| [Silero VAD](https://github.com/snakers4/silero-vad), [converted for whisper.cpp](https://huggingface.co/ggml-org/whisper-vad) | MIT | Silero Team |
| [Supertonic 3](https://huggingface.co/Supertone/supertonic-3), [converted for sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models) | [OpenRAIL-M](https://huggingface.co/Supertone/supertonic-3/blob/main/LICENSE) | Supertone Inc. |

The OpenRAIL-M license of Supertonic 3 restricts some uses, listed in its Attachment A. They apply to
everybody who uses that voice.

Claude and Claude Code are products of Anthropic, Codex and ChatGPT of OpenAI, Gemini and Antigravity of
Google. They are not part of Obelus, which starts the one that you installed and signed in to. Obelus is
not made, endorsed or sponsored by any of them.

## The MIT License

It holds for every part above that is marked as MIT.

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
> associated documentation files (the "Software"), to deal in the Software without restriction,
> including without limitation the rights to use, copy, modify, merge, publish, distribute,
> sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
> furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or
> substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
> NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
> NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES
> OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
> CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
