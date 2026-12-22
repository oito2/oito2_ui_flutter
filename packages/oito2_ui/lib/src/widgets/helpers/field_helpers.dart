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
import '../../theme/extensions/spacing_theme.dart';
import '../../tokens/geometry.dart';

/// An [IconButton] placed inside a text field decoration, such as a clear
/// or picker button.
///
/// On pointer platforms its tap target is shrink-wrapped to the icon box,
/// as tall as the field. When the theme pads tap targets, as on touch
/// platforms, it takes a box [Oito2Sizes.minTouchTarget] wide and as tall
/// as the field, and its padded 48-pixel tap target overflows the field
/// height without growing it, reaching into the touch margin that
/// `Oito2TouchTarget` adds around the field.
class FieldIconButton extends StatelessWidget {
  /// Creates a field icon button.
  const FieldIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  /// The icon, drawn at [Oito2Sizes.iconSize].
  final IconData icon;

  /// The tooltip and accessibility label.
  final String tooltip;

  /// Called when the button is pressed; null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final padded = padsTapTargets(context);
    final button = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        tapTargetSize: padded
            ? MaterialTapTargetSize.padded
            : MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: Oito2Sizes.iconSize),
    );
    return FieldButtonSlot(child: button);
  }
}

/// Holds a button placed inside a text field decoration, such as an
/// [IconButton] whose theme pads its tap target on touch platforms.
///
/// When the theme pads tap targets, it takes a box
/// [Oito2Sizes.minTouchTarget] wide and as tall as the field, and lets the
/// 48-pixel tap target of [child] overflow the field height without
/// growing it, reaching into the touch margin that `Oito2TouchTarget` adds
/// around the field. Otherwise it returns [child] unchanged.
class FieldButtonSlot extends StatelessWidget {
  /// Creates a field button slot around [child].
  const FieldButtonSlot({super.key, required this.child});

  /// The button.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!padsTapTargets(context)) return child;
    return SizedBox(
      width: Oito2Sizes.minTouchTarget,
      height: controlHeightOf(context),
      child: OverflowBox(maxHeight: Oito2Sizes.minTouchTarget, child: child),
    );
  }
}

/// Returns the horizontal shift that moves a text button of the closest
/// theme toward the start edge by its start padding, so its label lines
/// up with text above it while its focus ring keeps the padding.
double textButtonStartShift(BuildContext context) {
  final direction = Directionality.of(context);
  final padding =
      Theme.of(context).textButtonTheme.style?.padding
          ?.resolve(const {})
          ?.resolve(direction) ??
      EdgeInsets.zero;
  return direction == TextDirection.ltr ? -padding.left : padding.right;
}

/// Returns whether the closest theme pads tap targets to 48 pixels, as
/// `Oito2Theme` does on touch platforms.
bool padsTapTargets(BuildContext context) =>
    Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.padded;

/// Returns the height of buttons and single-line fields in the closest
/// theme: the [Oito2SpacingTheme.controlHeight], 40 pixels, or 32 inside a
/// title bar on pointer platforms.
double controlHeightOf(BuildContext context) =>
    Oito2SpacingTheme.of(context).controlHeight;

/// Returns the corner radius of a group track that holds rows of
/// controls [controlHeightOf] tall with [padding] around them: the `full`
/// radius of [Oito2ShapeTheme], capped at half the control height plus
/// [padding].
///
/// A horizontal group is then a pill, and a vertical group keeps the same
/// corners and grows as a rounded rectangle instead of an oval.
BorderRadius groupTrackRadiusOf(BuildContext context, double padding) =>
    BorderRadius.circular(
      math.min(
        Oito2ShapeTheme.of(context).full,
        controlHeightOf(context) / 2 + padding,
      ),
    );

/// Returns an input decoration with no fill, border, padding or minimum
/// size, overriding the theme, for a text field placed inside another
/// decorated box, showing [hintText] when given.
InputDecoration bareInputDecoration({String? hintText}) => InputDecoration(
  hintText: hintText,
  isCollapsed: true,
  filled: false,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
  contentPadding: EdgeInsets.zero,
  constraints: const BoxConstraints(),
);

/// Returns the value of a check box after a tap: unchecked (false)
/// becomes checked, and checked becomes mixed (null) with [tristate] or
/// unchecked otherwise; mixed becomes unchecked.
bool? nextCheckValue(bool? value, {required bool tristate}) => switch (value) {
  false => true,
  true => tristate ? null : false,
  null => false,
};

/// Activates the radio of [value] in a group showing [groupValue]: calls
/// [onChanged] with [value] to select it, or with null to clear the group
/// when it is already selected and [toggleable]. Does nothing when it is
/// already selected and not [toggleable].
void activateRadio<T>(
  T value,
  T? groupValue,
  ValueChanged<T?> onChanged, {
  bool toggleable = false,
}) {
  if (value != groupValue) {
    onChanged(value);
  } else if (toggleable) {
    onChanged(null);
  }
}
