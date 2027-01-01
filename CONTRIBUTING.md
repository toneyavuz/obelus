# Contributing to Obelus

A bug report, a correction of a translation and a test on Windows or Linux help as much as code.

## Before you write code

- Found a bug or miss something? [Open an issue](https://github.com/toneyavuz/obelus/issues/new/choose).
- For anything larger than a small fix, wait until the issue settles what to build. It saves you work that
  cannot be merged.
- Found a security problem? Do not open an issue. Follow [SECURITY.md](SECURITY.md).

## Make a change

1. Fork the repository and create a branch from `main`.
2. Set the project up as described in [Build it yourself](README.md#build-it-yourself).
3. Write the change together with its tests. New behavior needs a test, a fixed bug needs one that failed before.
4. Run the same checks as the pull request:

   ```sh
   dart format lib test tool packages
   flutter analyze
   flutter test test
   (cd packages/obelus_core && dart test)
   (cd packaging/npm && npm ci && npm run check && npm test)
   ```

5. Commit with a sign-off, see below, and open a pull request against `main`.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example
`fix: keep the reviews of a moved file`.

You may use AI to write code. You answer for every line of it, so read and understand it first.

## Sign your work

Every commit needs a line that certifies the
[Developer Certificate of Origin](https://developercertificate.org): you wrote the change or have the right to
pass it on under the license of the project.

```
Signed-off-by: Your Name <you@example.com>
```

`git commit --signoff` adds the line for you, with the name and address of your git settings. Forgot it in the last
commit? `git commit --amend --signoff` adds it. You keep the copyright of what you write, and it is published under the
[license of Obelus](LICENSE).

## What to keep in mind

- **The person approves, not the assistant.** No change may let the assistant approve a file or write code that the
  person had no chance to see.
- **No text in the code.** What a person reads or hears is in `lib/language/text`, in every language Obelus speaks.
- **New dependencies** need a license that fits the AGPL and a line in
  [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
- **No keys and no personal paths** in code, tests or pictures.

How decisions are made is written in [GOVERNANCE.md](GOVERNANCE.md). Everyone who takes part follows the
[Code of Conduct](CODE_OF_CONDUCT.md).
