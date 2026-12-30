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

/// The side of its anchor where a popover opens.
///
/// [start] and [end] follow the text direction. The popover moves to the
/// opposite side when the preferred one has too little room.
enum Oito2PopoverPlacement {
  /// Above the anchor.
  top,

  /// Below the anchor.
  bottom,

  /// Before the anchor in the reading order.
  start,

  /// After the anchor in the reading order.
  end,
}

/// How a popover lines up with its anchor along the anchor's edge.
enum Oito2PopoverAlignment {
  /// With the anchor's start (top for side placements).
  start,

  /// Centered on the anchor.
  center,

  /// With the anchor's end (bottom for side placements).
  end,
}

/// A physical side of the anchor, after resolving the text direction.
enum _Side { top, bottom, left, right }

/// Returns the physical side matching [placement] under [direction].
_Side _sideOf(Oito2PopoverPlacement placement, TextDirection direction) {
  final ltr = direction == TextDirection.ltr;
  return switch (placement) {
    Oito2PopoverPlacement.top => _Side.top,
    Oito2PopoverPlacement.bottom => _Side.bottom,
    Oito2PopoverPlacement.start => ltr ? _Side.left : _Side.right,
    Oito2PopoverPlacement.end => ltr ? _Side.right : _Side.left,
  };
}

/// Returns the side across the anchor from [side].
_Side _oppositeOf(_Side side) => switch (side) {
  _Side.top => _Side.bottom,
  _Side.bottom => _Side.top,
  _Side.left => _Side.right,
  _Side.right => _Side.left,
};

/// Clamps [value] into [min]..[max], returning [min] when the range is
/// empty.
double _clampInto(double value, double min, double max) =>
    max < min ? min : value.clamp(min, max);

/// Returns where a card of size [card] goes around [target] in an area of
/// size [available]: the side of the target it is on, as the direction
/// from the target to the card, and its top left corner.
///
/// The card takes the first side with room for it, [gap] from the target
/// and [margin] from the edges, trying [placement], the opposite side, and
/// then the two others, the end before the start and below before above.
/// It is centered on the target along the other axis and moved as little
/// as needed to keep [margin]. When no side has room, the side is null and
/// the card is centered in the area.
({AxisDirection? side, Offset offset}) placeCardAround({
  required Size available,
  required Rect target,
  required Size card,
  required Oito2PopoverPlacement placement,
  required TextDirection textDirection,
  required double gap,
  required double margin,
}) {
  final preferred = _sideOf(placement, textDirection);
  final end = _sideOf(Oito2PopoverPlacement.end, textDirection);
  final vertical = preferred == _Side.top || preferred == _Side.bottom;
  final sides = [
    preferred,
    _oppositeOf(preferred),
    if (vertical) ...[end, _oppositeOf(end)] else ...[_Side.bottom, _Side.top],
  ];
  final reach = gap + margin;
  final x = _clampInto(
    target.center.dx - card.width / 2,
    margin,
    available.width - margin - card.width,
  );
  final y = _clampInto(
    target.center.dy - card.height / 2,
    margin,
    available.height - margin - card.height,
  );
  for (final side in sides) {
    switch (side) {
      case _Side.top when card.height <= target.top - reach:
        return (
          side: AxisDirection.up,
          offset: Offset(x, target.top - gap - card.height),
        );
      case _Side.bottom
          when card.height <= available.height - target.bottom - reach:
        return (
          side: AxisDirection.down,
          offset: Offset(x, target.bottom + gap),
        );
      case _Side.left when card.width <= target.left - reach:
        return (
          side: AxisDirection.left,
          offset: Offset(target.left - gap - card.width, y),
        );
      case _Side.right
          when card.width <= available.width - target.right - reach:
        return (
          side: AxisDirection.right,
          offset: Offset(target.right + gap, y),
        );
      case _:
        break;
    }
  }
  return (
    side: null,
    offset: Offset(
      (available.width - card.width) / 2,
      (available.height - card.height) / 2,
    ),
  );
}

/// Lays out [child] next to [anchor], inside its own bounds less
/// [margin], and paints the panel behind it: a rounded rectangle in
/// [color] with a [borderColor] outline, a shadow and, when [arrowSize]
/// is set, an arrow pointing at the anchor.
///
/// With [aroundAnchor], the panel keeps its size and takes the first of
/// the four sides with room for it, or the center of the area, without
/// the arrow, when none has; see [placeCardAround].
///
/// It fills the space it is given, which is meant to be an overlay, and
/// lets pointer events outside the panel through.
class AnchoredPanel extends SingleChildRenderObjectWidget {
  /// Creates an anchored panel.
  const AnchoredPanel({
    super.key,
    required this.anchor,
    required this.placement,
    required this.alignment,
    required this.textDirection,
    required this.color,
    required this.borderColor,
    required this.shadowColor,
    this.gap = 4,
    this.margin = 8,
    this.arrowSize,
    this.maxWidth = double.infinity,
    this.maxHeight = double.infinity,
    this.matchAnchorWidth = false,
    this.elevation = 4,
    this.radius = 8,
    this.aroundAnchor = false,
    super.child,
  });

  /// The anchor rectangle in this widget's coordinates.
  final Rect anchor;

  /// The preferred side.
  final Oito2PopoverPlacement placement;

  /// The alignment along the anchor's edge.
  final Oito2PopoverAlignment alignment;

  /// The text direction that maps [Oito2PopoverPlacement.start],
  /// [Oito2PopoverPlacement.end] and the start and end alignments to
  /// physical sides.
  final TextDirection textDirection;

  /// The panel fill.
  final Color color;

  /// The panel outline.
  final Color borderColor;

  /// The shadow color.
  final Color shadowColor;

  /// The space between the anchor and the panel or its arrow tip.
  final double gap;

  /// The space kept free at the edges of the available area.
  final double margin;

  /// The arrow base width and height, or null for no arrow.
  final Size? arrowSize;

  /// The largest panel width.
  final double maxWidth;

  /// The largest panel height.
  final double maxHeight;

  /// Whether a panel above or below takes the anchor's width.
  final bool matchAnchorWidth;

  /// The shadow elevation.
  final double elevation;

  /// The corner radius.
  final double radius;

  /// Whether the panel may take any of the four sides of the anchor, or
  /// the center of the area, instead of shrinking to fit; it is then
  /// always centered on the anchor, whatever [alignment] says.
  final bool aroundAnchor;

  @override
  RenderAnchoredPanel createRenderObject(BuildContext context) =>
      RenderAnchoredPanel()..update(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderAnchoredPanel renderObject,
  ) => renderObject.update(this);
}

/// The render object of [AnchoredPanel].
class RenderAnchoredPanel extends RenderShiftedBox {
  /// Creates the render object; [update] sets its configuration.
  RenderAnchoredPanel() : super(null);

  AnchoredPanel? _current;
  AnchoredPanel get _config => _current!;

  /// The side the panel is on, or null when it is centered in the area.
  _Side? _side = _Side.bottom;
  double _arrowCenter = 0;

  /// Applies the configuration of [widget]: lays the panel out again when
  /// its position or size can change, or else repaints it when only its
  /// colors or elevation changed.
  void update(AnchoredPanel widget) {
    final old = _current;
    _current = widget;
    if (old == null ||
        old.anchor != widget.anchor ||
        old.placement != widget.placement ||
        old.alignment != widget.alignment ||
        old.textDirection != widget.textDirection ||
        old.gap != widget.gap ||
        old.margin != widget.margin ||
        old.arrowSize != widget.arrowSize ||
        old.maxWidth != widget.maxWidth ||
        old.maxHeight != widget.maxHeight ||
        old.matchAnchorWidth != widget.matchAnchorWidth ||
        old.radius != widget.radius ||
        old.aroundAnchor != widget.aroundAnchor) {
      markNeedsLayout();
    } else if (old.color != widget.color ||
        old.borderColor != widget.borderColor ||
        old.shadowColor != widget.shadowColor ||
        old.elevation != widget.elevation) {
      markNeedsPaint();
    }
  }

  /// The physical side matching [AnchoredPanel.placement].
  _Side get _preferred => _sideOf(_config.placement, _config.textDirection);

  /// Returns the room for the panel on [side] of the anchor, after the
  /// gap, the arrow and the margin; never negative.
  double _space(_Side side) {
    final c = _config;
    final reach = c.gap + (c.arrowSize?.height ?? 0) + c.margin;
    final a = c.anchor;
    return switch (side) {
      _Side.top => a.top - reach,
      _Side.bottom => size.height - a.bottom - reach,
      _Side.left => a.left - reach,
      _Side.right => size.width - a.right - reach,
    }.clamp(0.0, double.infinity);
  }

  /// Returns the panel constraints for [side]: the available area less
  /// the margins, capped by the configured maximums and, when given, by
  /// [mainLimit] along the axis that points away from the anchor.
  BoxConstraints _childConstraints(_Side side, {double? mainLimit}) {
    final c = _config;
    final vertical = side == _Side.top || side == _Side.bottom;
    var maxW = (size.width - 2 * c.margin).clamp(0.0, c.maxWidth);
    var maxH = (size.height - 2 * c.margin).clamp(0.0, c.maxHeight);
    if (mainLimit != null) {
      if (vertical) {
        maxH = maxH.clamp(0.0, mainLimit);
      } else {
        maxW = maxW.clamp(0.0, mainLimit);
      }
    }
    if (vertical && c.matchAnchorWidth) {
      final width = c.anchor.width.clamp(0.0, maxW);
      return BoxConstraints(minWidth: width, maxWidth: width, maxHeight: maxH);
    }
    return BoxConstraints(maxWidth: maxW, maxHeight: maxH);
  }

  /// Returns the panel's leading coordinate when aligned to the anchor
  /// edge from [start] to [end], given the panel [extent]; [flip] swaps
  /// the start and end alignments for right-to-left text.
  double _align(double start, double end, double extent, bool flip) {
    final alignment = switch (_config.alignment) {
      Oito2PopoverAlignment.start when flip => Oito2PopoverAlignment.end,
      Oito2PopoverAlignment.end when flip => Oito2PopoverAlignment.start,
      final other => other,
    };
    return switch (alignment) {
      Oito2PopoverAlignment.start => start,
      Oito2PopoverAlignment.center => (start + end - extent) / 2,
      Oito2PopoverAlignment.end => end - extent,
    };
  }

  /// Lays the panel out on the first side with room for it, or centered.
  void _layoutAround(RenderBox child) {
    final c = _config;
    child.layout(_childConstraints(_preferred), parentUsesSize: true);
    final (:side, :offset) = placeCardAround(
      available: size,
      target: c.anchor,
      card: child.size,
      placement: c.placement,
      textDirection: c.textDirection,
      gap: c.gap + (c.arrowSize?.height ?? 0),
      margin: c.margin,
    );
    _side = switch (side) {
      AxisDirection.up => _Side.top,
      AxisDirection.down => _Side.bottom,
      AxisDirection.left => _Side.left,
      AxisDirection.right => _Side.right,
      null => null,
    };
    final horizontal =
        side == AxisDirection.left || side == AxisDirection.right;
    final inset = c.radius + (c.arrowSize?.width ?? 0) / 2;
    _arrowCenter = horizontal
        ? _clampInto(
            c.anchor.center.dy - offset.dy,
            inset,
            child.size.height - inset,
          )
        : _clampInto(
            c.anchor.center.dx - offset.dx,
            inset,
            child.size.width - inset,
          );
    (child.parentData! as BoxParentData).offset = offset;
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final c = _config;
    if (c.aroundAnchor) return _layoutAround(child);

    var side = _preferred;
    child.layout(_childConstraints(side), parentUsesSize: true);
    double extentOf(_Side s) => s == _Side.top || s == _Side.bottom
        ? child.size.height
        : child.size.width;
    if (extentOf(side) > _space(side) &&
        _space(_oppositeOf(side)) > _space(side)) {
      side = _oppositeOf(side);
    }
    if (extentOf(side) > _space(side)) {
      child.layout(
        _childConstraints(side, mainLimit: _space(side)),
        parentUsesSize: true,
      );
    }
    _side = side;

    final a = c.anchor;
    final w = child.size.width;
    final h = child.size.height;
    final reach = c.gap + (c.arrowSize?.height ?? 0);
    final rtl = c.textDirection == TextDirection.rtl;
    final double x;
    final double y;
    switch (side) {
      case _Side.top || _Side.bottom:
        y = side == _Side.bottom ? a.bottom + reach : a.top - reach - h;
        x = _clampInto(
          _align(a.left, a.right, w, rtl),
          c.margin,
          size.width - c.margin - w,
        );
        _arrowCenter = a.center.dx - x;
        _arrowCenter = _clampInto(
          _arrowCenter,
          c.radius + (c.arrowSize?.width ?? 0) / 2,
          w - c.radius - (c.arrowSize?.width ?? 0) / 2,
        );
      case _Side.left || _Side.right:
        x = side == _Side.right ? a.right + reach : a.left - reach - w;
        y = _clampInto(
          _align(a.top, a.bottom, h, false),
          c.margin,
          size.height - c.margin - h,
        );
        _arrowCenter = _clampInto(
          a.center.dy - y,
          c.radius + (c.arrowSize?.width ?? 0) / 2,
          h - c.radius - (c.arrowSize?.width ?? 0) / 2,
        );
    }
    (child.parentData! as BoxParentData).offset = Offset(x, y);
  }

  /// Returns the outline of the panel at [rect], with the arrow joined
  /// to the edge that faces the anchor.
  Path _shape(Rect rect) {
    final c = _config;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(c.radius)));
    final arrow = c.arrowSize;
    final side = _side;
    if (arrow == null || side == null) return path;
    final half = arrow.width / 2;
    final triangle = Path();
    switch (side) {
      case _Side.bottom:
        final cx = rect.left + _arrowCenter;
        triangle
          ..moveTo(cx - half, rect.top + 1)
          ..lineTo(cx, rect.top - arrow.height)
          ..lineTo(cx + half, rect.top + 1);
      case _Side.top:
        final cx = rect.left + _arrowCenter;
        triangle
          ..moveTo(cx - half, rect.bottom - 1)
          ..lineTo(cx, rect.bottom + arrow.height)
          ..lineTo(cx + half, rect.bottom - 1);
      case _Side.right:
        final cy = rect.top + _arrowCenter;
        triangle
          ..moveTo(rect.left + 1, cy - half)
          ..lineTo(rect.left - arrow.height, cy)
          ..lineTo(rect.left + 1, cy + half);
      case _Side.left:
        final cy = rect.top + _arrowCenter;
        triangle
          ..moveTo(rect.right - 1, cy - half)
          ..lineTo(rect.right + arrow.height, cy)
          ..lineTo(rect.right - 1, cy + half);
    }
    return Path.combine(PathOperation.union, path, triangle..close());
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final c = _config;
    final childOffset = (child.parentData! as BoxParentData).offset;
    final shape = _shape(offset + childOffset & child.size);
    final canvas = context.canvas;
    if (c.elevation > 0) {
      canvas.drawShadow(shape, c.shadowColor, c.elevation, false);
    }
    canvas
      ..drawPath(shape, Paint()..color = c.color)
      ..drawPath(
        shape,
        Paint()
          ..color = c.borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    super.paint(context, offset);
  }
}
