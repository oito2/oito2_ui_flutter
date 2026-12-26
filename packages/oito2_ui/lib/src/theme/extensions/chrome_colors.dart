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

import '../../foundation/contrast.dart';
import '../../tokens/colors.dart';
import '../selection_colors.dart';
import 'semantic_colors.dart';

/// Colors of the structural window chrome: the page background, a narrow
/// sidebar column, a wider mainbar panel, the title bar, modal surfaces,
/// the selected item of sidebars and navigation, and the outline of
/// islands.
///
/// [Oito2ChromeColors.fromColorScheme] takes them from the Material 3
/// surface container roles, so the same rule holds in every scheme.
@immutable
class Oito2ChromeColors extends ThemeExtension<Oito2ChromeColors> {
  /// Creates chrome colors from explicit values.
  const Oito2ChromeColors({
    required this.background,
    required this.sidebar,
    required this.mainbar,
    required this.titleBar,
    required this.dialog,
    required this.selection,
    required this.onSelection,
    required this.islandOutline,
    this.highContrast = false,
  });

  /// Takes the chrome colors from the surface roles of [colorScheme],
  /// using [background] as the page background.
  ///
  /// - The mainbar is `surfaceContainerHighest`, moved in lightness when
  ///   needed until it reaches [minimumStep] contrast against the page
  ///   background.
  /// - The sidebar is `surfaceContainer`, moved in lightness when needed
  ///   until it reaches [minimumStep] contrast against both the page
  ///   background and the mainbar, so the three stay apart even when a
  ///   scheme's background sits inside its container range.
  /// - The title bar is [titleBar] when given, otherwise
  ///   `surfaceContainer`.
  /// - Dialogs, sheets and drawers use `surface` in a light scheme and
  ///   `surfaceContainerHigh` in a dark one, where a raised surface reads
  ///   lighter.
  /// - The [selection] is [primaryText] (the primary color when null) at
  ///   [Oito2Opacity.selected] over the [frame], quantized to 8 bits, as
  ///   [selectionOver] returns, and [onSelection] is [primaryText] raised
  ///   to the text contrast target against it: 4.5:1, or 7:1 with
  ///   [highContrast].
  /// - The [islandOutline] is the scheme's `outline` with [highContrast],
  ///   and the [island] color otherwise, so the outline only shows at the
  ///   high contrast level.
  ///
  /// Use it while building a theme, before a [ThemeData] exists.
  factory Oito2ChromeColors.fromColorScheme(
    ColorScheme colorScheme, {
    required Color background,
    Color? titleBar,
    Color? primaryText,
    bool highContrast = false,
  }) {
    final mainbar = Oito2Contrast.ensure(colorScheme.surfaceContainerHighest, [
      background,
    ], minimumStep);
    final sidebar = Oito2Contrast.ensure(colorScheme.surfaceContainer, [
      background,
      mainbar,
    ], minimumStep);
    final frameIsMainbar = _isDarker(mainbar, background);
    final frame = frameIsMainbar ? mainbar : background;
    final island = frameIsMainbar ? background : mainbar;
    final picked = Oito2SelectionColors.over(
      frame,
      primaryText: primaryText ?? colorScheme.primary,
      highContrast: highContrast,
    );
    return Oito2ChromeColors(
      background: background,
      sidebar: sidebar,
      mainbar: mainbar,
      titleBar: titleBar ?? colorScheme.surfaceContainer,
      dialog: colorScheme.brightness == Brightness.dark
          ? colorScheme.surfaceContainerHigh
          : colorScheme.surface,
      selection: picked.selection,
      onSelection: picked.onSelection,
      islandOutline: highContrast ? colorScheme.outline : island,
      highContrast: highContrast,
    );
  }

  /// Takes the chrome colors from [theme], using its
  /// `scaffoldBackgroundColor` as the page background and the primary text
  /// color of its [Oito2SemanticColors], when it has them, for the
  /// selection.
  factory Oito2ChromeColors.fromTheme(ThemeData theme, {Color? titleBar}) {
    Oito2ChromeColors build() => Oito2ChromeColors.fromColorScheme(
      theme.colorScheme,
      background: theme.scaffoldBackgroundColor,
      titleBar: titleBar,
      primaryText: theme.extension<Oito2SemanticColors>()?.primaryText,
    );
    // A theme is immutable, so its colors are computed once per theme.
    return titleBar == null ? (_fromThemeCache[theme] ??= build()) : build();
  }

  /// The colors [Oito2ChromeColors.fromTheme] computed for each theme
  /// without a title bar color.
  static final Expando<Oito2ChromeColors> _fromThemeCache = Expando();

  /// Returns the background of a selected item over [background]:
  /// [primaryText] at [Oito2Opacity.selected] over it, quantized to 8
  /// bits.
  static Color selectionOver(Color primaryText, Color background) =>
      Oito2SelectionColors.over(background, primaryText: primaryText).selection;

  /// The minimum contrast ratio between adjacent chrome surfaces: the
  /// page background, the sidebar and the mainbar.
  static const double minimumStep = 1.04;

  /// Returns the chrome colors of the closest [Theme], or null when the
  /// theme has none.
  static Oito2ChromeColors? maybeOf(BuildContext context) =>
      Theme.of(context).extension<Oito2ChromeColors>();

  /// The page background.
  final Color background;

  /// A narrow sidebar column, such as an icon rail.
  final Color sidebar;

  /// A wider mainbar panel, such as a file list or a master list.
  final Color mainbar;

  /// The window title bar.
  final Color titleBar;

  /// Dialogs, bottom sheets and drawers.
  final Color dialog;

  /// The background of the selected item of a sidebar, a navigation bar
  /// or a navigation rail.
  final Color selection;

  /// The text and icon color of the selected item, readable on
  /// [selection].
  final Color onSelection;

  /// The 1-pixel outline of an island against the [frame]: visible at the
  /// high contrast level, and the [island] color otherwise.
  final Color islandOutline;

  /// Whether the scheme is at the high contrast level, which raises the
  /// text target of the selection colors to 7:1 and makes collection
  /// items draw the focus ring.
  final bool highContrast;

  /// The frame of an oito2 layout, around its islands: the full-width
  /// bar and the sidebar. It is the darker of [background] and [mainbar],
  /// which keep the widest step of the chrome surfaces apart, so the frame
  /// is gray around light islands in a light scheme and darker than the
  /// islands in a dark one.
  Color get frame => _isDarker(mainbar, background) ? mainbar : background;

  /// The islands of an oito2 layout, the content cards over the [frame]:
  /// the lighter of [background] and [mainbar].
  Color get island => _isDarker(mainbar, background) ? background : mainbar;

  /// Whether [a] is darker than [b].
  static bool _isDarker(Color a, Color b) =>
      a.computeLuminance() < b.computeLuminance();

  @override
  Oito2ChromeColors copyWith({
    Color? background,
    Color? sidebar,
    Color? mainbar,
    Color? titleBar,
    Color? dialog,
    Color? selection,
    Color? onSelection,
    Color? islandOutline,
    bool? highContrast,
  }) {
    return Oito2ChromeColors(
      background: background ?? this.background,
      sidebar: sidebar ?? this.sidebar,
      mainbar: mainbar ?? this.mainbar,
      titleBar: titleBar ?? this.titleBar,
      dialog: dialog ?? this.dialog,
      selection: selection ?? this.selection,
      onSelection: onSelection ?? this.onSelection,
      islandOutline: islandOutline ?? this.islandOutline,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  Oito2ChromeColors lerp(Oito2ChromeColors? other, double t) {
    if (other == null) return this;
    return Oito2ChromeColors(
      background: Color.lerp(background, other.background, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      mainbar: Color.lerp(mainbar, other.mainbar, t)!,
      titleBar: Color.lerp(titleBar, other.titleBar, t)!,
      dialog: Color.lerp(dialog, other.dialog, t)!,
      selection: Color.lerp(selection, other.selection, t)!,
      onSelection: Color.lerp(onSelection, other.onSelection, t)!,
      islandOutline: Color.lerp(islandOutline, other.islandOutline, t)!,
      highContrast: t < 0.5 ? highContrast : other.highContrast,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2ChromeColors &&
      other.background == background &&
      other.sidebar == sidebar &&
      other.mainbar == mainbar &&
      other.titleBar == titleBar &&
      other.dialog == dialog &&
      other.selection == selection &&
      other.onSelection == onSelection &&
      other.islandOutline == islandOutline &&
      other.highContrast == highContrast;

  @override
  int get hashCode => Object.hash(
    background,
    sidebar,
    mainbar,
    titleBar,
    dialog,
    selection,
    onSelection,
    islandOutline,
    highContrast,
  );
}
