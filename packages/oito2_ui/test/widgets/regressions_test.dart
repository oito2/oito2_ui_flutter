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

import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_test_utils/oito2_ui_test_utils.dart';

import '../support/pump.dart';

/// Holds a value of type [T] and rebuilds [builder] when it changes.
class _Host<T> extends StatefulWidget {
  const _Host({required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<_Host<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

/// Whether the focus ring of the closest [Oito2FocusBorder] around
/// [finder] shows.
bool _ringShown(WidgetTester tester, Finder finder) {
  final border = find
      .ancestor(of: finder, matching: find.byType(Oito2FocusBorder))
      .first;
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: border, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as BoxDecoration).border != null;
}

/// The width of the border of the day cell that shows [day].
double _dayBorder(WidgetTester tester, String day) {
  final cell = tester.widget<Container>(
    find.ancestor(of: find.text(day), matching: find.byType(Container)).first,
  );
  final border = (cell.decoration! as BoxDecoration).border as Border?;
  return border?.top.width ?? 0;
}

/// Presses Tab until the day cell of [day] shows the focus ring, at most
/// ten times.
Future<void> _tabToDay(WidgetTester tester, String day) async {
  for (var i = 0; i < 10; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    if (_dayBorder(tester, day) == Oito2Sizes.focusBorderWidth) return;
  }
  fail('The calendar grid never took the focus.');
}

/// Presses the primary mouse button at [location], which turns the
/// keyboard modality off.
Future<void> _click(WidgetTester tester, Offset location) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: location);
  await mouse.down(location);
  await mouse.up();
  await mouse.removePointer();
  await tester.pump();
}

void main() {
  _valueTextTests();

  testWidgets('the segment group marker follows a reordered selection', (
    tester,
  ) async {
    // Segments that look the same, so the swap lays nothing out again.
    const alpha = Oito2Segment(value: 'a', label: Text('Same'));
    const b = Oito2Segment(value: 'b', label: Text('Same'));
    await pumpOito2(
      tester,
      Center(
        child: _Host<bool>(
          initial: false,
          builder: (reordered, set) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Oito2SegmentGroup<String>(
                segments: reordered ? const [b, alpha] : const [alpha, b],
                selected: 'b',
                onChanged: (_) {},
              ),
              TextButton(onPressed: () => set(true), child: const Text('swap')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('swap'));
    await tester.pumpAndSettle();
    final marker = tester.getRect(
      find.descendant(
        of: find.byType(AnimatedPositioned),
        matching: find.byType(DecoratedBox),
      ),
    );
    // The selected segment is now the first one.
    expect(marker.contains(tester.getCenter(find.text('Same').first)), isTrue);
  });

  testWidgets('progress that is not a number reads as 0%', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOito2(
      tester,
      const Center(
        child: SizedBox(
          width: 200,
          child: Oito2LinearProgressIndicator(value: 0 / 0),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(Oito2LinearProgressIndicator)).value,
      '0%',
    );
    handle.dispose();
  });

  testWidgets('a held Enter picks one day in a range calendar', (tester) async {
    final ranges = <DateTimeRange>[];
    await pumpOito2(
      tester,
      Center(
        child: Oito2Calendar(
          firstDate: DateTime(2026),
          lastDate: DateTime(2026, 12, 31),
          currentDate: DateTime(2026, 6, 15),
          initialMonth: DateTime(2026, 6),
          onRangeSelected: ranges.add,
        ),
      ),
    );
    await _tabToDay(tester, '15');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(ranges, isEmpty);
  });

  testWidgets('the alert stack collapses once every alert fits', (
    tester,
  ) async {
    Oito2Alert alert(String id) => Oito2Alert(
      key: ValueKey(id),
      type: Oito2InfoType.information,
      title: Text(id),
    );
    await pumpOito2(
      tester,
      _Host<int>(
        initial: 3,
        builder: (count, set) => Column(
          children: [
            TextButton(onPressed: () => set(1), child: const Text('one')),
            TextButton(onPressed: () => set(3), child: const Text('three')),
            Oito2AlertStack(
              maxVisible: 2,
              alerts: [for (var i = 0; i < count; i++) alert('alert $i')],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(find.text('alert 2'), findsOneWidget);
    await tester.tap(find.text('one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('three'));
    await tester.pumpAndSettle();
    expect(find.text('alert 2'), findsNothing);
  });

  testWidgets('a countdown completes when it reaches zero, not a tick later', (
    tester,
  ) async {
    // A clock that falls 1 ms behind the timers once the countdown runs.
    final origin = tester.binding.clock.now();
    final start = DateTime(2026);
    DateTime now() {
      final elapsed = tester.binding.clock.now().difference(origin);
      return start.add(
        elapsed > Duration.zero
            ? elapsed - const Duration(milliseconds: 1)
            : elapsed,
      );
    }

    var done = false;
    final controller = Oito2TimerController(
      countdown: const Duration(milliseconds: 2500),
      now: now,
      onComplete: () => done = true,
    )..start();
    addTearDown(controller.dispose);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(done, isTrue);
    expect(controller.elapsed, const Duration(milliseconds: 2500));
  });
  testWidgets('a click on the arrow of a disabled branch does not open it', (
    tester,
  ) async {
    final controller = Oito2TreeController();
    addTearDown(controller.dispose);
    await pumpOito2(
      tester,
      SizedBox(
        width: 300,
        height: 400,
        child: Oito2TreeView(
          collection: Oito2TreeCollection<void>(const [
            Oito2TreeNode(
              value: 'locked',
              disabled: true,
              children: [Oito2TreeNode(value: 'locked/a.txt', label: 'a.txt')],
            ),
          ]),
          controller: controller,
        ),
      ),
    );
    await tester.tap(find.byType(AnimatedRotation).first);
    await tester.pumpAndSettle();
    expect(controller.isExpanded('locked'), isFalse);
  });

  testWidgets('the palette ring of high contrast hides after a click', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showOito2CommandPalette(
            context,
            commands: [
              Oito2Command(id: 'a', label: 'Open', onInvoke: () {}),
              Oito2Command(id: 'b', label: 'Close', onInvoke: () {}),
            ],
          ),
          child: const Text('Palette'),
        ),
      ),
      colors: Oito2ColorTheme.light(highContrast: true),
    );
    await tester.tap(find.text('Palette'));
    await tester.pumpAndSettle();
    BorderSide side() =>
        (tester.widget<ListTile>(find.byType(ListTile).first).shape!
                as RoundedRectangleBorder)
            .side;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(side(), isNot(BorderSide.none));
    await _click(tester, tester.getCenter(find.byType(TextField)));
    expect(side(), BorderSide.none);
  });

  test('a locale in any case keeps its region', () {
    expect(Oito2Format(locale: 'PT-PT').locale, 'pt_PT');
    expect(Oito2Format(locale: 'pt-br').locale, 'pt_BR');
  });

  testWidgets('the selected label of a navigation bar takes the emphasis', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
    FontWeight? weight(String label) => tester
        .renderObject<RenderParagraph>(
          find
              .descendant(of: find.text(label), matching: find.byType(RichText))
              .first,
        )
        .text
        .style
        ?.fontWeight;
    expect(weight('Home'), Oito2Typography.emphasisWeight);
    expect(weight('Starred'), isNot(Oito2Typography.emphasisWeight));
  });

  test('times accept a day period with spaces or dots', () {
    expect(
      Oito2TimeEntry.parseTime('9:30 p.m.'),
      const TimeOfDay(hour: 21, minute: 30),
    );
    expect(
      Oito2TimeEntry.parseTime('9:30 A M'),
      const TimeOfDay(hour: 9, minute: 30),
    );
  });

  testWidgets('a text segment is wider than a numeric one of the same length', (
    tester,
  ) async {
    // The test font draws every glyph as wide as the others.
    await tester.runAsync(loadGoldenFonts);
    await pumpOito2(
      tester,
      const Center(
        child: Oito2SegmentedEntry(
          segments: [
            Oito2EntrySegment(length: 3),
            Oito2EntrySegment(length: 3, numeric: false),
          ],
        ),
      ),
    );
    final fields = find.byType(TextField);
    expect(
      tester.getSize(fields.at(1)).width,
      greaterThan(tester.getSize(fields.at(0)).width),
    );
  });

  testWidgets('the item label shows in the first visible column', (
    tester,
  ) async {
    final files = Oito2ListCollection<String>(const ['a.txt']);
    final selection = Oito2SelectionController(collection: files);
    addTearDown(selection.dispose);
    await pumpOito2(
      tester,
      SizedBox(
        width: 400,
        height: 200,
        child: Oito2DataTable<String>(
          collection: files,
          controller: selection,
          hiddenColumns: const {'name'},
          columns: const [
            Oito2TableColumn<String>(id: 'name', label: 'Name'),
            Oito2TableColumn<String>(id: 'kind', label: 'Kind'),
          ],
        ),
      ),
    );
    expect(find.text('a.txt'), findsOneWidget);
  });

  test('JSON keys that read the same get their own paths', () {
    final tree = oito2JsonTree({1: 'number', '1': 'text'});
    final paths = [for (final node in tree.roots.single.children!) node.value];
    expect(paths.toSet(), hasLength(2));
  });

  testWidgets('a splitter announces the size its neighbor allows', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpOito2(
      tester,
      const SizedBox(
        width: 400,
        height: 200,
        child: Oito2Splitter(
          panes: [
            Oito2SplitterPane(initialFraction: 0.5, child: SizedBox()),
            Oito2SplitterPane(minSize: 190, child: SizedBox()),
          ],
        ),
      ),
    );
    final divider = find.bySemanticsLabel(RegExp('Resize'));
    final announced = tester.getSemantics(divider).increasedValue;
    tester
        .getSemantics(divider)
        .owner!
        .performAction(
          tester.getSemantics(divider).id,
          SemanticsAction.increase,
        );
    await tester.pump();
    expect(tester.getSemantics(divider).value, announced);
    handle.dispose();
  });

  testWidgets('the current step keeps that state when it has an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpOito2(
      tester,
      const Oito2Steps(
        current: 0,
        steps: [
          Oito2Step(title: 'Account', hasError: true),
          Oito2Step(title: 'Done'),
        ],
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel(RegExp('^Account')));
    expect(node.label, contains('Current'));
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });
  testWidgets('a sheet keeps the theme around the context that opens it', (
    tester,
  ) async {
    Color? primary;
    await pumpOito2(
      tester,
      Builder(
        builder: (context) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme
                .copyWith(primary: const Color(0xFFE91E63)),
          ),
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showOito2Sheet<void>(
                context,
                builder: (context) {
                  primary = Theme.of(context).colorScheme.primary;
                  return const Oito2Sheet(
                    title: Text('Sheet'),
                    child: SizedBox(height: 40),
                  );
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(primary, const Color(0xFFE91E63));
  });

  testWidgets('the context menu of a code entry pastes a code', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': '123456'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    String? code;
    await pumpOito2(
      tester,
      Center(child: Oito2PinEntry(onCompleted: (value) => code = value)),
    );
    await tester.tap(find.byType(TextField), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paste'));
    await tester.pumpAndSettle();
    expect(code, '123456');
  });

  testWidgets('a press that turns into a drag ends the angle change once', (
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
          ),
        ),
      ),
    );
    final dial = tester.getCenter(find.byType(Oito2AngleSlider));
    final gesture = await tester.startGesture(dial + const Offset(0, -40));
    await tester.pump(const Duration(milliseconds: 150));
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(const Offset(8, 4));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();
    expect(ends, hasLength(1));
  });

  testWidgets('removing the focused vertical tab is safe', (tester) async {
    await pumpOito2(
      tester,
      _Host<int>(
        initial: 2,
        builder: (count, set) => DefaultTabController(
          length: count,
          child: Column(
            children: [
              TextButton(onPressed: () => set(1), child: const Text('drop')),
              Expanded(
                child: Oito2VerticalTabBar(
                  tabs: [
                    for (var i = 0; i < count; i++)
                      Oito2Tab(label: Text('Tab $i')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    Focus.of(tester.element(find.text('Tab 1'))).requestFocus();
    await tester.pump();
    await tester.tap(find.text('drop'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a carousel rings only while it has the focus itself', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      const Oito2Carousel(
        height: 120,
        children: [
          ColoredBox(color: Color(0xFF2196F3)),
          SizedBox(),
        ],
      ),
    );
    final pages = find.byType(PageView);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ringShown(tester, pages), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ringShown(tester, pages), isFalse);
  });

  testWidgets('a tile does not ring while its trailing control has the focus', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Oito2Tile(
        title: const Text('Wi-Fi'),
        trailing: Oito2Switch(value: true, onChanged: (_) {}),
        onTap: () {},
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ringShown(tester, find.text('Wi-Fi')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_ringShown(tester, find.text('Wi-Fi')), isFalse);
  });

  testWidgets('a switch row of the appearance panel is one Tab stop', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      SingleChildScrollView(
        child: Oito2AppearancePanel(
          value: const Oito2AppearancePreferences(),
          onChanged: (_) {},
        ),
      ),
    );
    final switches = find.byType(Oito2Switch);
    expect(switches, findsWidgets);
    expect(
      find.ancestor(of: switches.first, matching: find.byType(ExcludeFocus)),
      findsWidgets,
    );
  });

  testWidgets('a step header shows the focus as the ring only', (tester) async {
    await pumpOito2(
      tester,
      Oito2Steps(
        current: 0,
        onStepTapped: (_) {},
        steps: const [
          Oito2Step(title: 'Account'),
          Oito2Step(title: 'Done'),
        ],
      ),
    );
    expect(
      tester.widget<InkWell>(find.byType(InkWell).first).focusColor,
      Colors.transparent,
    );
  });

  testWidgets('the brush of a schedule legend reads as a selection', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      SingleChildScrollView(
        child: SizedBox(
          width: 900,
          child: Oito2WeekScheduleGrid<int>(
            values: const [
              Oito2ScheduleValue(
                value: 0,
                label: 'Off',
                type: Oito2InfoType.success,
              ),
              Oito2ScheduleValue(
                value: 1,
                label: 'On',
                type: Oito2InfoType.warning,
              ),
            ],
            schedule: List.filled(7 * 24, 0),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final chip = tester.widget<Material>(
      find
          .ancestor(of: find.text('Off'), matching: find.byType(Material))
          .first,
    );
    expect((chip.shape! as OutlinedBorder).side.width, lessThan(2));
    expect(chip.color, isNot(Colors.transparent));
    expect(
      find.descendant(
        of: find
            .ancestor(of: find.text('Off'), matching: find.byType(Row))
            .first,
        matching: find.byIcon(LucideIcons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a date picker passes its current date to the calendar', (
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
            currentDate: DateTime(2026, 6, 15),
            value: DateTime(2026, 6, 10),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Oito2Calendar>(find.byType(Oito2Calendar)).currentDate,
      DateTime(2026, 6, 15),
    );
  });

  testWidgets('a toast description has an opaque color', (tester) async {
    final key = GlobalKey<Oito2ToasterState>();
    await pumpOito2(
      tester,
      Oito2Toaster(key: key, child: const SizedBox.expand()),
    );
    key.currentState!.show(
      const Oito2Toast(
        title: 'Saved',
        description: 'All files',
        duration: null,
      ),
    );
    await tester.pumpAndSettle();
    final style = tester.widget<Text>(find.text('All files')).style!;
    expect(style.color!.a, 1);
  });

  testWidgets('long end items of a status bar shrink to fit', (tester) async {
    await pumpOito2(
      tester,
      const Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 200,
          child: Oito2StatusBar(
            start: [Text('Ready')],
            end: [
              Text(
                'A very long status item that does not fit',
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the labels of slider marks grow with the text scale', (
    tester,
  ) async {
    Future<double> height(double scale) async {
      await pumpOito2(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  child: Oito2Slider(
                    value: 0.5,
                    onChanged: (_) {},
                    marks: const [
                      Oito2SliderMark(0, label: 'Low'),
                      Oito2SliderMark(1, label: 'High'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(Oito2Slider)).height;
    }

    final normal = await height(1);
    expect(await height(3), greaterThan(normal));
  });

  testWidgets('the clear button of a tags field is a field icon button', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      SizedBox(
        width: 300,
        child: Oito2TagsField(
          tags: const ['red'],
          clearable: true,
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'FieldIconButton',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the theme hover follows the hover opacity token', (
    tester,
  ) async {
    late ThemeData theme;
    await pumpOito2(
      tester,
      Builder(
        builder: (context) {
          theme = Theme.of(context);
          return const SizedBox();
        },
      ),
    );
    expect(theme.hoverColor.a, closeTo(Oito2Opacity.hover, 0.01));
  });

  testWidgets('an option button is as tall as the other controls', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Builder(
        builder: (context) {
          final theme = Theme.of(context);
          // Controls 32 pixels tall, as inside a title bar.
          final spacing = Oito2SpacingTheme.of(context)
              .copyWith(controlHeight: 32);
          return Theme(
            data: theme.copyWith(
              extensions: [...theme.extensions.values, spacing],
            ),
            child: Center(
              child: Oito2OptionButton(
                onPressed: () {},
                child: const Text('A'),
              ),
            ),
          );
        },
      ),
    );
    expect(tester.getSize(find.byType(OutlinedButton)), const Size.square(32));
  });

  testWidgets('progress reads its percentage as the locale writes it', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          locale: const Locale('de'),
          child: const Center(
            child: SizedBox(
              width: 200,
              child: Oito2LinearProgressIndicator(value: 0.5),
            ),
          ),
        ),
      ),
    );
    // German puts a no-break space before the percent sign.
    expect(find.semantics.byValue('50\u00a0%'), findsOneWidget);
  });

  testWidgets('the error of a password field has a style of its own', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Theme(
        data: Oito2Theme.light().copyWith(
          inputDecorationTheme: const InputDecorationThemeData(),
        ),
        child: const Center(
          child: SizedBox(
            width: 300,
            child: Oito2PasswordField(errorText: 'Too short'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await simulateKeyDownEvent(LogicalKeyboardKey.capsLock);
    await tester.pump();
    final text = tester.widget<Text>(find.text('Too short'));
    expect(text.style?.color, isNotNull);
  });
}

/// Localizations whose value texts differ from the catalog's, to tell which
/// text a widget uses.
class _MarkedLocalizations extends Oito2Localizations
    with Oito2StringsForwarder {
  const _MarkedLocalizations() : super('en');

  @override
  String get localeName => 'en';

  @override
  Oito2Strings get strings => const Oito2StringsEn();

  @override
  String labelledValue(String label, String value) => '$label = $value';

  @override
  String valueRange(String start, String end) => 'from $start to $end';
}

class _MarkedDelegate extends LocalizationsDelegate<Oito2Localizations> {
  const _MarkedDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Oito2Localizations> load(Locale locale) =>
      SynchronousFuture(const _MarkedLocalizations());

  @override
  bool shouldReload(_MarkedDelegate old) => false;
}

/// Wraps [child] in [_MarkedLocalizations].
Widget _marked(Widget child) => Builder(
  builder: (context) => Localizations.override(
    context: context,
    delegates: const [_MarkedDelegate()],
    child: child,
  ),
);

void _valueTextTests() {
  testWidgets('a property list row reads with the labelled value text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpOito2(
      tester,
      _marked(
        Oito2PropertyList(
          properties: const [Oito2Property(label: 'Size', value: '12 MB')],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Size = 12 MB'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the password strength reads with the labelled value text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpOito2(
      tester,
      _marked(
        const SizedBox(
          width: 300,
          child: Oito2PasswordField(showStrength: true),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'correct horse');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel(RegExp('^Password strength = ')), findsOne);
    semantics.dispose();
  });

  testWidgets('a range slider shows its ends with the value range text', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      _marked(
        SizedBox(
          width: 300,
          child: Oito2RangeSlider(
            values: const RangeValues(20, 80),
            max: 100,
            valueText: (v) => v.round().toString(),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('from 20 to 80'), findsOneWidget);
  });
}
