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
- An edit updates the accessibility value without rebuilding the editor; the editor rebuilds only when `minLines` or `maxLines` sets its height and the line count changes. The highlight theme and the line height are computed again only when they change.

### Fixed

- Going back from an app's controller or focus node to none starts with fresh ones instead of the old text; the replaced ones are disposed.
- The line markers are one code line tall at any text scale, from the first frame.
- The selection takes the selection color of the text fields of the theme.
- The README says that the editor colors a token by the first segment of its scope, which departs from the syntax rule of OITO2 UI.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2CodeEditor`: an editable code field built on `re_editor`, colored with the theme's syntax palette, with line numbers, highlighted lines, line markers for errors, warnings and information (`Oito2LineMarker`) and a read-only mode.
- Known limit: `re_editor` imports Flutter's `material.dart`, so apps that use the editor pull in Material even though this package's own code uses `material_ui`.
