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

### Fixed

- A relative `XDG_CONFIG_HOME` counts as unset, as the XDG Base Directory Specification asks, so the configuration files are read from `$HOME/.config`.

## [0.8.1] - 2026-12-26

### Changed

- The version follows the OITO2 UI specification: the packages of OITO2 UI for Flutter go from 0.3 to 0.8.1, the specification version they implement, and the README presents the package as part of the Flutter SDK of the [OITO2 UI](https://github.com/oito2/oito2_ui) design system.

### Fixed

- `Oito2SystemSettingsScope`: a read that ends after a newer change, or after a newer read, no longer replaces the newer settings.
- A malformed D-Bus address leaves the GSettings and desktop portal sources empty instead of stopping the reader; the other sources still work.
- `Oito2SystemSettingsReader.close` closes every store even when one fails to close, and the scope reports a failure to close instead of letting it escape.
- On COSMIC, the watched settings follow changes to the `v1` corner radii files too, not only the `v2` ones.
- A configuration path that is not a regular file, such as a pipe or a device, or a file larger than 1 MiB, reads as missing instead of blocking or filling the memory.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Settings.load`, `Oito2Settings.watch` and `Oito2Settings.reader`: the operating system preferences read into `Oito2SystemSettings`, and `Oito2SystemSettingsScope`, which keeps an `Oito2SystemScope` in sync with them.
- On Linux: the window button layout of GNOME, Budgie, Pantheon, Unity, Cinnamon, MATE, KDE Plasma, Xfce and COSMIC; the accent color, color scheme, high contrast, reduced motion, text scale and cursor size from the XDG desktop portal, GSettings and the desktop configuration files; and the corner roundness and interface density of COSMIC. Changes are followed while the app runs.
- On Windows, macOS, Android, iOS and the web: the platform accent color (through `system_theme`), brightness and high contrast.
- `Oito2SystemSettingsReader`, the source interfaces and `Oito2ConfigParsers`, for custom sources and tests.
