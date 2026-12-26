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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../foundation/focus_visibility.dart';
import '../../theme/extensions/shape_theme.dart';
import '../../theme/selection_colors.dart';
import '../../tokens/colors.dart';
import '../../tokens/geometry.dart';
import '../../tokens/typography.dart';
import 'color_helpers.dart';

/// The box of a selectable row in a list or a tree: the selection and
/// focus fill, the focus ring of the high contrast level drawn over the
/// content, and the row foreground for its icons and text.
///
/// While the keyboard modality of [Oito2FocusVisibility] is on, the
/// active row shows the focus layer: [Oito2SelectionColors.selection], or
/// [Oito2SelectionColors.focusedSelection] when it is also selected. At
/// the high contrast level it also draws the focus ring. A selected row
/// sets its label in [Oito2Typography.emphasisWeight].
class SelectableRowFrame extends StatelessWidget {
  /// Creates the frame of a row.
  const SelectableRowFrame({
    super.key,
    required this.selected,
    required this.disabled,
    required this.focused,
    required this.padding,
    this.colors,
    this.margin,
    this.constraints,
    required this.child,
  });

  /// Whether the row is selected, which fills it.
  final bool selected;

  /// Whether the row is disabled, which fades its content.
  final bool disabled;

  /// Whether the row is the active one of a focused list, which shows the
  /// focus while the keyboard modality is on.
  final bool focused;

  /// The space between the box and the content.
  final EdgeInsetsGeometry padding;

  /// The selection colors over the background of the list; null takes
  /// them over the background behind the row.
  final Oito2SelectionColors? colors;

  /// The space around the box.
  final EdgeInsetsGeometry? margin;

  /// The size limits of the box.
  final BoxConstraints? constraints;

  /// The row content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Every row keeps the same structure, so a row that becomes the active
    // one during a drag keeps its state; a change of modality rebuilds the
    // rows, not the list around them.
    return Oito2FocusVisibilityBuilder(
      builder: (context, keyboard, _) =>
          _frame(context, focusShown: keyboard && focused),
    );
  }

  /// Builds the row box, showing the focus when [focusShown].
  Widget _frame(BuildContext context, {required bool focusShown}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = Oito2ShapeTheme.of(context).sAll;
    final colors =
        this.colors ?? selectionColorsOf(context, backgroundColorOf(context));
    final ring = focusShown && highContrastOf(context);
    final foreground = disabled
        ? scheme.onSurface.withValues(alpha: Oito2Opacity.disabledContent)
        : colors.foreground(
            selected: selected,
            focused: focusShown,
            otherwise: scheme.onSurface,
          );
    return Container(
      margin: margin,
      padding: padding,
      constraints: constraints,
      decoration: BoxDecoration(
        color: colors.fill(selected: selected, focused: focusShown),
        borderRadius: radius,
      ),
      // Drawn over the row so that it takes no room from the content.
      foregroundDecoration: ring
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: semanticColorsOf(context).primaryText,
                width: Oito2Sizes.focusBorderWidth,
              ),
            )
          : null,
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: 16),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.bodyMedium?.copyWith(
            color: foreground,
            fontWeight: selected ? Oito2Typography.emphasisWeight : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Scrolls [scroll] the least that shows the row from [top] to [top] plus
/// [extent] whole, with [padding] around it; does nothing without clients.
void revealFixedExtentRow(
  ScrollController scroll, {
  required double top,
  required double extent,
  required double padding,
}) {
  if (!scroll.hasClients) return;
  final bottom = top + extent;
  final position = scroll.position;
  if (top - padding < position.pixels) {
    scroll.jumpTo(math.max(0.0, top - padding));
  } else if (bottom + padding > position.pixels + position.viewportDimension) {
    scroll.jumpTo(
      math.min(
        position.maxScrollExtent,
        bottom + padding - position.viewportDimension,
      ),
    );
  }
}

/// The selectable pill of a navigation item, such as a sidebar entry or a
/// navigation rail destination: [Oito2SelectionColors.selection] when
/// selected, [Oito2SelectionColors.focusedSelection] when selected and
/// focused while the keyboard modality of [Oito2FocusVisibility] is on,
/// and the focus ring while focused with the modality on.
///
/// [builder] builds the content from the foreground of the selected item,
/// or null when the item is not selected.
class NavigationPill extends StatefulWidget {
  /// Creates a navigation pill.
  const NavigationPill({
    super.key,
    required this.selected,
    required this.colors,
    required this.borderRadius,
    required this.onTap,
    required this.builder,
    this.width,
    this.height,
  });

  /// Whether the item is selected.
  final bool selected;

  /// The selection colors over the background of the navigation.
  final Oito2SelectionColors colors;

  /// The corners of the pill and of its focus ring.
  final BorderRadius borderRadius;

  /// Called when the item is activated.
  final VoidCallback? onTap;

  /// Builds the content from the selected foreground, null when the item
  /// is not selected.
  final Widget Function(BuildContext context, Color? foreground) builder;

  /// The width of the pill; null sizes it to the content.
  final double? width;

  /// The height of the pill; null sizes it to the content.
  final double? height;

  @override
  State<NavigationPill> createState() => _NavigationPillState();
}

class _NavigationPillState extends State<NavigationPill> {
  final Oito2FocusVisibility _visibility = Oito2FocusVisibility.instance;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _visibility.addListener(_onModality);
  }

  @override
  void dispose() {
    _visibility.removeListener(_onModality);
    super.dispose();
  }

  /// Rebuilds a focused pill when the keyboard modality changes.
  void _onModality() {
    if (_focused) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focusShown = _focused && _visibility.value;
    final colors = widget.colors;
    final selected = widget.selected;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        border: focusShown
            ? Border.all(
                color: semanticColorsOf(context).primaryText,
                width: Oito2Sizes.focusBorderWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: Material(
        color: selected
            ? colors.fill(selected: true, focused: focusShown)
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: widget.borderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: WidgetStateMouseCursor.clickable,
          onTap: widget.onTap,
          focusColor: Colors.transparent,
          onFocusChange: (value) => setState(() => _focused = value),
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: widget.builder(
              context,
              selected
                  ? colors.foreground(
                      selected: true,
                      focused: focusShown,
                      otherwise: colors.onSelection,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
