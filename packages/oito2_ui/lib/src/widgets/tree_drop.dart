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

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../collections/tree_collection.dart';
import 'row_drag.dart';

/// Where a drag would drop: the row it marks, before, into or after it,
/// with the depth of the line; the parent and the index the nodes would
/// get; whether the drop is allowed; and whether it would leave the tree
/// unchanged.
typedef TreeDrop = ({
  String row,
  DropPlacement placement,
  int depth,
  String? parent,
  int index,
  bool valid,
  bool noop,
});

/// A drag of tree rows: the dragged [nodes], the pointer and the drop
/// under it.
class TreeDrag<T> {
  /// Creates a drag of [nodes] with the pointer at [pointer].
  TreeDrag(this.nodes, this.pointer)
    : values = {for (final node in nodes) node.value};

  /// The dragged nodes, the topmost ones in tree order.
  final List<Oito2TreeNode<T>> nodes;

  /// The values of [nodes].
  final Set<String> values;

  /// The global pointer position.
  Offset pointer;

  /// The drop under [pointer], or null when it is outside the rows.
  TreeDrop? drop;
}

/// Returns the drop of [drag] over the [entries] of [collection], the
/// rows of a tree [rowHeight] tall, for a pointer [offset] pixels below the
/// top of the first row; above the rows it targets the first one and below
/// them the last one.
///
/// A branch splits its row in quarters: before, inside and after; a leaf
/// in halves: before and after. After an open branch the drop goes in as
/// its first child. A drop into a dragged node or one of its descendants
/// is invalid; one that leaves the siblings in the same order is a no-op
/// and valid; [canDrop] decides the others. Returns null when [entries] is
/// empty.
TreeDrop? computeTreeDrop<T>({
  required List<Oito2TreeEntry<T>> entries,
  required Oito2TreeCollection<T> collection,
  required double offset,
  required double rowHeight,
  required TreeDrag<T> drag,
  bool Function(List<Oito2TreeNode<T>> nodes, String? parent, int index)?
  canDrop,
}) {
  if (entries.isEmpty) return null;
  final int row;
  final double fraction;
  if (offset < 0) {
    (row, fraction) = (0, 0);
  } else if (offset >= entries.length * rowHeight) {
    (row, fraction) = (entries.length - 1, 1);
  } else {
    row = (offset / rowHeight).floor();
    fraction = (offset - row * rowHeight) / rowHeight;
  }
  final entry = entries[row];
  final node = entry.node;
  final placement = node.isBranch
      ? (fraction < 0.25
            ? DropPlacement.before
            : fraction > 0.75
            ? DropPlacement.after
            : DropPlacement.inside)
      : (fraction < 0.5 ? DropPlacement.before : DropPlacement.after);
  String? parent;
  int gap;
  var depth = entry.depth;
  switch (placement) {
    case DropPlacement.before:
      parent = collection.parentOf(node.value);
      gap = entry.indexPath.last;
    case DropPlacement.inside:
      parent = node.value;
      gap = node.children?.length ?? 0;
    case DropPlacement.after:
      if (node.isBranch &&
          row + 1 < entries.length &&
          entries[row + 1].depth > entry.depth) {
        parent = node.value;
        gap = 0;
        depth = entry.depth + 1;
      } else {
        parent = collection.parentOf(node.value);
        gap = entry.indexPath.last + 1;
      }
  }
  final values = drag.values;
  final siblings = parent == null
      ? collection.roots
      : collection.childrenOf(parent);
  var index = gap;
  for (var k = 0; k < gap && k < siblings.length; k++) {
    if (values.contains(siblings[k].value)) index--;
  }
  final intoMoved =
      parent != null &&
      (values.contains(parent) ||
          collection.ancestorsOf(parent).any(values.contains));
  var noop = false;
  if (!intoMoved) {
    final before = [for (final s in siblings) s.value];
    final after = [
      for (final s in siblings)
        if (!values.contains(s.value)) s.value,
    ]..insertAll(index, [for (final n in drag.nodes) n.value]);
    noop = listEquals(before, after);
  }
  final valid =
      !intoMoved &&
      (noop || (canDrop?.call(drag.nodes, parent, index) ?? true));
  return (
    row: node.value,
    placement: placement,
    depth: depth,
    parent: parent,
    index: index,
    valid: valid,
    noop: noop,
  );
}
