# Contributing to OITO2 UI for Flutter

Thanks for considering a contribution. This document covers how to set up the workspace, the checks a change must pass, and how a release is published.

By participating in this project you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you start

For anything beyond a small fix (a new component, a change to a public API, a new dependency), open an issue first to discuss it. The design values, texts and behavior rules come from the [OITO2 UI](https://github.com/oito2/oito2_ui) design system: a change to a token, a catalog text or a rule belongs there, and this SDK follows its next release.

## Development setup

Requirements: Flutter 3.50 or later on the stable channel (Dart 3.14 or later); the CI builds with the release pinned in [`.github/actions/setup-flutter/action.yml`](.github/actions/setup-flutter/action.yml).

```bash
git clone https://github.com/oito2/oito2_ui_flutter.git
cd oito2_ui_flutter
flutter pub get
```

The repository is a pub workspace: the packages live in [`packages/`](packages/), the showcase app in [`example/`](example/), and the conformance suite in [`tools/conformance/`](tools/conformance/).

## Checks

Run the same checks the CI runs before opening a pull request. Run the tests of each package from its own directory, never from the workspace root:

```bash
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run tool/generate_docs.dart --check

cd packages/oito2_ui && flutter test && cd ../..
# ... the same in every other folder of packages/
cd example && flutter test && cd ..
cd tools/conformance && flutter test && cd ../..
```

When the showcase changes, also build it for the web and check the build:

```bash
cd example
flutter build web --release --no-web-resources-cdn --base-href /oito2_ui_flutter/
cd ..
dart run tool/check_web_build.dart example/build/web /oito2_ui_flutter/
```

After a change to a doc comment or a `CHANGELOG.md`, regenerate the API reference and changelogs the showcase shows with `dart run tool/generate_docs.dart`.

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs these checks on every push and pull request, and builds the showcase for Linux, Windows, macOS, iOS, Android and the web.

## Writing code

- Every hand-written Dart file, and every hand-maintained native file of `example/`, starts with the GPL-3.0 notice used in the existing files ("Copyright (C) 2026  OITO2").
- Doc comments are prose with `[name]` references, "Returns ..." and "Throws an [X] when ...".
- Every clickable control shows the click (hand) cursor.
- A fix comes with a regression test that fails without it. Golden tests use the tolerant comparator of `oito2_ui_test_utils`.
- Conformance vectors are copied from a release tag of the design system, never edited by hand: `dart run tool/sync_conformance.dart <path-to-oito2_ui> <tag>`.

## Changelogs

Each package has its own `CHANGELOG.md`, following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), in English. Add an entry under `[Unreleased]` in the changelog of every package a user-facing change touches; internal refactors need none.

## Pull requests

- Describe what changed and why; link the issue it addresses.
- Keep the pull request scoped to one change.
- A maintainer reviews it and merges it with squash or rebase once CI is green; the history of `main` is linear.

## Releases

All packages share one version: until 1.0.0, the minor version is the minor of the OITO2 UI specification they implement. Only repository admins can create, move or delete release tags: a ruleset protects `refs/tags/v*` and `refs/tags/oito2_ui*-v*`, and releases are immutable, so a published release and its tag can no longer change. A release that fails is fixed with a new patch version.

To release `X.Y.Z`:

1. Set `version: X.Y.Z` in the `pubspec.yaml` of every package, and `^X.Y.Z` in the constraints between them, in `example/` and in `tools/conformance/`.
2. Move the `[Unreleased]` entries of each package changelog to a `## [X.Y.Z] - YYYY-MM-DD` section, then regenerate the showcase docs.
3. Commit the release on `main`, push it, and wait for its CI to pass.
4. Push one tag per package, in dependency order, waiting for each version to appear on pub.dev before the next: `oito2_ui_test_utils`, `oito2_ui`, `oito2_ui_syntax`, `oito2_ui_themes`, `oito2_ui_settings`, `oito2_ui_window`, `oito2_ui_extras`, `oito2_ui_files`, then `oito2_ui_code_editor`.

   ```bash
   git tag oito2_ui-vX.Y.Z
   git push origin oito2_ui-vX.Y.Z
   ```

   [`.github/workflows/publish.yml`](.github/workflows/publish.yml) checks that the tagged commit is on `main` with a passing CI, and the tag against the package's `pubspec.yaml` and `CHANGELOG.md` ([`tool/check_release_tag.dart`](tool/check_release_tag.dart)). It publishes through OIDC (no registry tokens in the repository) after a reviewer approves the run in the `pub.dev` environment.

5. Push the `vX.Y.Z` tag. [`.github/workflows/release.yml`](.github/workflows/release.yml) builds the showcase for Linux and Windows and creates the GitHub release with the notes of every package changelog section of that version, the archives, their `SHA256SUMS` and build provenance attestations.

## Reporting bugs and security issues

Open a [GitHub issue](https://github.com/oito2/oito2_ui_flutter/issues) for bugs and feature requests. Report security vulnerabilities privately, never in an issue: use **Security → Report a vulnerability** on the repository page.

## License

By contributing, you agree that your contributions are licensed under the [GNU General Public License v3.0](LICENSE).
