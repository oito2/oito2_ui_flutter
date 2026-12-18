# About

oito2_ui is OITO2 UI for Flutter: the Flutter SDK of [OITO2 UI](https://github.com/oito2/oito2_ui), the design system of the oito2 apps. It gives them one look and feel for Linux, Windows, macOS, iOS, Android and the web, built on Material 3.

## Specification

OITO2 UI defines the design tokens, the texts and the behavior every SDK follows, in its [specification](https://github.com/oito2/oito2_ui/tree/main/spec). These packages implement specification 0.5: the colors, measures, type scale, motion and texts come from the `oito2_ui_tokens` package that the design system generates, and the packages pass every case of the specification's conformance vectors. Until 1.0.0 the minor version of the packages is the minor version of the specification.

## Principles

- **Desktop first, touch ready.** Density, control sizes and tap targets follow the platform: 40-pixel controls everywhere, with 48-pixel tap targets on touch screens and compact 32-pixel items in the title bar with a pointer.
- **Accessible by default.** Text and controls reach the WCAG 2.2 AA contrast ratios on every scheme; components support the keyboard, report their state to assistive technologies and skip their animations when the system asks.
- **Material underneath.** The theme styles the Material widgets too, so an app can mix them with oito2 components.
- **Native window chrome.** Title bars and window controls follow GNOME, KDE, Xfce, COSMIC, Windows and macOS.

## Inspiration

The component catalogue follows the yaru.dart widgets of Ubuntu and the Ark UI headless components; the documentation is organized after the Ark UI documentation.

## License

oito2_ui is free software under the GNU General Public License, version 3 or later. The Inter and JetBrains Mono fonts it bundles are under the SIL Open Font License.

## Source

The source code, the issue tracker and the releases are on [GitHub](https://github.com/oito2/oito2_ui_flutter).
