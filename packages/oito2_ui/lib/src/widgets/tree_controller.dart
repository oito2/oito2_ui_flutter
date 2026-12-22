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

part of 'tree_view.dart';

/// The expanded, selected and checked nodes of an [Oito2TreeView], by
/// node value.
class Oito2TreeController extends ChangeNotifier {
  /// Creates a tree controller with the given initial [expanded],
  /// [selected] and [checked] node values.
  ///
  /// [selected] is ignored when [selectionMode] is
  /// [Oito2SelectionMode.none].
  Oito2TreeController({
    this.selectionMode = Oito2SelectionMode.single,
    Iterable<String> expanded = const [],
    Iterable<String> selected = const [],
    Iterable<String> checked = const [],
  }) {
    _expanded.addAll(expanded);
    _selected.addAll(
      selectionMode == Oito2SelectionMode.none ? const [] : selected,
    );
    _checked.addAll(checked);
  }

  /// How many nodes can be selected.
  final Oito2SelectionMode selectionMode;

  final Set<String> _expanded = {};
  final Set<String> _selected = {};
  final Set<String> _checked = {};

  /// Grows each time [_checked] changes, so a tree view can tell whether
  /// the check states it computed are still current.
  int _checkedVersion = 0;

  /// Grows each time [_expanded] changes, so a tree view can tell whether
  /// the rows it computed are still current.
  int _expandedVersion = 0;

  /// For each branch [reloadChildren] asked to load again, the value of
  /// [_reloadVersion] at that request, so every tree view listening to
  /// this controller sees the requests made since it last looked.
  final Map<String, int> _reloads = {};

  /// Grows with each [reloadChildren] request.
  int _reloadVersion = 0;

  /// An unmodifiable copy of the values of the open branches.
  Set<String> get expanded => Set.unmodifiable(_expanded);

  /// An unmodifiable copy of the values of the selected nodes.
  Set<String> get selected => Set.unmodifiable(_selected);

  /// An unmodifiable copy of the values of the checked leaves.
  Set<String> get checked => Set.unmodifiable(_checked);

  /// Whether the branch [value] is open.
  bool isExpanded(String value) => _expanded.contains(value);

  /// Whether [value] is selected.
  bool isSelected(String value) => _selected.contains(value);

  /// Opens the branch [value] when [expanded] is true, or closes it.
  void setExpanded(String value, bool expanded) {
    final changed = expanded ? _expanded.add(value) : _expanded.remove(value);
    if (!changed) return;
    _expandedVersion++;
    notifyListeners();
  }

  /// Opens exactly the branches in [values] and closes the others.
  void setExpandedValues(Iterable<String> values) {
    final next = values.toSet();
    if (setEquals(next, _expanded)) return;
    _expanded
      ..clear()
      ..addAll(next);
    _expandedVersion++;
    notifyListeners();
  }

  /// Opens every branch of [collection], keeping the branches already
  /// open.
  void expandAll(Oito2TreeCollection<Object?> collection) {
    _expanded.addAll(collection.branchValues);
    _expandedVersion++;
    notifyListeners();
  }

  /// Makes the tree views of this controller call
  /// [Oito2TreeView.onLoadChildren] for the branch [value] again, as if it
  /// had never loaded: right away when the branch is open and empty, or
  /// else the next time it opens empty.
  ///
  /// A tree loads an empty branch only the first time it opens; to
  /// refresh a branch, the app empties its children in the collection and
  /// calls this method.
  void reloadChildren(String value) {
    _reloads[value] = ++_reloadVersion;
    notifyListeners();
  }

  /// Closes every branch.
  void collapseAll() {
    _expanded.clear();
    _expandedVersion++;
    notifyListeners();
  }

  /// Makes [values] the selection: only the first one in single mode, and
  /// none in [Oito2SelectionMode.none].
  void setSelected(Iterable<String> values) {
    _selected.clear();
    switch (selectionMode) {
      case Oito2SelectionMode.none:
        break;
      case Oito2SelectionMode.single:
        if (values.isNotEmpty) _selected.add(values.first);
      case Oito2SelectionMode.multiple:
        _selected.addAll(values);
    }
    notifyListeners();
  }

  /// Adds [value] to the selection or removes it, in multiple mode; in
  /// the other modes it behaves as [setSelected] with [value] alone.
  void toggleSelected(String value) {
    if (selectionMode != Oito2SelectionMode.multiple) {
      setSelected([value]);
      return;
    }
    _selected.contains(value) ? _selected.remove(value) : _selected.add(value);
    notifyListeners();
  }

  /// The check state of [value] in [collection]: true or false, or null
  /// when only some of a branch's leaves are checked. A branch without
  /// leaves is unchecked.
  bool? checkStateOf(Oito2TreeCollection<Object?> collection, String value) {
    final node = collection.find(value);
    if (node == null || !node.isBranch) return _checked.contains(value);
    final leaves = collection.leavesOf(value);
    if (leaves.isEmpty) return false;
    final count = leaves.where(_checked.contains).length;
    return count == 0 ? false : (count == leaves.length ? true : null);
  }

  /// Checks [value], or every leaf of a branch, unless already fully
  /// checked, in which case it unchecks them. Does nothing when
  /// [collection] has no node [value].
  void toggleChecked(Oito2TreeCollection<Object?> collection, String value) {
    if (!collection.has(value)) return;
    final leaves = collection.leavesOf(value);
    final check = checkStateOf(collection, value) != true;
    check ? _checked.addAll(leaves) : _checked.removeAll(leaves);
    _checkedVersion++;
    notifyListeners();
  }
}
