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
- The navigation menu's indicator and chevron use `Oito2Motion.normal` and the standard easing.
- `Oito2ImageCropper` dims the area outside the box with `Oito2Opacity.scrim` (0.5) instead of 0.55.

### Fixed

- `Oito2ImageCropper`: changing its controller while a crop preview listens no longer rebuilds the preview during the build; the controllers notify after the frame.
- `Oito2NavigationMenu`: a change in the number of items cancels a pending hover and disposes the old popovers after the frame.
- `Oito2ImageCropper`: the zoom slider is named with the `zoom` text of the catalog and announces the zoom as a percentage of the image, 100% at 1x; the docs of `maxDecodedDimension` say what it bounds.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2QrCode`: painted QR codes through the pure-Dart `qr` package, with error-correction levels, rounded modules and a center image.
- `Oito2SignaturePad` and `Oito2SignatureController`: freehand signing with speed and pressure-driven width, undo, clear and SVG and PNG export.
- `Oito2ImageCropper`, `Oito2CropController` and `Oito2CropPreview`: a crop box with an aspect ratio or a circle, zoom, pan, quarter turns, flip, keyboard and wheel control, a live preview and the crop at the image's resolution.
- `Oito2NavigationMenu`: a website-style header menu with flyout panels and a line that slides under the current item.
