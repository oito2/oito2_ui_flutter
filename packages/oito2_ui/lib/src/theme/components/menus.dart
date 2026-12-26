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

import '../../foundation/focus_visibility.dart';
import '../../tokens/colors.dart';
import '../../tokens/geometry.dart';
import 'component_context.dart';

/// Returns the surface shared by menus and dropdown lists: the container
/// surface with a thin `outlineVariant` border, the `xs` radius of the
/// shape theme, a small shadow, no surface tint and the items inset by
/// `spacing.xs`.
MenuStyle buildMenuStyle(ComponentThemeContext c) {
  return MenuStyle(
    backgroundColor: WidgetStatePropertyAll(c.scheme.surfaceContainer),
    surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
    elevation: const WidgetStatePropertyAll(4),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: c.shape.xsAll,
        side: BorderSide(color: c.scheme.outlineVariant),
      ),
    ),
    // The items sit `xs` away from every edge, so their hover, focus
    // and selection backgrounds never touch the menu border.
    padding: WidgetStatePropertyAll(EdgeInsets.all(c.spacing.xs)),
  );
}

/// Returns the theme of menus opened from a `MenuAnchor`, drawn with
/// [style].
MenuThemeData buildMenuTheme(MenuStyle style) => MenuThemeData(style: style);

/// Returns the theme of menu bars: the title bar tone, square and flat.
MenuBarThemeData buildMenuBarTheme(ComponentThemeContext c) {
  return MenuBarThemeData(
    style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(c.chrome.titleBar),
      surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
      elevation: const WidgetStatePropertyAll(0),
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
    ),
  );
}

/// Returns the theme of menu items: at least the control height,
/// offsetting the visual density the item applies on top of it, the `s`
/// radius and the medium body text. Hover shows the hover overlay; the
/// keyboard focus shows the focus layer, the primary text color at
/// [Oito2Opacity.focus], and, at the high contrast level, the focus ring
/// inside the item, so the menu's edge doesn't cut it. Menus move the
/// focus to the hovered item, so the focus shows only while the keyboard
/// modality of [Oito2FocusVisibility] is on. A checked item shows a
/// check or radio mark, never a selection background.
MenuButtonThemeData buildMenuButtonTheme(ComponentThemeContext c) {
  final density = c.platform.visualDensity.baseSizeAdjustment;
  return MenuButtonThemeData(
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(64, c.controlHeight - density.dy),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: c.spacing.md),
      ),
      iconSize: WidgetStatePropertyAll(c.iconSize),
      textStyle: WidgetStatePropertyAll(c.textTheme.bodyMedium),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: c.shape.sAll),
      ),
      // The focus layer, which the item shows only while the focus
      // highlight follows the keyboard; other states keep the default
      // overlays.
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? ComponentThemeContext.fade(c.indicator, Oito2Opacity.focus)
            : null,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) =>
            Oito2FocusVisibility.isOn &&
                states.contains(WidgetState.focused) &&
                c.colors.highContrast
            ? BorderSide(color: c.indicator, width: Oito2Sizes.focusBorderWidth)
            : BorderSide.none,
      ),
      visualDensity: c.platform.visualDensity,
      mouseCursor: WidgetStateMouseCursor.clickable,
    ),
  );
}

/// Returns the theme of popup menus: the same surface as
/// [buildMenuStyle].
PopupMenuThemeData buildPopupMenuTheme(ComponentThemeContext c) {
  return PopupMenuThemeData(
    color: c.scheme.surfaceContainer,
    surfaceTintColor: const Color(0x00000000),
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: c.shape.xsAll,
      side: BorderSide(color: c.scheme.outlineVariant),
    ),
    textStyle: c.textTheme.bodyMedium,
    menuPadding: EdgeInsets.symmetric(vertical: c.spacing.xs),
    mouseCursor: WidgetStateMouseCursor.clickable,
  );
}
