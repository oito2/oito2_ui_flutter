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

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Reports the size of its child after each layout.
class SizeReporter extends SingleChildRenderObjectWidget {
  /// Creates a size reporter.
  const SizeReporter({super.key, required this.onSize, super.child});

  /// Called with the child size after each layout, during the layout
  /// phase.
  final ValueChanged<Size> onSize;

  @override
  RenderSizeReporter createRenderObject(BuildContext context) =>
      RenderSizeReporter(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSizeReporter renderObject,
  ) => renderObject.onSize = onSize;
}

/// The render object of [SizeReporter].
class RenderSizeReporter extends RenderProxyBox {
  /// Creates the render object, reporting through [onSize].
  RenderSizeReporter(this.onSize);

  /// Called with the child size after each layout, during the layout
  /// phase.
  ValueChanged<Size> onSize;

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}

/// Returns the width of [text] laid out on one line in [style] at
/// [scaler], in [direction].
double measureTextWidth(
  String text,
  TextStyle? style, {
  required TextScaler scaler,
  TextDirection direction = TextDirection.ltr,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Returns [duration], or zero when [context] asks to disable animations.
Duration motionDuration(BuildContext context, Duration duration) =>
    (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
    ? Duration.zero
    : duration;

/// Returns [height] as a button's minimum height, offset by the theme's
/// visual density, which buttons apply on top of their minimum, so the
/// button ends up [height] tall.
double densityOffsetHeight(BuildContext context, double height) =>
    height - Theme.of(context).visualDensity.baseSizeAdjustment.dy;
