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

import 'package:oito2_ui_tokens/oito2_ui_tokens.dart'
    show Oito2LayoutTokens, Oito2SizeTokens, Oito2SpacingTokens;

/// How round the corners of components are, in the three levels of the
/// COSMIC desktop.
enum Oito2Roundness {
  /// Round corners and pill-shaped buttons, the default.
  round,

  /// Slightly round corners: small elements keep 2, everything else 8.
  slightlyRound,

  /// Square corners, softened to 2.
  square,
}

/// How much space components leave around and between their parts, in the
/// three densities of the COSMIC desktop.
///
/// The density changes spacing only, never radii, font sizes or control
/// heights.
enum Oito2Density {
  /// Less space: each step of the scale drops by about one step.
  compact,

  /// The default spacing.
  standard,

  /// More space: each step of the scale rises by about one step.
  spacious,
}

/// Spacing tokens on a 4-point scale, for padding, gaps and margins.
///
/// These are the values of the standard density and never change. The
/// components take their inner spacing from `Oito2SpacingTheme`, which has
/// the same names and follows the density of the theme; use it where the
/// spacing should follow the density too.
abstract final class Oito2Spacing {
  /// Extra-extra-small spacing: 2.
  static const double xxs = Oito2SpacingTokens.xxs;

  /// Extra-small spacing: 4.
  static const double xs = Oito2SpacingTokens.xs;

  /// Small spacing: 8.
  static const double sm = Oito2SpacingTokens.sm;

  /// Medium spacing: 12.
  static const double md = Oito2SpacingTokens.md;

  /// Large spacing: 16.
  static const double lg = Oito2SpacingTokens.lg;

  /// 20, the default padding around page content.
  static const double page = Oito2SpacingTokens.page;

  /// Extra-large spacing: 24.
  static const double xl = Oito2SpacingTokens.xl;

  /// Extra-extra-large spacing: 32.
  static const double xxl = Oito2SpacingTokens.xxl;

  /// The largest spacing: 48.
  static const double xxxl = Oito2SpacingTokens.xxxl;
}

/// Size tokens for controls and chrome.
abstract final class Oito2Sizes {
  /// Height of buttons and single-line input fields on pointer platforms:
  /// 40, the same as on touch platforms. The items inside a title bar keep
  /// the compact [titleBarItemHeight].
  static const double buttonHeight = Oito2SizeTokens.buttonHeight;

  /// Height of buttons and single-line input fields on touch platforms:
  /// 40, with the tap target padded to [minTouchTarget].
  static const double touchButtonHeight = Oito2SizeTokens.touchButtonHeight;

  /// Height of the window title bar: 40.
  static const double titleBarHeight = Oito2SizeTokens.titleBarHeight;

  /// Height of the buttons, fields and other items placed inside the
  /// title bar on pointer platforms: 32.
  static const double titleBarItemHeight = Oito2SizeTokens.titleBarItemHeight;

  /// Height of the status bar at the bottom of a window: 26.
  static const double statusBarHeight = Oito2SizeTokens.statusBarHeight;

  /// Default icon size, for icons inside controls on pointer platforms:
  /// 16.
  static const double iconSize = Oito2SizeTokens.iconSize;

  /// Large icon size, for icons inside controls on touch platforms and for
  /// navigation on pointer platforms: 20.
  static const double iconSizeLarge = Oito2SizeTokens.iconSizeLarge;

  /// Thickness of linear progress bars, Material and oito2 alike: 6.
  static const double progressHeight = Oito2SizeTokens.progressHeight;

  /// Width of the focus border around a focused control: 2.
  static const double focusBorderWidth = Oito2SizeTokens.focusBorderWidth;

  /// Size of a round window control button: 24.
  static const double windowControlSize = Oito2SizeTokens.windowControlSize;

  /// Width of a Windows-style rectangular window control button: 46.
  static const double windowsWindowControlWidth =
      Oito2SizeTokens.windowsWindowControlWidth;

  /// Minimum target size for pointer input, from WCAG 2.2 criterion 2.5.8:
  /// 24.
  static const double minPointerTarget = Oito2SizeTokens.minPointerTarget;

  /// Minimum target size for touch input, from the Material guidelines: 48.
  static const double minTouchTarget = Oito2SizeTokens.minTouchTarget;

  /// Icon size of navigation items on touch platforms: 24.
  static const double iconSizeTouch = Oito2SizeTokens.iconSizeTouch;
}

/// The widths and breakpoints of the OITO2 UI layouts.
abstract final class Oito2Layout {
  /// Width of a navigation rail with icons only: 64.
  static const double railWidth = Oito2LayoutTokens.railWidth;

  /// Width of a navigation rail with labels below the icons: 88.
  static const double railWidthLabelled = Oito2LayoutTokens.railWidthLabelled;

  /// Width of an extended navigation rail, with labels beside the icons:
  /// 240.
  static const double railWidthExpanded = Oito2LayoutTokens.railWidthExpanded;

  /// Width of a sidebar: 220.
  static const double sidebarWidth = Oito2LayoutTokens.sidebarWidth;

  /// Width of a collapsed sidebar, with icons only: 56.
  static const double sidebarWidthCollapsed =
      Oito2LayoutTokens.sidebarWidthCollapsed;

  /// Height of a sidebar item on pointer platforms: 36. On touch platforms
  /// it is [Oito2Sizes.minTouchTarget].
  static const double sidebarItemHeight = Oito2LayoutTokens.sidebarItemHeight;

  /// Width below which a master-detail page shows one pane at a time:
  /// 620.
  static const double masterDetailBreakpoint =
      Oito2LayoutTokens.masterDetailBreakpoint;

  /// Initial width of the master pane: 280.
  static const double masterPaneSize = Oito2LayoutTokens.masterPaneSize;

  /// Smallest width of a resizable pane: 180.
  static const double minPaneSize = Oito2LayoutTokens.minPaneSize;

  /// Smallest width left to the page beside a pane: 320.
  static const double minPageSize = Oito2LayoutTokens.minPageSize;

  /// How far an arrow key moves a pane divider: 16.
  static const double paneResizeStep = Oito2LayoutTokens.paneResizeStep;

  /// How far an arrow key moves the edge of a table column: 8.
  static const double columnResizeStep = Oito2LayoutTokens.columnResizeStep;

  /// Width below which a window is compact: 600.
  static const double compactBreakpoint = Oito2LayoutTokens.compactBreakpoint;

  /// Window width below which the sidebar is a drawer over the content:
  /// 620.
  static const double drawerBreakpoint = Oito2LayoutTokens.drawerBreakpoint;

  /// Width of the sidebar in a drawer: 280.
  static const double drawerWidth = Oito2LayoutTokens.drawerWidth;

  /// Width below which a pagination shows a page counter instead of page
  /// buttons: 420.
  static const double paginationCompactWidth =
      Oito2LayoutTokens.paginationCompactWidth;

  /// Width below which a property list shows each label above its value:
  /// 360.
  static const double propertyListStackedWidth =
      Oito2LayoutTokens.propertyListStackedWidth;

  /// Smallest width of the command search field, which is an icon button
  /// with less room: 160.
  static const double commandSearchMinWidth =
      Oito2LayoutTokens.commandSearchMinWidth;

  /// Largest width of the command search field: 420.
  static const double commandSearchMaxWidth =
      Oito2LayoutTokens.commandSearchMaxWidth;

  /// Width below which an account switcher shows only the avatar: 160.
  static const double accountSwitcherCompactWidth =
      Oito2LayoutTokens.accountSwitcherCompactWidth;

  /// Default width of a side sheet: 360.
  static const double sheetWidth = Oito2LayoutTokens.sheetWidth;

  /// Largest width of a bottom sheet: 640.
  static const double sheetMaxWidth = Oito2LayoutTokens.sheetMaxWidth;

  /// Smallest width of the page left beside a side sheet: 48.
  static const double sheetMinMargin = Oito2LayoutTokens.sheetMinMargin;

  /// Default largest width of a popover: 360.
  static const double popoverMaxWidth = Oito2LayoutTokens.popoverMaxWidth;

  /// Default largest width of a hover card: 320.
  static const double hoverCardMaxWidth = Oito2LayoutTokens.hoverCardMaxWidth;

  /// Largest width of the card of a guided tour: 320.
  static const double tourCardMaxWidth = Oito2LayoutTokens.tourCardMaxWidth;

  /// Default largest width of a toast: 420.
  static const double toastMaxWidth = Oito2LayoutTokens.toastMaxWidth;

  /// Largest width of the command palette: 560.
  static const double commandPaletteMaxWidth =
      Oito2LayoutTokens.commandPaletteMaxWidth;

  /// Largest width of the shortcuts help dialog: 760.
  static const double shortcutsHelpMaxWidth =
      Oito2LayoutTokens.shortcutsHelpMaxWidth;

  /// Largest width of the content of a status page: 480.
  static const double statusPageMaxWidth = Oito2LayoutTokens.statusPageMaxWidth;
}
