# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Changed

- Released with the packages that implement the OITO2 UI specification 0.10.0; the OITO2 UI packages it depends on are required at 0.10.0.

## [0.9.0] - 2026-12-28

### Changed

- Released with the packages that implement the OITO2 UI specification 0.9.0; the OITO2 UI packages it depends on are required at 0.9.0.

## [0.8.1] - 2026-12-26

### Changed

- The version follows the OITO2 UI specification: the packages of OITO2 UI for Flutter go from 0.3 to 0.8.1, the specification version they implement, and the README presents the package as part of the Flutter SDK of the [OITO2 UI](https://github.com/oito2/oito2_ui) design system.
- `Oito2GitignoreMatcher` with `ignoreCase` folds ASCII letters only, as git does: `café` no longer matches `CAFÉ`, and `k*` no longer matches the Kelvin sign `K`.
- `Oito2CodeBlock` with the shared highlighter no longer copies every grammar to the isolate that highlights long code.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Highlighter`: code highlighted into a `TextSpan` with the colors of an `Oito2SyntaxPalette`, in pure Dart through `re_highlight`, with 28 languages registered by default (`oito2DefaultLanguages`), aliases in any letter case and any other `re_highlight` grammar; `tokenize` gives tokens that can be colored in another isolate.
- `Oito2HighlighterTheme` and `Oito2SyntaxRole`: the highlight.js token scopes mapped to the 11 palette roles.
- `Oito2CodeBlock`: a selectable code block with optional line numbers, highlighted lines (`Oito2LineHighlight`) and a copy button; long code is highlighted in another isolate or shown as plain text.
- The `gitignore` language and `Oito2GitignoreMatcher`, which tells whether a path is ignored with git's rules.
- The bundled JetBrains Mono variable font (SIL Open Font License), so code stays monospaced on every platform, including the web.
