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

### Fixed

- `toggleMaximize` does nothing when the native window can't be reached, instead of failing.
- `Oito2Window.ensureInitialized` keeps the app starting when a native call that applies the initial options fails.
- `Oito2Window.ensureInitialized` shows the window even when its initial options fail, and reports any other native failure as a Flutter error instead of stopping the app's start.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2Window.ensureInitialized`: hides the native title bar on Linux, Windows and macOS (keeping the macOS traffic lights) and returns an `Oito2WindowController` for the `oito2_ui` title bars; it returns null on the web, Android and iOS.
- Window decorations by desktop (`Oito2DecorationMode`): client-side on Windows, macOS, GNOME, COSMIC, KDE Plasma, Budgie and Pantheon, server-side elsewhere, switchable while the app runs.
- `Oito2NativeWindowController`: minimize, maximize, close, drag, the native window menu at the pointer, resize edges drawn by the app on Linux, and a close guard that asks the app before the window closes.
- Requires `window_manager` 0.7 and with it Flutter 3.50, Dart 3.14 and macOS 10.15; on Linux, building it needs the GTK 3, X11 and Xi development files.
