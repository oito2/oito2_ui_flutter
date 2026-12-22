// Copyright (C) 2026  OITO2
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart'
    show Oito2AccentColor, Oito2ColorTokens, Oito2OpacityTokens;

export 'package:oito2_ui_tokens/oito2_ui_tokens.dart' show Oito2AccentColor;

/// The neutral surface, text and border colors of the oito2 base scheme,
/// for one brightness: slate-tinted grays on white in light mode and on
/// graphite in dark mode.
///
/// Surfaces go from [surfaceContainerLowest] to [surfaceContainerHighest];
/// [onSurface] and [onSurfaceVariant] reach a 4.5:1 contrast ratio on all
/// of them, and [outline] reaches 3:1.
@immutable
class Oito2NeutralPalette {
  /// Creates a neutral palette from explicit colors.
  const Oito2NeutralPalette({
    required this.brightness,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.titleBar,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
  });

  /// The light neutral palette.
  static const light = Oito2NeutralPalette(
    brightness: Brightness.light,
    surface: Color(Oito2ColorTokens.neutralLightSurface),
    surfaceContainerLowest: Color(
      Oito2ColorTokens.neutralLightSurfaceContainerLowest,
    ),
    surfaceContainerLow: Color(
      Oito2ColorTokens.neutralLightSurfaceContainerLow,
    ),
    surfaceContainer: Color(Oito2ColorTokens.neutralLightSurfaceContainer),
    surfaceContainerHigh: Color(
      Oito2ColorTokens.neutralLightSurfaceContainerHigh,
    ),
    surfaceContainerHighest: Color(
      Oito2ColorTokens.neutralLightSurfaceContainerHighest,
    ),
    titleBar: Color(Oito2ColorTokens.neutralLightTitleBar),
    onSurface: Color(Oito2ColorTokens.neutralLightOnSurface),
    onSurfaceVariant: Color(Oito2ColorTokens.neutralLightOnSurfaceVariant),
    outline: Color(Oito2ColorTokens.neutralLightOutline),
    outlineVariant: Color(Oito2ColorTokens.neutralLightOutlineVariant),
  );

  /// The dark neutral palette.
  static const dark = Oito2NeutralPalette(
    brightness: Brightness.dark,
    surface: Color(Oito2ColorTokens.neutralDarkSurface),
    surfaceContainerLowest: Color(
      Oito2ColorTokens.neutralDarkSurfaceContainerLowest,
    ),
    surfaceContainerLow: Color(Oito2ColorTokens.neutralDarkSurfaceContainerLow),
    surfaceContainer: Color(Oito2ColorTokens.neutralDarkSurfaceContainer),
    surfaceContainerHigh: Color(
      Oito2ColorTokens.neutralDarkSurfaceContainerHigh,
    ),
    surfaceContainerHighest: Color(
      Oito2ColorTokens.neutralDarkSurfaceContainerHighest,
    ),
    titleBar: Color(Oito2ColorTokens.neutralDarkTitleBar),
    onSurface: Color(Oito2ColorTokens.neutralDarkOnSurface),
    onSurfaceVariant: Color(Oito2ColorTokens.neutralDarkOnSurfaceVariant),
    outline: Color(Oito2ColorTokens.neutralDarkOutline),
    outlineVariant: Color(Oito2ColorTokens.neutralDarkOutlineVariant),
  );

  /// Returns [light] or [dark] for [brightness].
  static Oito2NeutralPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The brightness this palette is designed for.
  final Brightness brightness;

  /// The default surface for content.
  final Color surface;

  /// The lowest-emphasis container surface.
  final Color surfaceContainerLowest;

  /// A low-emphasis container surface.
  final Color surfaceContainerLow;

  /// The default container surface.
  final Color surfaceContainer;

  /// A high-emphasis container surface.
  final Color surfaceContainerHigh;

  /// The highest-emphasis container surface.
  final Color surfaceContainerHighest;

  /// The window title bar background.
  final Color titleBar;

  /// Primary text and icons on any surface.
  final Color onSurface;

  /// Secondary text and icons on any surface.
  final Color onSurfaceVariant;

  /// Borders of interactive components, such as input fields.
  final Color outline;

  /// Decorative borders and dividers.
  final Color outlineVariant;

  /// All surfaces of this palette: [surface], the containers from
  /// [surfaceContainerLowest] to [surfaceContainerHighest], and [titleBar].
  List<Color> get surfaces => [
    surface,
    surfaceContainerLowest,
    surfaceContainerLow,
    surfaceContainer,
    surfaceContainerHigh,
    surfaceContainerHighest,
    titleBar,
  ];
}

/// The color of each named accent of [Oito2AccentColor], the enum of the
/// OITO2 UI design tokens.
///
/// [Oito2AccentColor.blue] is the brand action color and the default
/// accent, [Oito2AccentColor.cyan] the brand's secondary blue, and green,
/// orange, purple and pink the colors of the brand areas.
extension Oito2AccentColorValue on Oito2AccentColor {
  /// The color value of this accent, from [Oito2ColorTokens].
  Color get color => switch (this) {
    Oito2AccentColor.blue => const Color(Oito2ColorTokens.accentBlue),
    Oito2AccentColor.cyan => const Color(Oito2ColorTokens.accentCyan),
    Oito2AccentColor.green => const Color(Oito2ColorTokens.accentGreen),
    Oito2AccentColor.orange => const Color(Oito2ColorTokens.accentOrange),
    Oito2AccentColor.purple => const Color(Oito2ColorTokens.accentPurple),
    Oito2AccentColor.pink => const Color(Oito2ColorTokens.accentPink),
  };
}

/// Status colors for messages, badges and links, for one brightness.
///
/// The colors come from the oito2 status hues (success #18A267, warning
/// #E09A12, error #E5484D, info the brand action color #008CFF), with their
/// lightness adjusted so every color reaches a 4.5:1 contrast ratio,
/// readable as text, on all surfaces of the [Oito2NeutralPalette] with the
/// same brightness. [link] is the same color as [info].
@immutable
class Oito2StatusPalette {
  /// Creates a status palette from explicit colors.
  const Oito2StatusPalette({
    required this.brightness,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.link,
  });

  /// Status colors for light surfaces.
  static const light = Oito2StatusPalette(
    brightness: Brightness.light,
    success: Color(Oito2ColorTokens.statusLightSuccess),
    warning: Color(Oito2ColorTokens.statusLightWarning),
    error: Color(Oito2ColorTokens.statusLightError),
    info: Color(Oito2ColorTokens.statusLightInfo),
    link: Color(Oito2ColorTokens.statusLightLink),
  );

  /// Status colors for dark surfaces.
  static const dark = Oito2StatusPalette(
    brightness: Brightness.dark,
    success: Color(Oito2ColorTokens.statusDarkSuccess),
    warning: Color(Oito2ColorTokens.statusDarkWarning),
    error: Color(Oito2ColorTokens.statusDarkError),
    info: Color(Oito2ColorTokens.statusDarkInfo),
    link: Color(Oito2ColorTokens.statusDarkLink),
  );

  /// Returns [light] or [dark] for [brightness].
  static Oito2StatusPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The brightness this palette is designed for.
  final Brightness brightness;

  /// Successful or positive outcomes.
  final Color success;

  /// Warnings that need attention.
  final Color warning;

  /// Errors and destructive actions.
  final Color error;

  /// Neutral information.
  final Color info;

  /// Hyperlinks.
  final Color link;

  /// All colors of this palette.
  List<Color> get colors => [success, warning, error, info, link];
}

/// The opacities of OITO2 UI, for disabled controls, state layers, the
/// scrim and inactive windows.
abstract final class Oito2Opacity {
  /// A disabled control as a whole: 0.5.
  static const double disabled = Oito2OpacityTokens.disabled;

  /// The text and icons of a disabled control drawn on its own: 0.38.
  static const double disabledContent = Oito2OpacityTokens.disabledContent;

  /// The state layer of a hovered control: 0.08.
  static const double hover = Oito2OpacityTokens.hover;

  /// The state layer of a focused control: 0.12.
  static const double focus = Oito2OpacityTokens.focus;

  /// The state layer of a pressed control: 0.12.
  static const double pressed = Oito2OpacityTokens.pressed;

  /// The state layer of a selected item: 0.12.
  static const double selected = Oito2OpacityTokens.selected;

  /// The scrim that dims the page behind a modal surface: 0.5.
  static const double scrim = Oito2OpacityTokens.scrim;

  /// The content of the title bar of an inactive window: 0.7.
  static const double inactiveWindow = Oito2OpacityTokens.inactiveWindow;
}
