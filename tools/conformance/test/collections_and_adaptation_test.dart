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

// Runs the suites of lists, table columns, dividers, the tour card and the
// adaptive components.

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui/src/widgets/table_columns_customization.dart'
    show moveTableColumn;

import 'support.dart';

/// Sets a test view of [size].
void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Builds [child] with the oito2 theme of a touch platform when [touch] is
/// true, or of Linux.
Widget _app(Widget child, {bool touch = false}) {
  final platform = Oito2Platform(
    targetPlatform: touch ? TargetPlatform.android : TargetPlatform.linux,
    isWeb: false,
  );
  return Oito2SystemScope(
    settings: Oito2SystemSettings.fallback(platform),
    child: MaterialApp(
      key: UniqueKey(),
      theme: Oito2Theme.light(platform: platform),
      home: child,
    ),
  );
}

/// Drags [from] with the mouse to [to] and drops it there.
Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final gesture = await tester.startGesture(
    from,
    kind: PointerDeviceKind.mouse,
  );
  await gesture.moveBy(const Offset(0, 10));
  await tester.pump();
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

/// The ids of the shown columns, by the place of their headers.
List<String> _shownColumns(WidgetTester tester, List<String> ids) {
  final shown = {
    for (final id in ids)
      if (find.text('column $id').evaluate().isNotEmpty)
        id: tester.getTopLeft(find.text('column $id')).dx,
  };
  return shown.keys.toList()..sort((a, b) => shown[a]!.compareTo(shown[b]!));
}

/// Builds the table of a column case of [i], or the tree with columns when
/// its first column is fixed.
Widget _columnsWidget(Map<String, Object?> i) {
  final ids = (i['columns']! as List).cast<String>();
  final order = (i['order'] as List?)?.cast<String>();
  final hidden = (i['hidden']! as List).cast<String>().toSet();
  final pinned = i['pinned'] as int? ?? 0;
  if (i['firstColumnFixed']! as bool) {
    return Oito2TreeView<Object?>(
      collection: Oito2TreeCollection([
        const Oito2TreeNode(value: 'row', label: 'row'),
      ]),
      controller: Oito2TreeController(),
      columns: [
        for (final id in ids)
          Oito2TableColumn(
            id: id,
            label: 'column $id',
            width: const Oito2ColumnWidth.fixed(150),
          ),
      ],
      columnOrder: order,
      hiddenColumns: hidden,
      pinnedColumns: pinned,
    );
  }
  final collection = Oito2ListCollection(['row']);
  return Oito2DataTable<String>(
    collection: collection,
    controller: Oito2SelectionController(collection: collection),
    columns: [
      for (final id in ids)
        Oito2TableColumn(
          id: id,
          label: 'column $id',
          width: const Oito2ColumnWidth.fixed(150),
        ),
    ],
    columnOrder: order,
    hiddenColumns: hidden,
    pinnedColumns: pinned,
  );
}

/// Returns the form [component] takes at [width].
Future<String> _formOf(
  WidgetTester tester,
  String component,
  double width, {
  required bool touch,
}) async {
  bool shows(Finder finder) => finder.evaluate().isNotEmpty;
  Future<void> inWindow(Widget child) async {
    _view(tester, Size(width, 800));
    await tester.pumpWidget(_app(child, touch: touch));
    await tester.pump();
  }

  Future<void> inBox(Widget child) async {
    _view(tester, const Size(1400, 800));
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        ),
        touch: touch,
      ),
    );
    await tester.pump();
  }

  switch (component) {
    case 'menuBar':
      await inWindow(
        const Scaffold(
          body: Oito2MenuBar(
            children: [
              SubmenuButton(menuChildren: [SizedBox()], child: Text('File')),
            ],
          ),
        ),
      );
      return shows(find.text('File')) ? 'bar' : 'button';
    case 'headerBar':
      await inWindow(
        const Scaffold(
          appBar: Oito2HeaderBar(title: Text('App'), end: [Text('action')]),
          bottomNavigationBar: Oito2HeaderBarBottomBar(),
          body: SizedBox(),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getCenter(find.text('action')).dy > 400
          ? 'split'
          : 'single';
    case 'sidebar':
      await inWindow(
        Oito2SidebarScaffold(
          sidebar: Oito2Sidebar(
            sections: const [
              Oito2SidebarSection(
                items: [
                  Oito2SidebarItem(
                    id: 'home',
                    icon: Icon(Icons.home),
                    label: 'Home',
                  ),
                ],
              ),
            ],
            selected: 'home',
            onSelected: (_) {},
          ),
          body: const SizedBox(),
        ),
      );
      return shows(find.byType(Oito2Sidebar)) ? 'inline' : 'drawer';
    case 'shortcutsHelp':
      await inBox(
        SizedBox(
          height: 600,
          child: Oito2ShortcutsHelpView(
            commands: [
              for (final (index, group) in ['One', 'Two'].indexed)
                Oito2Command(
                  id: group,
                  label: 'command $group',
                  group: group,
                  shortcut: Oito2Shortcut.parse('Mod+${index + 1}'),
                  onInvoke: () {},
                ),
            ],
          ),
        ),
      );
      final first = tester.getTopLeft(find.text('command One'));
      final second = tester.getTopLeft(find.text('command Two'));
      return second.dx > first.dx ? 'twoColumns' : 'oneColumn';
    case 'pagination':
      await inBox(Oito2Pagination(page: 3, pageCount: 10, onChanged: (_) {}));
      return shows(find.text('Page 3 of 10')) ? 'counter' : 'pages';
    case 'propertyList':
      await inBox(
        Oito2PropertyList(
          properties: const [Oito2Property(label: 'Name', value: 'value')],
        ),
      );
      return tester.getTopLeft(find.text('value')).dy >=
              tester.getBottomLeft(find.text('Name')).dy
          ? 'stacked'
          : 'columns';
    case 'commandSearch':
      await inBox(Oito2CommandSearchButton(onPressed: () {}));
      return shows(find.byType(IconButton)) ? 'icon' : 'field';
    case 'accountSwitcher':
      const account = Oito2Account(id: 'a', name: 'Ann Lee');
      await inBox(
        Oito2AccountSwitcher(
          accounts: const [account],
          current: account,
          onSelected: (_) {},
        ),
      );
      return shows(find.text('Ann Lee')) ? 'full' : 'avatar';
    default:
      throw ArgumentError.value(component, 'component');
  }
}

void main() {
  runSuite('collections/group-order', (i) {
    final groups = (i['groups']! as List).cast<String?>();
    return Oito2ListCollection<int>([
      for (var index = 0; index < groups.length; index++) index,
    ], groupOf: (index) => groups[index]).items;
  });

  runWidgetSuite('collections/page-move', (tester, i) async {
    _view(tester, const Size(800, 800));
    final count = i['count']! as int;
    final disabled = (i['disabled']! as List).cast<int>();
    final active = i['active'] as int?;
    // A row that leaves the list while it is active leaves it without one.
    const gone = -1;
    Oito2ListCollection<int> rows({required bool withGone}) =>
        Oito2ListCollection([
          if (withGone) gone,
          for (var n = 0; n < count; n++) n,
        ], isDisabled: disabled.contains);
    final start = rows(withGone: active == null);
    final controller = Oito2SelectionController(
      collection: start,
      initialValues: ['${active ?? gone}'],
    );
    addTearDown(controller.dispose);
    Widget list(Oito2ListCollection<int> collection) => Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: number(i['viewport']),
          child: Oito2VirtualList<int>(
            collection: collection,
            controller: controller,
            itemExtent: number(i['rowHeight']),
            autofocus: true,
          ),
        ),
      ),
    );
    final app = ValueNotifier(list(start));
    addTearDown(app.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder(valueListenable: app, builder: (_, w, _) => w),
      ),
    );
    await tester.pump();
    if (active == null) {
      final rest = rows(withGone: false);
      controller.collection = rest;
      app.value = list(rest);
      await tester.pump();
    }
    await tester.sendKeyEvent(
      i['direction'] == 'down'
          ? LogicalKeyboardKey.pageDown
          : LogicalKeyboardKey.pageUp,
    );
    await tester.pumpAndSettle();
    final selected = controller.firstSelectedValue;
    return selected == null ? null : int.parse(selected);
  });

  runWidgetSuite('collections/reorder', (tester, i) async {
    _view(tester, const Size(800, 800));
    final count = i['count']! as int;
    final collection = Oito2ListCollection([
      for (var n = 0; n < count; n++) 'row $n',
    ]);
    final controller = Oito2SelectionController(collection: collection);
    addTearDown(controller.dispose);
    int? result;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SizedBox(
            height: 400,
            child: Oito2VirtualList<String>(
              collection: collection,
              controller: controller,
              itemExtent: 40,
              onReorder: (_, to) => result = to,
            ),
          ),
        ),
      ),
    );
    final gap = i['gap']! as int;
    final beside = tester.getCenter(
      find.text('row ${gap < count ? gap : count - 1}'),
    );
    await _drag(
      tester,
      tester.getCenter(find.text('row ${i['from']}')),
      beside + Offset(0, gap < count ? -12 : 12),
    );
    return result;
  });

  runWidgetSuite('widgets/visible-columns', (tester, i) async {
    _view(tester, const Size(1000, 400));
    final ids = (i['columns']! as List).cast<String>();
    await tester.pumpWidget(_app(Scaffold(body: _columnsWidget(i))));
    return _shownColumns(tester, ids);
  });

  // The table and the tree move their columns through this function.
  runWidgetSuite('widgets/column-move', (tester, i) async {
    _view(tester, const Size(1000, 400));
    final ids = (i['columns']! as List).cast<String>();
    Future<List<String>> shown(Map<String, Object?> input) async {
      await tester.pumpWidget(_app(Scaffold(body: _columnsWidget(input))));
      return _shownColumns(tester, ids);
    }

    return moveTableColumn(
      order: await shown({...i, 'hidden': const <String>[]}),
      shown: await shown(i),
      pinned: i['pinned']! as int,
      firstFixed: i['firstColumnFixed']! as bool,
      id: i['column']! as String,
      gap: i['gap']! as int,
    );
  });

  runWidgetSuite('layout/divider-drag', (tester, i) async {
    _view(tester, const Size(2000, 400));
    final size = number(i['size']);
    final max = i['max'] == null ? null : number(i['max']);
    const paneKey = Key('pane');
    final double edge;
    if (max == null) {
      // Only a table column has no largest size.
      final rows = Oito2ListCollection(['row']);
      final controller = Oito2SelectionController(collection: rows);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Oito2DataTable<String>(
              collection: rows,
              controller: controller,
              columns: [
                Oito2TableColumn(
                  id: 'a',
                  label: 'a',
                  resizable: true,
                  width: Oito2ColumnWidth.fixed(size),
                  cellBuilder: (_, _) => const SizedBox.expand(key: paneKey),
                ),
              ],
            ),
          ),
        ),
      );
      // The handle is 8 pixels wide, at the end of the header cell.
      edge = tester.getTopLeft(find.text('a')).dx + size - 4;
    } else {
      const extent = 1001.0;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: extent,
                child: Oito2Splitter(
                  panes: [
                    Oito2SplitterPane(
                      initialFraction: size / (extent - 1),
                      minSize: number(i['min']),
                      maxSize: max,
                      child: const SizedBox.expand(key: paneKey),
                    ),
                    const Oito2SplitterPane(minSize: 0, child: SizedBox()),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      edge = size;
    }
    double shown() => tester.getSize(find.byKey(paneKey)).width;

    // A table cell is as wide as its column less the padding.
    final padding = size - shown();
    final gesture = await tester.startGesture(
      Offset(edge, max == null ? 10 : 200),
      kind: PointerDeviceKind.mouse,
    );
    // Passes the drag slop and comes back, so every movement counts.
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    final sizes = <double>[];
    for (final move in i['moves']! as List) {
      await gesture.moveBy(Offset(number(move), 0));
      await tester.pump();
      sizes.add(shown() + padding);
    }
    await gesture.up();
    await tester.pumpAndSettle();
    return sizes;
  });

  runSuite('widgets/tour-placement', (i) {
    Size size(Object? json) => switch (json) {
      {'width': final num w, 'height': final num h} => Size(
        w.toDouble(),
        h.toDouble(),
      ),
      _ => throw ArgumentError.value(json, 'size'),
    };
    final target = i['target']! as Map<String, Object?>;
    final (:side, :offset) = Oito2Tour.placeCard(
      available: size(i['available']),
      target:
          Offset(number(target['left']), number(target['top'])) & size(target),
      card: size(i['card']),
      placement: Oito2PopoverPlacement.values.byName(i['placement']! as String),
      textDirection: i['rightToLeft']! as bool
          ? TextDirection.rtl
          : TextDirection.ltr,
    );
    return {
      'side': switch (side) {
        AxisDirection.up => 'top',
        AxisDirection.down => 'bottom',
        AxisDirection.left => 'left',
        AxisDirection.right => 'right',
        null => null,
      },
      'left': offset.dx,
      'top': offset.dy,
    };
  });
  test('widgets/tour-placement: the distances are the constants', () {
    expect(Suite.load('widgets/tour-placement').constants, {
      'gap': Oito2Tour.cardGap,
      'margin': Oito2Tour.cardMargin,
    });
  });

  runWidgetSuite(
    'adaptation/component-form',
    (tester, i) => _formOf(
      tester,
      i['component']! as String,
      number(i['width']),
      touch: i['usesTouchInput']! as bool,
    ),
  );
  test('adaptation/component-form: the limits are the constants', () {
    expect(Suite.load('adaptation/component-form').constants, {
      'compactBreakpoint': Oito2Layout.compactBreakpoint,
      'drawerBreakpoint': Oito2Layout.drawerBreakpoint,
      'paginationCompactWidth': Oito2Layout.paginationCompactWidth,
      'propertyListStackedWidth': Oito2Layout.propertyListStackedWidth,
      'commandSearchMinWidth': Oito2Layout.commandSearchMinWidth,
      'accountSwitcherCompactWidth': Oito2Layout.accountSwitcherCompactWidth,
    });
  });

  runWidgetSuite('adaptation/sheet-size', (tester, i) async {
    _view(tester, Size(number(i['windowWidth']), number(i['windowHeight'])));
    const key = Key('content');
    final bottom = i['side'] == 'bottom';
    late BuildContext context;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showOito2Sheet<void>(
      context,
      side: bottom ? Oito2SheetSide.bottom : Oito2SheetSide.end,
      size: (i['size'] as num?)?.toDouble(),
      // Taller than any window, so the sheet takes its largest height.
      builder: (_) => const SizedBox(key: key, height: 5000),
    ).ignore();
    await tester.pumpAndSettle();
    final sheet = tester.getSize(
      find.ancestor(of: find.byKey(key), matching: find.byType(Material)).first,
    );
    return {'width': sheet.width, 'maxHeight': sheet.height};
  });
  test('adaptation/sheet-size: the measures are the constants', () {
    expect(Suite.load('adaptation/sheet-size').constants, {
      'sheetWidth': Oito2Layout.sheetWidth,
      'sheetMaxWidth': Oito2Layout.sheetMaxWidth,
      'sheetMinMargin': Oito2Layout.sheetMinMargin,
    });
  });
}
