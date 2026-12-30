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
// The behavior of lists, dividers, the tour, the pagination and the panels
// when a click repeats, the pointer passes a limit or the room runs out.

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

const _android = Oito2Platform(
  targetPlatform: TargetPlatform.android,
  isWeb: false,
);

/// Gives the Portuguese texts of the catalog in any language.
class _PortugueseTexts extends LocalizationsDelegate<Oito2Localizations> {
  const _PortugueseTexts();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Oito2Localizations> load(Locale locale) =>
      Oito2Localizations.delegate.load(const Locale('pt', 'BR'));

  @override
  bool shouldReload(_PortugueseTexts old) => false;
}

/// Clicks [finder] twice in a row, holding Control when [control].
Future<void> _doubleClick(
  WidgetTester tester,
  Finder finder, {
  bool control = false,
}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

/// A tour with one step at [target], in a window of [size].
Future<Oito2TourController> _pumpTour(
  WidgetTester tester, {
  required Rect target,
  required Size size,
  String description = 'A short text.',
  Oito2PopoverPlacement placement = Oito2PopoverPlacement.bottom,
}) async {
  final key = GlobalKey();
  final controller = Oito2TourController(
    steps: [
      Oito2TourStep(
        title: 'Step',
        target: key,
        description: description,
        placement: placement,
        spotlightPadding: 0,
      ),
    ],
  );
  addTearDown(controller.dispose);
  await pumpOito2(
    tester,
    Oito2Tour(
      controller: controller,
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: target,
            child: SizedBox(key: key),
          ),
        ],
      ),
    ),
    size: size,
  );
  controller.start();
  await tester.pumpAndSettle();
  return controller;
}

/// The rectangle of the material that holds the tour card's texts.
Rect _tourCard(WidgetTester tester) => tester.getRect(
  find.ancestor(of: find.text('Step'), matching: find.byType(Material)).first,
);

void main() {
  group('double click', () {
    final rows = Oito2ListCollection(['one', 'two', 'three']);

    for (final virtual in [false, true]) {
      final name = virtual ? 'Oito2VirtualList' : 'Oito2ListBox';
      Future<(Oito2SelectionController, List<String>)> pumpList(
        WidgetTester tester,
        Oito2SelectionMode mode,
      ) async {
        final activated = <String>[];
        final controller = Oito2SelectionController(
          collection: rows,
          mode: mode,
          initialValues: const ['one'],
        );
        addTearDown(controller.dispose);
        await pumpOito2(
          tester,
          SizedBox(
            height: 300,
            child: virtual
                ? Oito2VirtualList<String>(
                    collection: rows,
                    controller: controller,
                    onActivate: activated.add,
                  )
                : Oito2ListBox<String>(
                    collection: rows,
                    controller: controller,
                    onActivate: activated.add,
                  ),
          ),
        );
        return (controller, activated);
      }

      testWidgets('$name activates once and ends selected', (tester) async {
        final (controller, activated) = await pumpList(
          tester,
          Oito2SelectionMode.single,
        );
        // The first click takes effect at once.
        await tester.tap(find.text('one'), kind: PointerDeviceKind.mouse);
        await tester.pump(const Duration(milliseconds: 50));
        expect(controller.selectedValues, isEmpty);
        await tester.tap(find.text('one'), kind: PointerDeviceKind.mouse);
        await tester.pump();
        expect(controller.selectedValues, ['one']);
        expect(activated, ['one']);
        // On another row the second click doesn't deselect it.
        await tester.pump(const Duration(seconds: 1));
        await _doubleClick(tester, find.text('two'));
        expect(controller.selectedValues, ['two']);
        expect(activated, ['one', 'two']);
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('$name keeps the other selected rows with Control', (
        tester,
      ) async {
        final (controller, activated) = await pumpList(
          tester,
          Oito2SelectionMode.multiple,
        );
        await _doubleClick(tester, find.text('three'), control: true);
        expect(controller.selectedValues, ['one', 'three']);
        await tester.pump(const Duration(seconds: 1));
        await _doubleClick(tester, find.text('one'), control: true);
        expect(controller.selectedValues, ['one', 'three']);
        expect(activated, ['three', 'one']);
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('a key between two clicks makes them two clicks', (
      tester,
    ) async {
      final activated = <String>[];
      final controller = Oito2SelectionController(collection: rows);
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          height: 300,
          child: Oito2ListBox<String>(
            collection: rows,
            controller: controller,
            onActivate: activated.add,
          ),
        ),
      );
      await tester.tap(find.text('two'), kind: PointerDeviceKind.mouse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.tap(find.text('two'), kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(seconds: 1));
      expect(activated, isEmpty);
    });

    testWidgets('Oito2TreeView keeps the other selected nodes with Control', (
      tester,
    ) async {
      final activated = <String>[];
      final controller = Oito2TreeController(
        selectionMode: Oito2SelectionMode.multiple,
        selected: const ['a'],
      );
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          height: 300,
          child: Oito2TreeView<Object?>(
            collection: Oito2TreeCollection(const [
              Oito2TreeNode(value: 'a', label: 'a'),
              Oito2TreeNode(value: 'b', label: 'b'),
            ]),
            controller: controller,
            onActivate: (node) => activated.add(node.value),
          ),
        ),
      );
      await _doubleClick(tester, find.text('b'), control: true);
      expect(controller.selected, {'a', 'b'});
      expect(activated, ['b']);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  testWidgets('a strip at its end leaves the wheel to the page', (
    tester,
  ) async {
    final page = ScrollController();
    final strip = ScrollController();
    addTearDown(page.dispose);
    addTearDown(strip.dispose);
    await pumpOito2(
      tester,
      ListView(
        controller: page,
        children: [
          SizedBox(
            height: 100,
            child: Oito2ScrollViewUndershoot(
              child: ListView(
                controller: strip,
                scrollDirection: Axis.horizontal,
                children: const [SizedBox(width: 1200, child: Text('strip'))],
              ),
            ),
          ),
          const SizedBox(height: 3000),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(100, 50)));
    Future<void> wheel(double dy) async {
      await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
      await tester.pump();
    }

    // A movement larger than the room left goes to the end, whole.
    await wheel(500);
    expect((strip.offset, page.offset), (200, 0));
    await wheel(30);
    expect((strip.offset, page.offset), (200, 30));
    await wheel(-50);
    expect((strip.offset, page.offset), (150, 30));
  });

  testWidgets('a splitter divider waits for the pointer at its limit', (
    tester,
  ) async {
    const pane = Key('pane');
    await pumpOito2(
      tester,
      const Oito2Splitter(
        panes: [
          Oito2SplitterPane(
            initialFraction: 0.2,
            minSize: 100,
            child: SizedBox.expand(key: pane),
          ),
          Oito2SplitterPane(child: SizedBox()),
        ],
      ),
      size: const Size(1001, 400),
    );
    double width() => tester.getSize(find.byKey(pane)).width;
    final gesture = await tester.startGesture(
      const Offset(200, 200),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(-150, 0));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(width(), 100);
    await gesture.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(width(), 130);
    await gesture.up();
    // A new drag starts from the size shown.
    final next = await tester.startGesture(
      const Offset(130, 200),
      kind: PointerDeviceKind.mouse,
    );
    await next.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(width(), 150);
    await next.up();
    await tester.pumpAndSettle();
  });

  group('Oito2Tour', () {
    testWidgets('takes a side with room for the card', (tester) async {
      // No room below nor above, and room at the end.
      const target = Rect.fromLTWH(50, 20, 100, 220);
      await _pumpTour(tester, target: target, size: const Size(900, 260));
      final card = _tourCard(tester);
      expect(card.left, greaterThan(target.right));
      expect(card.width, 320);
    });

    testWidgets('centers the card when it fits on no side', (tester) async {
      await _pumpTour(
        tester,
        target: const Rect.fromLTWH(10, 10, 380, 280),
        size: const Size(400, 300),
      );
      expect(_tourCard(tester).center, const Offset(200, 150));
    });

    testWidgets('scrolls a long text and keeps the buttons in view', (
      tester,
    ) async {
      final controller = await _pumpTour(
        tester,
        target: const Rect.fromLTWH(10, 10, 50, 50),
        size: const Size(400, 300),
        description: 'A long text. ' * 80,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.text('Done')).dy,
        lessThanOrEqualTo(292),
      );
      await tester.tap(find.text('Done'));
      expect(controller.completed, isTrue);
      await tester.pumpAndSettle();
    });
  });

  group('Oito2Pagination', () {
    testWidgets('the focus follows the activated page', (tester) async {
      var page = 1;
      await pumpOito2(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Oito2Pagination(
            page: page,
            pageCount: 20,
            onChanged: (next) => setState(() => page = next),
          ),
        ),
      );
      Focus.of(tester.element(find.text('5'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page, 5);
      expect(Focus.of(tester.element(find.text('5'))).hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page, 5);
    });

    // The counter shows exactly where the page buttons would overflow.
    for (final (name, platform, scale, page, count) in [
      ('pointer', testPlatform, 1.0, 3, 10),
      ('touch', _android, 1.0, 3, 10),
      ('large text', testPlatform, 2.0, 5, 10),
      ('large text on touch', _android, 2.0, 5, 10),
      ('large numbers', testPlatform, 1.0, 50000, 100000),
    ]) {
      testWidgets('shows the counter when the buttons do not fit: $name', (
        tester,
      ) async {
        Future<bool> isCounter(double width) async {
          await pumpOito2(
            tester,
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: Oito2Pagination(
                    page: page,
                    pageCount: count,
                    compactWidth: 0,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
            size: const Size(3000, 400),
            theme: Oito2Theme.light(platform: platform),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'width $width');
          return find.textContaining('Page ').evaluate().isNotEmpty;
        }

        expect(await isCounter(2900), isFalse);
        final row = tester.getSize(
          find
              .descendant(
                of: find.byType(Oito2Pagination),
                matching: find.byType(Row),
              )
              .first,
        );
        expect(await isCounter(row.width.ceilToDouble()), isFalse);
        expect(await isCounter(row.width.floorToDouble() - 1), isTrue);
      });
    }
  });

  testWidgets('the command palette fills a narrow window but its margins', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Oito2Commands(
        commands: [Oito2Command(id: 'a', label: 'Command', onInvoke: () {})],
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => showOito2CommandPalette(context),
            child: const Text('Open'),
          ),
        ),
      ),
      size: const Size(400, 700),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final dialog = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    expect((dialog.left, dialog.right), (12, 388));
  });

  group('Oito2FloatingPanel', () {
    const content = Key('content');
    Future<void> pumpPanel(WidgetTester tester, Size size) => pumpOito2(
      tester,
      const Stack(
        children: [
          Oito2FloatingPanel(
            title: 'Panel',
            initialRect: Rect.fromLTWH(500, 400, 300, 200),
            minSize: Size(200, 120),
            child: SizedBox.expand(key: content),
          ),
        ],
      ),
      size: size,
    );
    Rect shown(WidgetTester tester) => tester.getRect(find.byKey(content));

    testWidgets('moves and then shrinks to stay in a smaller window', (
      tester,
    ) async {
      await pumpPanel(tester, const Size(1000, 800));
      final before = shown(tester);
      await pumpPanel(tester, const Size(600, 500));
      expect(shown(tester).bottom, lessThanOrEqualTo(500));
      expect(shown(tester).right, lessThanOrEqualTo(600));
      expect(shown(tester).height, closeTo(before.height, 1));
      await pumpPanel(tester, const Size(600, 150));
      expect(shown(tester).bottom, lessThanOrEqualTo(150));
      expect(shown(tester).height, lessThan(before.height));
      // It goes back to its place when the window grows again.
      await pumpPanel(tester, const Size(1000, 800));
      expect(shown(tester), before);
    });

    testWidgets('the user may still leave part of it below the window', (
      tester,
    ) async {
      await pumpPanel(tester, const Size(1000, 800));
      await tester.dragFrom(
        tester.getCenter(find.text('Panel')),
        const Offset(0, 300),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(shown(tester).bottom, greaterThan(800));
    });
  });

  testWidgets('a cut label shows whole in a tooltip, a whole one does not', (
    tester,
  ) async {
    const long = 'A folder with quite a long name that cannot fit';
    await pumpOito2(
      tester,
      SizedBox(
        width: 240,
        child: Oito2Sidebar(
          selected: 'a',
          onSelected: (_) {},
          sections: const [
            Oito2SidebarSection(
              items: [
                Oito2SidebarItem(
                  id: 'a',
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                Oito2SidebarItem(
                  id: 'b',
                  icon: Icon(Icons.folder),
                  label: long,
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Home')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Home'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text(long)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(long), findsNWidgets(2));
  });

  testWidgets('a chip bar brings a newly selected chip into view', (
    tester,
  ) async {
    Widget bar(int selected) => SizedBox(
      width: 300,
      child: Oito2ChoiceChipBar(
        labels: [for (var i = 0; i < 12; i++) Text('Choice $i')],
        isSelected: [for (var i = 0; i < 12; i++) i == selected],
        onSelected: (_) {},
      ),
    );
    await pumpOito2(tester, bar(0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Choice 9')).dx, greaterThan(300));
    await pumpOito2(tester, bar(9));
    await tester.pumpAndSettle();
    final view = tester.getRect(find.byType(SingleChildScrollView));
    var chip = tester.getRect(find.text('Choice 9'));
    expect(chip.right, lessThanOrEqualTo(view.right));
    await pumpOito2(tester, bar(1));
    await tester.pumpAndSettle();
    chip = tester.getRect(find.text('Choice 1'));
    expect(
      chip.left,
      greaterThanOrEqualTo(
        tester.getRect(find.byType(SingleChildScrollView)).left,
      ),
    );
  });

  testWidgets('a recorder that records nothing looks disabled', (tester) async {
    double opacity() => tester
        .widgetList<Opacity>(
          find.descendant(
            of: find.byType(Oito2ShortcutRecorder),
            matching: find.byType(Opacity),
          ),
        )
        .fold(1, (value, widget) => value * widget.opacity);
    await pumpOito2(
      tester,
      const Oito2ShortcutRecorder(value: null, onChanged: null),
    );
    expect(opacity(), Oito2Opacity.disabled);
    await pumpOito2(
      tester,
      Oito2ShortcutRecorder(value: null, onChanged: (_) {}),
    );
    expect(opacity(), 1);
  });

  group('locale', () {
    Future<void> pumpLocale(WidgetTester tester, Locale locale, Widget child) =>
        tester.pumpWidget(
          MaterialApp(
            theme: Oito2Theme.light(platform: testPlatform),
            locale: locale,
            supportedLocales: const [Locale('en'), Locale('pt', 'BR')],
            localizationsDelegates: const [
              Oito2Localizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(body: child),
          ),
        );

    testWidgets('a date field rewrites its date in the new language', (
      tester,
    ) async {
      final form = Oito2FormController();
      addTearDown(form.dispose);
      final entry = Oito2Form(
        controller: form,
        child: Oito2DateEntry(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialDate: DateTime(2026, 11, 9),
        ),
      );
      String text() =>
          tester.widget<TextField>(find.byType(TextField)).controller!.text;
      await pumpLocale(tester, const Locale('en'), entry);
      expect(text(), '11/09/2026');
      await pumpLocale(tester, const Locale('pt', 'BR'), entry);
      await tester.pumpAndSettle();
      expect(text(), '09/11/2026');
      expect(form.isDirty, isFalse);
      // A typed date follows too, and a text that is no date stays.
      await tester.enterText(find.byType(TextField), '25/12/2026');
      await pumpLocale(tester, const Locale('en'), entry);
      await tester.pumpAndSettle();
      expect(text(), '12/25/2026');
      await tester.enterText(find.byType(TextField), '12/2');
      await pumpLocale(tester, const Locale('pt', 'BR'), entry);
      await tester.pumpAndSettle();
      expect(text(), '12/2');
    });

    testWidgets('the menu of a PIN field takes its text from the catalog', (
      tester,
    ) async {
      // The texts of the framework stay in English.
      await tester.pumpWidget(
        MaterialApp(
          theme: Oito2Theme.light(platform: testPlatform),
          localizationsDelegates: const [_PortugueseTexts()],
          home: const Scaffold(body: Center(child: Oito2PinEntry(length: 4))),
        ),
      );
      await tester.tap(find.byType(EditableText).first);
      await tester.pump();
      tester
          .state<EditableTextState>(find.byType(EditableText).first)
          .showToolbar();
      await tester.pumpAndSettle();
      expect(find.text('Colar'), findsOneWidget);
    });
  });
}
