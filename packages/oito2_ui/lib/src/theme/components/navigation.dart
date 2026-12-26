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
import '../../tokens/geometry.dart';
import '../../tokens/typography.dart';
import '../selection_colors.dart';
import 'component_context.dart';

/// Returns the theme of app bars: the title bar tone without elevation or
/// scroll tint. On pointer platforms they are [Oito2Sizes.titleBarHeight]
/// tall with a bottom border, and native Linux centers the title as GNOME
/// does.
AppBarThemeData buildAppBarTheme(ComponentThemeContext c) {
  final isPointer = !c.isTouch;
  return AppBarThemeData(
    backgroundColor: c.chrome.titleBar,
    foregroundColor: c.scheme.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: const Color(0x00000000),
    toolbarHeight: isPointer ? Oito2Sizes.titleBarHeight : null,
    centerTitle: c.platform.isDesktopNative && c.platform.isLinux ? true : null,
    titleTextStyle: c.textTheme.titleMedium,
    iconTheme: IconThemeData(color: c.scheme.onSurface, size: c.iconSize),
    actionsIconTheme: IconThemeData(
      color: c.scheme.onSurface,
      size: c.iconSize,
    ),
    shape: isPointer
        ? Border(bottom: BorderSide(color: c.scheme.outlineVariant))
        : null,
  );
}

/// Returns the theme of tab bars: the text-safe primary tone for the
/// selected label and the label-wide indicator.
TabBarThemeData buildTabBarTheme(ComponentThemeContext c) {
  return TabBarThemeData(
    labelColor: c.indicator,
    unselectedLabelColor: c.scheme.onSurfaceVariant,
    indicatorColor: c.indicator,
    dividerColor: c.scheme.outlineVariant,
    labelStyle: c.textTheme.labelLarge,
    unselectedLabelStyle: c.textTheme.labelLarge,
    indicatorSize: TabBarIndicatorSize.label,
  );
}

/// Returns the theme of navigation rails: the sidebar tone with the
/// selection of the chrome colors as the indicator and its readable color
/// for the selected icon.
NavigationRailThemeData buildNavigationRailTheme(ComponentThemeContext c) {
  return NavigationRailThemeData(
    backgroundColor: c.chrome.sidebar,
    indicatorColor: c.chrome.selection,
    selectedIconTheme: IconThemeData(
      color: c.chrome.onSelection,
      size: c.navigationIconSize,
    ),
    unselectedIconTheme: IconThemeData(
      color: c.scheme.onSurfaceVariant,
      size: c.navigationIconSize,
    ),
    selectedLabelTextStyle: c.textTheme.labelMedium?.copyWith(
      color: c.scheme.onSurface,
      fontWeight: Oito2Typography.emphasisWeight,
    ),
    unselectedLabelTextStyle: c.textTheme.labelMedium?.copyWith(
      color: c.scheme.onSurfaceVariant,
    ),
  );
}

/// Returns the theme of navigation bars: the sidebar tone with the
/// selection of the chrome colors as the indicator and its readable color
/// for the selected icon, the emphasis weight for the selected label, the
/// focus layer for the keyboard focus, 64 pixels tall on pointer
/// platforms.
NavigationBarThemeData buildNavigationBarTheme(ComponentThemeContext c) {
  return NavigationBarThemeData(
    backgroundColor: c.chrome.sidebar,
    surfaceTintColor: const Color(0x00000000),
    elevation: 0,
    height: c.isTouch ? null : 64,
    indicatorColor: c.chrome.selection,
    // The focus layer over the indicator, which shows only while the
    // focus highlight follows the keyboard: the focused selection.
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? ComponentThemeContext.fade(c.indicator, Oito2Opacity.focus)
          : null,
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: c.navigationIconSize,
        color: states.contains(WidgetState.selected)
            ? c.chrome.onSelection
            : c.scheme.onSurfaceVariant,
      ),
    ),
    // The selected label, under the indicator, takes the emphasis weight.
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      final selected = states.contains(WidgetState.selected);
      return c.textTheme.labelMedium?.copyWith(
        color: selected ? c.scheme.onSurface : c.scheme.onSurfaceVariant,
        fontWeight: selected ? Oito2Typography.emphasisWeight : null,
      );
    }),
  );
}

/// Returns the theme of navigation drawers: the chrome dialog tone, the
/// selection colors over it for the indicator and the selected label and
/// icon, with the label in the emphasis weight, and 40-pixel tiles on
/// pointer platforms.
NavigationDrawerThemeData buildNavigationDrawerTheme(ComponentThemeContext c) {
  final selection = Oito2SelectionColors.over(
    c.chrome.dialog,
    primaryText: c.indicator,
    highContrast: c.colors.highContrast,
  );
  return NavigationDrawerThemeData(
    backgroundColor: c.chrome.dialog,
    surfaceTintColor: const Color(0x00000000),
    indicatorColor: selection.selection,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? c.textTheme.labelLarge?.copyWith(
              color: selection.onSelection,
              fontWeight: Oito2Typography.emphasisWeight,
            )
          : c.textTheme.labelLarge?.copyWith(color: c.scheme.onSurfaceVariant),
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: c.navigationIconSize,
        color: states.contains(WidgetState.selected)
            ? selection.onSelection
            : c.scheme.onSurfaceVariant,
      ),
    ),
    indicatorShape: RoundedRectangleBorder(borderRadius: c.shape.sAll),
    tileHeight: c.isTouch ? null : Oito2Sizes.buttonHeight,
  );
}

/// Returns the theme of list tiles: the `s` radius of the shape theme,
/// compact padding on pointer platforms and, when selected, a fill of the
/// text-safe primary tone at [Oito2Opacity.selected], the base of the
/// selection of sidebars and navigation, with that tone adjusted to reach
/// the text contrast target against the fill over every surface of the
/// theme.
ListTileThemeData buildListTileTheme(ComponentThemeContext c) {
  final selectedTileColor = ComponentThemeContext.fade(
    c.indicator,
    Oito2Opacity.selected,
  );
  final selectedColor = Oito2Contrast.ensure(c.indicator, [
    for (final surface in c.colors.surfaces)
      Color.alphaBlend(selectedTileColor, surface),
  ], c.colors.highContrast ? Oito2Contrast.textAAA : Oito2Contrast.textAA);
  return ListTileThemeData(
    shape: RoundedRectangleBorder(borderRadius: c.shape.sAll),
    contentPadding: EdgeInsets.symmetric(
      horizontal: c.isTouch ? c.spacing.lg : c.spacing.md,
    ),
    iconColor: c.scheme.onSurfaceVariant,
    textColor: c.scheme.onSurface,
    selectedColor: selectedColor,
    selectedTileColor: selectedTileColor,
    titleTextStyle: c.textTheme.bodyLarge,
    subtitleTextStyle: c.textTheme.bodyMedium?.copyWith(
      color: c.scheme.onSurfaceVariant,
    ),
    visualDensity: c.platform.visualDensity,
    minVerticalPadding: c.isTouch ? null : c.spacing.xs,
  );
}

/// Returns the theme of expansion tiles: no borders when expanded or
/// collapsed and the text-safe primary tone for the expanded icon.
ExpansionTileThemeData buildExpansionTileTheme(ComponentThemeContext c) {
  return ExpansionTileThemeData(
    shape: const Border(),
    collapsedShape: const Border(),
    iconColor: c.indicator,
    collapsedIconColor: c.scheme.onSurfaceVariant,
    textColor: c.scheme.onSurface,
    collapsedTextColor: c.scheme.onSurface,
  );
}

/// Returns the theme of scrollbars: thin, rounded and semi-transparent
/// `onSurface` thumbs that widen and darken on hover; they can be dragged
/// on pointer platforms only.
ScrollbarThemeData buildScrollbarTheme(ComponentThemeContext c) {
  return ScrollbarThemeData(
    thickness: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.hovered) ? 10 : 6,
    ),
    radius: Radius.circular(c.shape.xs),
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => ComponentThemeContext.fade(
        c.scheme.onSurface,
        states.contains(WidgetState.dragged)
            ? 0.6
            : states.contains(WidgetState.hovered)
            ? 0.45
            : 0.3,
      ),
    ),
    interactive: !c.isTouch,
  );
}
