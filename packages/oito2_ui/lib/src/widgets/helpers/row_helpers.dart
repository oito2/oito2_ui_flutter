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

import '../../theme/extensions/shape_theme.dart';
import '../../tokens/colors.dart';
import '../../tokens/geometry.dart';
import 'color_helpers.dart';

/// The box of a selectable row in a list or a tree: the selected fill, the
/// keyboard focus ring drawn over the content, and the row foreground for
/// its icons and text.
class SelectableRowFrame extends StatelessWidget {
  /// Creates the frame of a row.
  const SelectableRowFrame({
    super.key,
    required this.selected,
    required this.disabled,
    required this.focused,
    required this.padding,
    this.margin,
    this.constraints,
    required this.child,
  });

  /// Whether the row is selected, which fills it.
  final bool selected;

  /// Whether the row is disabled, which fades its content.
  final bool disabled;

  /// Whether the row is the active one of a focused list, which rings it
  /// while the keyboard drives the focus.
  final bool focused;

  /// The space between the box and the content.
  final EdgeInsetsGeometry padding;

  /// The space around the box.
  final EdgeInsetsGeometry? margin;

  /// The size limits of the box.
  final BoxConstraints? constraints;

  /// The row content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = Oito2ShapeTheme.of(context).sAll;
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final foreground = disabled
        ? scheme.onSurface.withValues(alpha: Oito2Opacity.disabledContent)
        : selected
        ? scheme.onSecondaryContainer
        : scheme.onSurface;
    return Container(
      margin: margin,
      padding: padding,
      constraints: constraints,
      decoration: BoxDecoration(
        color: selected ? scheme.secondaryContainer : null,
        borderRadius: radius,
      ),
      // Drawn over the row so that it takes no room from the content.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: focused && keyboard
            ? Border.all(
                color: semanticColorsOf(context).primaryText,
                width: Oito2Sizes.focusBorderWidth,
              )
            : null,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: 16),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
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
