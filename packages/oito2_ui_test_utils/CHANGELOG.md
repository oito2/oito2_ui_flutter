# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Changed

- Released with the packages that implement the OITO2 UI specification 0.10.0.

## [0.9.0] - 2026-12-28

### Changed

- Released with the packages that implement the OITO2 UI specification 0.9.0.

## [0.8.1] - 2026-12-26

### Added

- `goldenMediumDelta` and `goldenMediumTolerance`: a third limit of the golden comparator, which fails a comparison when more than 0.1% of the pixels change by more than 8 out of 255 in some channel, such as a border recolored to a neighboring token (`#E4E4E7` to `#D4D4D8`), which passed before.

### Changed

- **Breaking:** the `GoldenDiff` record of `measureGoldenDiff` gains a `medium` field, the number of pixels that change by more than `goldenMediumDelta`.
- The version follows the OITO2 UI specification: the packages of OITO2 UI for Flutter go from 0.3 to 0.8.1, the specification version they implement, and the README presents the package as part of the Flutter SDK of the [OITO2 UI](https://github.com/oito2/oito2_ui) design system.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `loadGoldenFonts`, `installGoldenComparator` and `runGoldenTests`: the real fonts and the tolerant comparator for golden tests.
- `TolerantGoldenComparator`, `measureGoldenDiff`, `isWithinGoldenTolerance` and `GoldenDiff`, with the limits `goldenTolerance`, `goldenStrongDelta` and `goldenStrongTolerance`, and `OITO2_UPDATE_FAILED_GOLDENS` (`updateFailedGoldensVariable`) to rewrite only the goldens that are missing or differ beyond the tolerance.
