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

/// Shows [message] in a tooltip while the pointer is over [child], when a
/// text in [child] is cut with an ellipsis.
///
/// The tooltip isn't announced: assistive technologies already read the
/// whole text.
class CutTextTooltip extends StatefulWidget {
  /// Creates a tooltip for the cut text of [child].
  const CutTextTooltip({super.key, required this.message, required this.child});

  /// The whole text.
  final String message;

  /// The widget with the text, such as a [Text] with an ellipsis.
  final Widget child;

  @override
  State<CutTextTooltip> createState() => _CutTextTooltipState();
}

class _CutTextTooltipState extends State<CutTextTooltip> {
  bool _cut = false;

  /// Returns whether a paragraph at or below [object] leaves out text.
  static bool _isCut(RenderObject? object) {
    if (object == null) return false;
    if (object is RenderParagraph) return object.didExceedMaxLines;
    var cut = false;
    object.visitChildren((child) => cut = cut || _isCut(child));
    return cut;
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (_) {
      final cut = _isCut(this.context.findRenderObject());
      if (cut != _cut) setState(() => _cut = cut);
    },
    child: TooltipVisibility(
      visible: _cut,
      child: Tooltip(
        message: widget.message,
        excludeFromSemantics: true,
        child: widget.child,
      ),
    ),
  );
}
