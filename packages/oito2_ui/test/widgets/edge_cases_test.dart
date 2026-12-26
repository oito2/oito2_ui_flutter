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

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

/// Holds a value of type [T] and rebuilds [builder] when it changes.
class _Host<T> extends StatefulWidget {
  const _Host({super.key, required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<_Host<T>> {
  late T value = widget.initial;

  void set(T next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (v) => setState(() => value = v));
}

/// An inherited text read by the popover content.
class _Marker extends InheritedWidget {
  const _Marker({required this.value, required super.child});

  final String value;

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Marker>()!.value;

  @override
  bool updateShouldNotify(_Marker oldWidget) => value != oldWidget.value;
}

/// Provides a [_Marker] above the same [child] instance, so changing the
/// marker doesn't rebuild the child.
class _MarkerHost extends StatefulWidget {
  const _MarkerHost({super.key, required this.child});

  final Widget child;

  @override
  State<_MarkerHost> createState() => _MarkerHostState();
}

class _MarkerHostState extends State<_MarkerHost> {
  String value = 'one';

  void set(String next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) =>
      _Marker(value: value, child: widget.child);
}

/// Sends a key down, two repeats and a key up of [key], settling after
/// each.
Future<void> _holdKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(key);
  await tester.pumpAndSettle();
  await tester.sendKeyRepeatEvent(key);
  await tester.pumpAndSettle();
  await tester.sendKeyRepeatEvent(key);
  await tester.pumpAndSettle();
  await tester.sendKeyUpEvent(key);
  await tester.pumpAndSettle();
}

/// Mocks the platform channel and records each text written to the
/// clipboard in the returned list.
List<String?> _recordClipboard(WidgetTester tester) {
  final writes = <String?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        writes.add((call.arguments as Map)['text'] as String?);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return writes;
}

/// The rows of a column drag test.
final _files = Oito2ListCollection(const [
  ('a.txt', 'Text'),
  ('b.png', 'Image'),
], valueOf: (f) => f.$1);

/// The columns of a column drag test.
final _columns = <Oito2TableColumn<(String, String)>>[
  const Oito2TableColumn(
    id: 'name',
    label: 'Name',
    width: Oito2ColumnWidth.fixed(150),
  ),
  Oito2TableColumn(
    id: 'kind',
    label: 'Kind',
    width: const Oito2ColumnWidth.fixed(150),
    cellBuilder: (context, f) => Text(f.$2),
  ),
];

void main() {
  testWidgets('Oito2ColorDisk shows the ring of a selected transparent '
      'color', (tester) async {
    await pumpOito2(
      tester,
      const Center(
        child: Oito2ColorDisk(
          color: Color(0x00FF0000),
          selected: true,
          label: 'Clear',
          onPressed: null,
        ),
      ),
    );
    final ring = tester.widget<Container>(
      find.descendant(
        of: find.byType(Oito2ColorDisk),
        matching: find.byType(Container),
      ),
    );
    final border = (ring.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color.a, greaterThan(0));
  });

  testWidgets('Oito2AngleSlider ends the change when the tap is canceled', (
    tester,
  ) async {
    final ends = <double>[];
    await pumpOito2(
      tester,
      Center(
        child: _Host<double>(
          initial: 0,
          builder: (value, set) => Oito2AngleSlider(
            value: value,
            onChanged: set,
            onChangeEnd: ends.add,
            size: 100,
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(Oito2AngleSlider));
    final gesture = await tester.startGesture(
      rect.centerRight - const Offset(5, 0),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.cancel();
    await tester.pump();
    expect(ends, [90]);
  });

  testWidgets('Oito2DatePicker field resolves its cursor by state', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          child: Oito2DatePicker(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            onChanged: null,
          ),
        ),
      ),
    );
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byType(Oito2DatePicker),
        matching: find.byType(TextField),
      ),
    );
    expect(field.mouseCursor, WidgetStateMouseCursor.clickable);
  });

  testWidgets('Oito2Calendar drops a half-picked range when the selected '
      'range changes', (tester) async {
    final picked = <DateTimeRange>[];
    final host = GlobalKey<_HostState<DateTimeRange?>>();
    await pumpOito2(
      tester,
      Center(
        child: _Host<DateTimeRange?>(
          key: host,
          initial: null,
          builder: (value, set) => Oito2Calendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            initialMonth: DateTime(2026, 3),
            selectedRange: value,
            onRangeSelected: picked.add,
          ),
        ),
      ),
    );
    await tester.tap(find.text('20'));
    await tester.pump();
    host.currentState!.set(
      DateTimeRange(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 3)),
    );
    await tester.pump();
    await tester.tap(find.text('25'));
    await tester.pump();
    expect(picked, isEmpty);
  });

  testWidgets('Oito2ExpansionPanel with collapseOnExpand opens the lowest '
      'initial section', (tester) async {
    await pumpOito2(
      tester,
      const Oito2ExpansionPanel(
        headers: [Text('Zero'), Text('One'), Text('Two')],
        initiallyExpanded: {2, 0},
        children: [Text('Body 0'), Text('Body 1'), Text('Body 2')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Body 0'), findsOneWidget);
    expect(find.text('Body 2'), findsNothing);
  });

  group('oito2JsonTree', () {
    test('a map inside itself is a leaf', () {
      final map = <String, Object?>{'name': 'x'};
      map['self'] = map;
      final tree = oito2JsonTree(map);
      expect(tree.values, [r'$', r'$.name', r'$.self']);
      expect(tree.find(r'$.self')!.isBranch, isFalse);
    });

    test('lists nested past the depth limit end in a leaf', () {
      Object? data = 1;
      for (var i = 0; i < 300; i++) {
        data = [data];
      }
      final tree = oito2JsonTree(data);
      final last = tree.flatten().last.node;
      expect(last.isBranch, isFalse);
      expect(last.data!.value, isA<List<Object?>>());
    });
  });

  testWidgets('Oito2HoverCard lets Escape reach the focused widget', (
    tester,
  ) async {
    var escapes = 0;
    await pumpOito2(
      tester,
      Column(
        children: [
          Focus(
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.escape) {
                escapes++;
              }
              return KeyEventResult.ignored;
            },
            child: const SizedBox(width: 10, height: 10),
          ),
          Oito2HoverCard(
            cardBuilder: (_) => const Text('Card'),
            child: const Text('Name'),
          ),
        ],
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(900, 500));
    await mouse.moveTo(tester.getCenter(find.text('Name')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Card'), findsOneWidget);
    final handled = await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Card'), findsNothing);
    expect(escapes, 1);
    // Nothing handled the key, so it goes on to the platform.
    expect(handled, isFalse);
  });

  testWidgets('a held Enter toggles an Oito2PanedView pane once', (
    tester,
  ) async {
    final requests = <bool>[];
    await pumpOito2(
      tester,
      _Host<bool>(
        initial: false,
        builder: (collapsed, set) => Oito2PanedView(
          initialPaneSize: 300,
          minPaneSize: 200,
          minPageSize: 400,
          collapsed: collapsed,
          onCollapsedChanged: (value) {
            requests.add(value);
            set(value);
          },
          pane: const SizedBox.expand(),
          page: const SizedBox.expand(),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _holdKey(tester, LogicalKeyboardKey.enter);
    expect(requests, [true]);
  });

  group('showOito2Sheet', () {
    Future<void> open(
      WidgetTester tester, {
      bool dismissible = true,
      List<double>? snapPoints,
    }) async {
      await pumpOito2(
        tester,
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showOito2Sheet<void>(
                context,
                side: snapPoints == null
                    ? Oito2SheetSide.end
                    : Oito2SheetSide.bottom,
                dismissible: dismissible,
                snapPoints: snapPoints,
                builder: (context) => const Oito2Sheet(
                  title: Text('Sheet'),
                  child: SizedBox(height: 40),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    testWidgets('a sheet that is not dismissible ignores Escape', (
      tester,
    ) async {
      await open(tester, dismissible: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
    });

    testWidgets('a held Enter on the snap handle moves one snap point', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, snapPoints: const [0.3, 0.6, 0.9]);
      final resize = find.bySemanticsLabel('Resize sheet');
      expect(tester.getSemantics(resize).value, '30%');
      Focus.of(
        tester.element(
          find.descendant(of: resize, matching: find.byType(GestureDetector)),
        ),
      ).requestFocus();
      await tester.pump();
      await _holdKey(tester, LogicalKeyboardKey.enter);
      expect(tester.getSemantics(resize).value, '60%');
      handle.dispose();
    });
  });

  group('Oito2Popover', () {
    testWidgets('open content follows an inherited value it reads', (
      tester,
    ) async {
      final host = GlobalKey<_MarkerHostState>();
      final controller = Oito2PopoverController();
      addTearDown(controller.dispose);
      var anchorBuilds = 0;
      await pumpOito2(
        tester,
        Center(
          child: _MarkerHost(
            key: host,
            child: Oito2Popover(
              controller: controller,
              builder: (context, _) {
                anchorBuilds++;
                return const Text('Anchor');
              },
              popoverBuilder: (context, _) => Text(_Marker.of(context)),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('one'), findsOneWidget);
      final builds = anchorBuilds;
      host.currentState!.set('two');
      await tester.pumpAndSettle();
      expect(anchorBuilds, builds);
      expect(find.text('two'), findsOneWidget);
    });

    testWidgets('removed while open gives the focus back', (tester) async {
      final controller = Oito2PopoverController();
      addTearDown(controller.dispose);
      final before = FocusNode();
      addTearDown(before.dispose);
      var shown = true;
      late StateSetter update;
      await pumpOito2(
        tester,
        FocusScope(
          child: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Column(
                children: [
                  Focus(focusNode: before, child: const Text('Before')),
                  if (shown)
                    Oito2Popover(
                      controller: controller,
                      builder: (context, _) => const Text('Anchor'),
                      popoverBuilder: (context, _) =>
                          TextButton(onPressed: () {}, child: const Text('In')),
                    ),
                ],
              );
            },
          ),
        ),
      );
      before.requestFocus();
      await tester.pump();
      controller.open();
      await tester.pumpAndSettle();
      expect(before.hasFocus, isFalse);
      update(() => shown = false);
      await tester.pumpAndSettle();
      expect(before.hasFocus, isTrue);
    });
  });

  testWidgets('Oito2Sidebar keeps the state of sections that share a '
      'title apart', (tester) async {
    await pumpOito2(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          height: 600,
          child: Oito2Sidebar(
            selected: null,
            onSelected: (_) {},
            sections: const [
              Oito2SidebarSection(
                title: 'Folders',
                collapsible: true,
                items: [
                  Oito2SidebarItem(
                    id: 'a',
                    icon: Icon(LucideIcons.folder),
                    label: 'Work',
                  ),
                ],
              ),
              Oito2SidebarSection(
                title: 'Folders',
                collapsible: true,
                items: [
                  Oito2SidebarItem(
                    id: 'b',
                    icon: Icon(LucideIcons.folder),
                    label: 'Home',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Folders').first);
    await tester.pump();
    expect(find.text('Work'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Oito2Sidebar collapses a collapsible footer on its own', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          height: 600,
          child: Oito2Sidebar(
            selected: null,
            onSelected: (_) {},
            sections: const [
              Oito2SidebarSection(
                items: [
                  Oito2SidebarItem(
                    id: 'a',
                    icon: Icon(LucideIcons.house),
                    label: 'Home',
                  ),
                ],
              ),
            ],
            footer: const Oito2SidebarSection(
              title: 'More',
              collapsible: true,
              items: [
                Oito2SidebarItem(
                  id: 'b',
                  icon: Icon(LucideIcons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Oito2TagsField reset clears the text not yet added', (
    tester,
  ) async {
    final form = Oito2FormController();
    addTearDown(form.dispose);
    var tags = <String>['a'];
    await pumpOito2(
      tester,
      Oito2Form(
        controller: form,
        child: SizedBox(
          width: 400,
          child: StatefulBuilder(
            builder: (context, setState) => Oito2TagsField(
              labelText: 'Tags',
              tags: tags,
              onChanged: (value) => setState(() => tags = value),
            ),
          ),
        ),
      ),
    );
    final input = find.descendant(
      of: find.byType(Oito2TagsField),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, 'draft');
    await tester.pump();
    form.reset();
    await tester.pump();
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
  });

  group('Oito2WeekScheduleGrid', () {
    const values = [
      Oito2ScheduleValue(value: 0, label: 'Off', type: Oito2InfoType.success),
    ];

    testWidgets('the hour header grows with the text scale', (tester) async {
      Future<double> headerHeight(double scale) async {
        await pumpOito2(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 900,
                  child: Oito2WeekScheduleGrid<int>(
                    values: values,
                    schedule: List.filled(7 * 24, 0),
                  ),
                ),
              ),
            ),
          ),
        );
        final header = find
            .ancestor(
              of: find.byType(PositionedDirectional).first,
              matching: find.byType(SizedBox),
            )
            .first;
        return tester.widget<SizedBox>(header).height!;
      }

      final normal = await headerHeight(1);
      final large = await headerHeight(2);
      expect(large, closeTo(normal * 2, 0.01));
    });

    test('refuses a minimum cell width of zero', () {
      expect(
        () => Oito2WeekScheduleGrid<int>(
          values: values,
          schedule: List.filled(7 * 24, 0),
          minCellWidth: 0,
        ),
        throwsAssertionError,
      );
    });
  });

  group('Oito2Tour', () {
    testWidgets('ArrowRight on the last step stays there', (tester) async {
      final controller = Oito2TourController(
        steps: const [
          Oito2TourStep(title: 'First'),
          Oito2TourStep(title: 'Last'),
        ],
      );
      addTearDown(controller.dispose);
      final finished = <bool>[];
      await pumpOito2(
        tester,
        Oito2Tour(
          controller: controller,
          onFinished: finished.add,
          child: const SizedBox.expand(),
        ),
      );
      controller.start(1);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(controller.index, 1);
      expect(find.text('Last'), findsOneWidget);
      expect(finished, isEmpty);
    });

    testWidgets('removed while showing gives the focus back', (tester) async {
      final controller = Oito2TourController(
        steps: const [Oito2TourStep(title: 'Only')],
      );
      addTearDown(controller.dispose);
      final before = FocusNode();
      addTearDown(before.dispose);
      var shown = true;
      late StateSetter update;
      await pumpOito2(
        tester,
        FocusScope(
          child: StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Column(
                children: [
                  Focus(focusNode: before, child: const Text('Before')),
                  Expanded(
                    child: shown
                        ? Oito2Tour(
                            controller: controller,
                            child: const SizedBox.expand(),
                          )
                        : const SizedBox.expand(),
                  ),
                ],
              );
            },
          ),
        ),
      );
      before.requestFocus();
      await tester.pump();
      controller.start();
      await tester.pumpAndSettle();
      expect(before.hasFocus, isFalse);
      update(() => shown = false);
      await tester.pumpAndSettle();
      expect(before.hasFocus, isTrue);
    });

    testWidgets('a new controller reports the result of the tour shown', (
      tester,
    ) async {
      final shown = Oito2TourController(
        steps: const [
          Oito2TourStep(title: 'One'),
          Oito2TourStep(title: 'Two'),
        ],
      );
      final done = Oito2TourController(
        steps: const [Oito2TourStep(title: 'Done before')],
      );
      addTearDown(shown.dispose);
      addTearDown(done.dispose);
      done
        ..start()
        ..next();
      expect(done.completed, isTrue);
      final finished = <bool>[];
      Widget view(Oito2TourController controller) => Oito2Tour(
        controller: controller,
        onFinished: finished.add,
        child: const SizedBox.expand(),
      );
      await pumpOito2(tester, view(shown));
      shown.start();
      await tester.pumpAndSettle();
      await pumpOito2(tester, view(done));
      await tester.pumpAndSettle();
      expect(finished, [false]);
    });
  });

  testWidgets('Oito2Splitter clamps the panes to new limits', (tester) async {
    const first = ValueKey('first');
    Widget view(double minSize) => Center(
      child: SizedBox(
        width: 600,
        height: 200,
        child: Oito2Splitter(
          panes: [
            Oito2SplitterPane(
              minSize: minSize,
              child: const SizedBox.expand(key: first),
            ),
            const Oito2SplitterPane(child: SizedBox.expand()),
          ],
        ),
      ),
    );
    await pumpOito2(tester, view(48));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(first)).width, lessThan(400));
    await pumpOito2(tester, view(400));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(first)).width, greaterThanOrEqualTo(400));
  });

  testWidgets('Oito2ShortcutsHelpView gives rows sharing an id their own '
      'focus nodes', (tester) async {
    await pumpOito2(
      tester,
      SingleChildScrollView(
        child: Oito2ShortcutsHelpView(
          commands: [
            Oito2Command(
              id: 'dup',
              label: 'First',
              shortcut: Oito2Shortcut.parse('Mod+1'),
              onInvoke: () {},
            ),
            Oito2Command(
              id: 'dup',
              label: 'Second',
              shortcut: Oito2Shortcut.parse('Mod+2'),
              onInvoke: () {},
            ),
          ],
        ),
      ),
    );
    final nodes = tester
        .widgetList<Focus>(
          find.byWidgetPredicate(
            (w) => w is Focus && w.focusNode?.debugLabel == 'Shortcut dup',
          ),
        )
        .map((f) => f.focusNode)
        .toList();
    expect(nodes, hasLength(2));
    expect(nodes.toSet(), hasLength(2));
  });

  test('Oito2Format.bytes refuses negative fraction digits', () {
    expect(
      () => Oito2Format().bytes(1, fractionDigits: -1),
      throwsAssertionError,
    );
  });

  testWidgets('a column drag lets keys other than Escape through', (
    tester,
  ) async {
    final controller = Oito2SelectionController(collection: _files);
    addTearDown(controller.dispose);
    final other = FocusNode();
    addTearDown(other.dispose);
    final keys = <LogicalKeyboardKey>[];
    await pumpOito2(
      tester,
      Column(
        children: [
          Focus(
            focusNode: other,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) keys.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: const SizedBox(height: 10),
          ),
          SizedBox(
            width: 600,
            height: 300,
            child: Oito2DataTable<(String, String)>(
              collection: _files,
              controller: controller,
              columns: _columns,
              semanticLabel: 'Files',
              onColumnsReordered: (_) {},
            ),
          ),
        ],
      ),
    );
    final from = tester.getCenter(find.text('Kind'));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: from);
    await gesture.down(from);
    await tester.pump();
    await gesture.moveBy(const Offset(10, 0));
    await tester.pump();
    await gesture.moveTo(tester.getTopLeft(find.text('Name')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('oito2-column-drop-line')),
      findsOneWidget,
    );
    other.requestFocus();
    await tester.pump();
    final handled = await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.pump();
    expect(keys, [LogicalKeyboardKey.keyA]);
    // Nothing handled the key, so it goes on to the platform.
    expect(handled, isFalse);
    await gesture.up();
    await gesture.removePointer();
    await tester.pump();
  });

  testWidgets('Oito2CopyField empties the clipboard 60 s after copying a '
      'secret', (tester) async {
    final writes = _recordClipboard(tester);
    Widget field({required bool obscure}) => Center(
      child: SizedBox(
        width: 300,
        child: Oito2CopyField(
          key: ValueKey(obscure),
          value: 'secret',
          obscure: obscure,
        ),
      ),
    );
    await pumpOito2(tester, field(obscure: false));
    await tester.tap(find.byTooltip('Copy'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 61));
    expect(writes, ['secret']);

    await pumpOito2(tester, field(obscure: true));
    await tester.tap(find.byTooltip('Copy'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 59));
    expect(writes, ['secret', 'secret']);
    await tester.pump(const Duration(seconds: 1));
    expect(writes, ['secret', 'secret', '']);
    await tester.pumpAndSettle();
  });

  testWidgets('Oito2PasswordField hides a shown password in the background', (
    tester,
  ) async {
    addTearDown(() {
      final binding = tester.binding;
      if (binding.lifecycleState == AppLifecycleState.hidden) {
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      }
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    await pumpOito2(
      tester,
      const Center(
        child: SizedBox(
          width: 300,
          child: Oito2PasswordField(labelText: 'Password'),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byTooltip('Show password'), findsOneWidget);
  });

  group('Oito2NumberEntry', () {
    testWidgets('a new value keeps the text being typed', (tester) async {
      final host = GlobalKey<_HostState<double>>();
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 220,
            child: _Host<double>(
              key: host,
              initial: 5,
              builder: (value, set) =>
                  Oito2NumberEntry(value: value, onChanged: set),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '42');
      await tester.pump();
      host.currentState!.set(7);
      await tester.pump();
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('new limits report the value moved inside', (tester) async {
      final changes = <double>[];
      Widget view(double max) => Center(
        child: SizedBox(
          width: 220,
          child: Oito2NumberEntry(
            value: 5,
            min: 0,
            max: max,
            onChanged: changes.add,
          ),
        ),
      );
      await pumpOito2(tester, view(10));
      await pumpOito2(tester, view(3));
      await tester.pump();
      expect(changes, [3]);
    });
  });

  testWidgets('Oito2DateTimeEntry required also checks the time', (
    tester,
  ) async {
    final form = Oito2FormController();
    addTearDown(form.dispose);
    await pumpOito2(
      tester,
      Oito2Form(
        controller: form,
        child: SizedBox(
          width: 400,
          child: Oito2DateTimeEntry(
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            required: true,
          ),
        ),
      ),
    );
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsNWidgets(2));
  });

  testWidgets('Oito2EditableLabel submits an empty text', (tester) async {
    final submitted = <String>[];
    await pumpOito2(
      tester,
      Center(
        child: Oito2EditableLabel(text: 'Notes', onSubmitted: submitted.add),
      ),
    );
    await tester.tap(find.text('Notes'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(submitted, ['']);
  });

  testWidgets('the unsaved changes dialog orders Discard, Keep editing, '
      'Save', (tester) async {
    await pumpOito2(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              showOito2UnsavedChangesDialog(context, canSave: true),
          child: const Text('Ask'),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    final discard = tester.getCenter(find.text('Discard')).dx;
    final keep = tester.getCenter(find.text('Keep editing')).dx;
    final save = tester.getCenter(find.text('Save')).dx;
    expect(discard, lessThan(keep));
    expect(keep, lessThan(save));
    expect(
      Focus.of(tester.element(find.text('Keep editing'))).hasFocus,
      isTrue,
    );
  });
}
