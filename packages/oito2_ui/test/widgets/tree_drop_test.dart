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

import 'package:flutter_test/flutter_test.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui/src/widgets/row_drag.dart';
import 'package:oito2_ui/src/widgets/tree_drop.dart';

/// A tree with an open branch `a` (`a1`, `a2`), a closed branch `b` (`b1`)
/// and a leaf `c`, shown as rows `a`, `a1`, `a2`, `b`, `c`.
final _tree = Oito2TreeCollection<Object?>([
  const Oito2TreeNode(
    value: 'a',
    children: [
      Oito2TreeNode(value: 'a1'),
      Oito2TreeNode(value: 'a2'),
    ],
  ),
  const Oito2TreeNode(
    value: 'b',
    children: [Oito2TreeNode(value: 'b1')],
  ),
  const Oito2TreeNode(value: 'c'),
]);

const _height = 20.0;

/// Returns the drop of the nodes [values] at [offset] below the first row.
TreeDrop? _drop(
  List<String> values,
  double offset, {
  bool Function(List<Oito2TreeNode<Object?>>, String?, int)? canDrop,
}) => computeTreeDrop(
  entries: _tree.visible({'a'}),
  collection: _tree,
  offset: offset,
  rowHeight: _height,
  drag: TreeDrag([for (final v in values) _tree.find(v)!], Offset.zero),
  canDrop: canDrop,
);

void main() {
  group('computeTreeDrop', () {
    test('splits a leaf row in halves', () {
      // Row 4 is the leaf `c`.
      final before = _drop(['a1'], 4 * _height + 9)!;
      expect((before.row, before.placement), ('c', DropPlacement.before));
      expect((before.parent, before.index), (null, 2));
      final after = _drop(['a1'], 4 * _height + 11)!;
      expect((after.placement, after.index), (DropPlacement.after, 3));
    });

    test('splits a branch row in quarters', () {
      // Row 3 is the closed branch `b`.
      expect(_drop(['c'], 3 * _height + 4)!.placement, DropPlacement.before);
      final inside = _drop(['c'], 3 * _height + 10)!;
      expect(
        (inside.placement, inside.parent, inside.index),
        (DropPlacement.inside, 'b', 1),
      );
      final after = _drop(['c'], 3 * _height + 16)!;
      expect((after.placement, after.parent), (DropPlacement.after, null));
    });

    test('drops after an open branch as its first child', () {
      final drop = _drop(['c'], 16)!;
      expect(
        (drop.row, drop.placement, drop.parent, drop.index, drop.depth),
        ('a', DropPlacement.after, 'a', 0, 1),
      );
    });

    test('rejects a drop into a dragged node or its descendants', () {
      final drop = _drop(['a'], 1 * _height + 4)!;
      expect((drop.parent, drop.valid), ('a', false));
    });

    test('marks a drop that keeps the order as a valid no-op', () {
      final drop = _drop(['a2'], 2 * _height + 4, canDrop: (_, _, _) => false)!;
      expect((drop.noop, drop.valid), (true, true));
    });

    test('asks canDrop about the other drops', () {
      String? parent;
      int? index;
      final drop = _drop(
        ['c'],
        3 * _height + 10,
        canDrop: (nodes, p, i) {
          (parent, index) = (p, i);
          return false;
        },
      )!;
      expect((drop.valid, parent, index), (false, 'b', 1));
    });

    test('clamps above and below the rows', () {
      expect(_drop(['c'], -5)!.row, 'a');
      expect(_drop(['a1'], 100 * _height)!.row, 'c');
    });
  });
}
