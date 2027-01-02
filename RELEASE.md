# Releases

Versions follow [Semantic Versioning](https://semver.org). Work lands on `main`. Releases come from a branch of their own,
so a fix for users does not have to wait for what is still being built.

| Branch or tag | What it is |
|---|---|
| `main` | daily work, always in a state that passes the checks |
| `release/0.1` | everything that goes into the versions 0.1.x |
| `v0.1.0` | one release, a tag on its release branch |

## Make a release

1. Set the version in `pubspec.yaml` on `main`.
2. Create the branch with `git switch -c release/0.1 main` and push it. For a later fix, pick the commits from `main` into the
   existing branch with `git cherry-pick -x --signoff`, and raise the last number of the version there.
3. Wait until `check` is green on the branch.
4. Tag it with `git tag --sign v0.1.0 -m v0.1.0` and push the tag. The `release` workflow builds the packages for macOS,
   Windows and Linux, writes their checksums, certifies with GitHub that they were built from this commit, and collects all of it
   in a draft.
5. Install the draft on each system and go through one review: open a project, talk, approve a file, start the program
   again and see that the approval is still there.
6. Write into the draft what is new for the people who use Obelus, name fixed vulnerabilities, and publish it. Publishing
   starts the `publish` workflow.
7. Set `version` in `site/app.js`, so the download page offers the files of the new release.

## Check a download

`SHA256SUMS` in each release lists the checksums. The [GitHub CLI](https://cli.github.com) tells whether a file was built
from this repository:

```sh
gh attestation verify Obelus-0.1.0-macos-arm64.dmg --repo toneyavuz/obelus
```
