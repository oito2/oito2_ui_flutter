# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Changed

- Released with the packages that implement the OITO2 UI specification 0.10.0; the OITO2 UI packages it depends on are required at 0.10.0.

### Fixed

- The hint of `Oito2FileUpload` leaves out "Accepted:" when none of the accepted types has a label or extensions to show.

## [0.9.0] - 2026-12-28

### Changed

- Released with the packages that implement the OITO2 UI specification 0.9.0; the OITO2 UI packages it depends on are required at 0.9.0.

## [0.8.1] - 2026-12-26

### Changed

- The version follows the OITO2 UI specification: the packages of OITO2 UI for Flutter go from 0.3 to 0.8.1, the specification version they implement, and the README presents the package as part of the Flutter SDK of the [OITO2 UI](https://github.com/oito2/oito2_ui) design system.
- The drop zone's highlight uses `Oito2Motion.fast`.
- `Oito2FileUpload` reads an image only to decode its thumbnail: the image cache keeps the thumbnail, and the upload no longer holds the file's bytes.

### Fixed

- The drop zone's highlight changes at once when animations are disabled.
- `oito2FileMatchesTypes` and `Oito2FileUploadController`: an extension with a dot, such as `tar.gz`, matches the end of the file name; a type group with only `uniformTypeIdentifiers` accepts files only on macOS, instead of every file everywhere. The docs say that a server receiving the files must check them again.
- `Oito2FileUpload`: the close button of the refused files uses the kit's own text.
- `Oito2DownloadTrigger`: the docs of `onSaved` and `onError` say they are also called when the trigger left the tree meanwhile.
- On the desktop, files dropped on a dialog or another zone drawn over a drop zone no longer reach the zone below too.
- On the web, a file dropped outside a drop zone no longer opens in the browser tab.
- `Oito2FileDropZone` draws the focus ring while the keyboard modality is on.
- `Oito2FileUpload`: an image with more than 64 million pixels shows the file icon instead of being decoded for its thumbnail.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2FileUpload` and `Oito2FileUploadController`: files picked with the system dialog or dropped on a zone, with accepted types, a size limit and a file count limit, the reason for each refused file, image previews and remove buttons; dropped folders can be accepted as items.
- `Oito2FileDropZone`: a dashed zone that opens the file chooser and receives files dragged from the desktop on Linux, Windows and macOS (through `desktop_drop`) and from the browser on the web, with `Oito2FileDropTargetBuilder` for other drop sources.
- `Oito2Downloads` and `Oito2DownloadTrigger`: bytes saved as a file, through a download on the web and the "Save as" dialog on Linux, Windows and macOS; the trigger builds the data on demand.
- Picking files works on every platform, iOS and Android included, where there are no drops and no saving.
