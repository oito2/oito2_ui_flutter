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

import 'dart:collection';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../collections/tree_collection.dart';
import '../l10n/oito2_localizations.dart';
import '../syntax/syntax_palette.dart';
import '../theme/extensions/syntax_theme.dart';
import 'tree_view.dart';

/// A key and value of a node of an [Oito2JsonTreeView].
typedef Oito2JsonEntry = ({String key, Object? value});

/// How many maps and lists deep [oito2JsonTree] builds branches.
const _maxDepth = 256;

/// A key a JSON path writes after a dot instead of in brackets.
final _identifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

/// Returns the tree of decoded JSON [data]: objects and lists become
/// branches, other values leaves, and the top node is labeled
/// [rootLabel]. Node values are JSON paths, such as `$.items[0].name`.
///
/// A map or list that contains itself, or one nested more than 256
/// levels deep, is a leaf.
Oito2TreeCollection<Oito2JsonEntry> oito2JsonTree(
  Object? data, {
  String rootLabel = r'$',
}) {
  String child(String parent, Object key) => key is int
      ? '$parent[$key]'
      : _identifier.hasMatch('$key')
      ? '$parent.$key'
      : '$parent[${jsonEncode(key)}]';

  // The maps and lists on the path to the node being built, by identity.
  final open = HashSet<Object>.identity();

  Oito2TreeNode<Oito2JsonEntry> build(String path, String key, Object? value) {
    final entry = (key: key, value: value);
    // A map or list inside itself, or nested past the limit, shows as a
    // leaf instead of recursing forever.
    final nested = value is Map || value is List;
    final expand = nested && open.length < _maxDepth && !open.contains(value);
    final label = switch (value) {
      Map() || List() => key,
      String() => '$key: ${jsonEncode(value)}',
      // Values JSON can't encode, such as NaN or a DateTime, use toString.
      _ => '$key: $value',
    };
    if (!expand) {
      return Oito2TreeNode(value: path, label: label, data: entry);
    }
    open.add(value!);
    final children = switch (value) {
      Map() => _mapChildren(path, value, child, build),
      List() => [
        for (var i = 0; i < value.length; i++)
          build(child(path, i), '$i', value[i]),
      ],
      _ => null,
    };
    open.remove(value);
    return Oito2TreeNode(
      value: path,
      label: label,
      data: entry,
      children: children,
    );
  }

  return Oito2TreeCollection([build(r'$', rootLabel, data)]);
}

/// A tree view of decoded JSON [data], with keys, strings, numbers,
/// booleans and null in the theme's syntax colors, and the size of each
/// object and list.
///
/// Branches up to [expandDepth] levels deep start open. It has the
/// keyboard and filtering of [Oito2TreeView]; [query] filters by key and
/// value.
class Oito2JsonTreeView extends StatefulWidget {
  /// Creates a JSON tree view.
  const Oito2JsonTreeView({
    super.key,
    required this.data,
    this.expandDepth = 1,
    this.rootLabel,
    this.query = '',
    this.semanticLabel,
  });

  /// The decoded JSON: maps, lists, strings, numbers, booleans and null.
  final Object? data;

  /// The depth up to which branches start open; 0 keeps every branch
  /// closed. The tree opens to it again when [data] or this changes.
  final int expandDepth;

  /// The label of the top node; the localized "root" when null.
  final String? rootLabel;

  /// The text that filters the nodes.
  final String query;

  /// The accessibility label of the tree.
  final String? semanticLabel;

  @override
  State<Oito2JsonTreeView> createState() => _Oito2JsonTreeViewState();
}

/// Builds the tree of [Oito2JsonTreeView.data] and owns the controller
/// that holds the open branches.
class _Oito2JsonTreeViewState extends State<Oito2JsonTreeView> {
  late Oito2TreeCollection<Oito2JsonEntry> _tree;
  late final _controller = Oito2TreeController(
    expanded: _openUpTo(widget.expandDepth),
  );

  /// The root label the tree was built with.
  String? _rootLabel;

  /// Returns the root label: [Oito2JsonTreeView.rootLabel], or else the
  /// localized "root".
  String _rootLabelOf() =>
      widget.rootLabel ?? Oito2Localizations.of(context).jsonRoot;

  /// Builds the tree of the current data and root label.
  Oito2TreeCollection<Oito2JsonEntry> _build() {
    final label = _rootLabel = _rootLabelOf();
    return oito2JsonTree(widget.data, rootLabel: label);
  }

  /// Builds the tree at first, and again when the localized root label
  /// changes with the locale.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_rootLabel == null || _rootLabelOf() != _rootLabel) _tree = _build();
  }

  /// Returns the paths of the branches shallower than [depth].
  Iterable<String> _openUpTo(int depth) => [
    for (final entry in _tree.flatten())
      if (entry.node.isBranch && entry.depth < depth) entry.node.value,
  ];

  @override
  void didUpdateWidget(Oito2JsonTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final rebuilt =
        !identical(oldWidget.data, widget.data) || _rootLabelOf() != _rootLabel;
    if (rebuilt) _tree = _build();
    // New data opens to [expandDepth] again, dropping the old paths.
    if (rebuilt || oldWidget.expandDepth != widget.expandDepth) {
      _controller.setExpandedValues(_openUpTo(widget.expandDepth));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Oito2SyntaxTheme.of(context);
    return Oito2TreeView<Oito2JsonEntry>(
      collection: _tree,
      controller: _controller,
      query: widget.query,
      semanticLabel: widget.semanticLabel,
      itemBuilder: (context, node) =>
          _JsonRow(entry: node.data!, palette: palette),
    );
  }
}

/// One tree row: the key, then the value in its syntax color, or the size
/// of an object or list.
class _JsonRow extends StatelessWidget {
  const _JsonRow({required this.entry, required this.palette});

  final Oito2JsonEntry entry;
  final Oito2SyntaxPalette palette;

  @override
  Widget build(BuildContext context) {
    final value = entry.value;
    final (text, color) = switch (value) {
      Map() => ('{${value.length}}', palette.comment),
      List() => ('[${value.length}]', palette.comment),
      String() => (jsonEncode(value), palette.string),
      num() => ('$value', palette.number),
      bool() => ('$value', palette.keyword),
      null => ('null', palette.constant),
      _ => ('$value', palette.foreground),
    };
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: entry.key,
            style: TextStyle(color: palette.attribute),
          ),
          TextSpan(
            text: value is Map || value is List ? ' ' : ': ',
            style: TextStyle(color: palette.foreground),
          ),
          TextSpan(
            text: text,
            style: TextStyle(color: color),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Builds the children of [map] at [path] with [build], each at the path
/// [child] gives for its key; keys that read the same as text, such as
/// `1` and `'1'`, get their position after the first, as `path[#2]`, so
/// every node keeps its own path.
List<Oito2TreeNode<Oito2JsonEntry>> _mapChildren(
  String path,
  Map<Object?, Object?> map,
  String Function(String parent, Object key) child,
  Oito2TreeNode<Oito2JsonEntry> Function(String, String, Object?) build,
) {
  final used = <String>{};
  final children = <Oito2TreeNode<Oito2JsonEntry>>[];
  for (final (index, MapEntry(:key, :value)) in map.entries.indexed) {
    var at = child(path, '$key');
    if (!used.add(at)) at = '$path[#$index]';
    children.add(build(at, '$key', value));
  }
  return children;
}
