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

// Tests the keyboard modality, the focus layer and ring of collection
// items, the selection colors over each background and the item insets.

import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui/src/widgets/resize_handle.dart';

import '../support/pump.dart';

/// Finds the containers filled with [color].
Finder _filled(Color color) => find.byWidgetPredicate(
  (w) =>
      w is Container &&
      w.decoration is BoxDecoration &&
      (w.decoration! as BoxDecoration).color == color,
);

/// Finds the containers that draw a border over their content.
final Finder _ringed = find.byWidgetPredicate(
  (w) =>
      w is Container &&
      w.foregroundDecoration is BoxDecoration &&
      (w.foregroundDecoration! as BoxDecoration).border != null,
);

/// Returns the selection colors over [background] in the theme of
/// [finder].
Oito2SelectionColors _colors(
  WidgetTester tester,
  Color background, [
  Finder? finder,
]) => Oito2SelectionColors.of(
  tester.element(finder ?? find.byType(Scaffold)),
  background,
);

/// Returns whether the ring of the [Oito2FocusBorder] around [finder] is
/// drawn.
bool _focusRingShown(WidgetTester tester, Finder finder) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.ancestor(
            of: finder,
            matching: find.byType(Oito2FocusBorder),
          ),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as BoxDecoration).border != null;
}

void main() {
  group('Oito2FocusVisibility', () {
    testWidgets('a navigation key turns it on and a click turns it off', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Center(
          child: Oito2FocusBorder(
            child: TextButton(onPressed: () {}, child: const Text('Go')),
          ),
        ),
      );
      expect(Oito2FocusVisibility.isOn, isFalse);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      final center = tester.getCenter(find.text('Go'));
      Future<void> click() async {
        await mouse.down(center);
        await mouse.up();
        await tester.pump();
      }

      await click();
      expect(_focusRingShown(tester, find.text('Go')), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(Oito2FocusVisibility.isOn, isTrue);
      expect(_focusRingShown(tester, find.text('Go')), isTrue);

      // Moving the mouse leaves the modality on.
      await mouse.moveTo(center + const Offset(4, 2));
      await tester.pump();
      expect(_focusRingShown(tester, find.text('Go')), isTrue);

      // Other keys leave it unchanged.
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump();
      expect(Oito2FocusVisibility.isOn, isTrue);

      await click();
      expect(Oito2FocusVisibility.isOn, isFalse);
      expect(_focusRingShown(tester, find.text('Go')), isFalse);
    });

    testWidgets('a button focused without the keyboard shows no ring', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Center(
          child: FilledButton(onPressed: () {}, child: const Text('Save')),
        ),
      );
      OutlinedBorder shape() =>
          tester
                  .widget<Material>(
                    find
                        .descendant(
                          of: find.byType(FilledButton),
                          matching: find.byType(Material),
                        )
                        .first,
                  )
                  .shape!
              as OutlinedBorder;

      // Focused without the keyboard, as a hovered menu item or a
      // dialog's first control is: no ring.
      Focus.of(tester.element(find.text('Save'))).requestFocus();
      await tester.pumpAndSettle();
      expect(shape().side.width, isNot(Oito2Sizes.focusBorderWidth));

      // The modality turns on with the focus still on the button, which
      // then draws the ring without a focus change.
      final node = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, node);
      expect(shape().side.width, Oito2Sizes.focusBorderWidth);
    });

    testWidgets('a text field shows its focus border after a click', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const Center(child: SizedBox(width: 200, child: TextField())),
      );
      await tester.tap(find.byType(TextField), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(Oito2FocusVisibility.isOn, isFalse);
      expect(
        tester.widget<InputDecorator>(find.byType(InputDecorator)).isFocused,
        isTrue,
      );
    });

    testWidgets('a change of modality stops rebuilding at a scrollable', (
      tester,
    ) async {
      var builds = 0;
      await pumpOito2(
        tester,
        Builder(
          builder: (context) {
            builds++;
            return SingleChildScrollView(
              child: Focus(autofocus: true, child: const SizedBox(height: 20)),
            );
          },
        ),
      );
      await tester.pump();
      // Reading the modality starts tracking the keyboard.
      Oito2FocusVisibility.instance;
      final before = builds;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(Oito2FocusVisibility.isOn, isTrue);
      expect(builds, before);
    });

    testWidgets('the shared modality cannot be broken from outside', (
      tester,
    ) async {
      await pumpOito2(tester, const SizedBox());
      expect(
        () => Oito2FocusVisibility.navigationKeys.add(LogicalKeyboardKey.keyA),
        throwsUnsupportedError,
      );
      final modality = Oito2FocusVisibility.instance..dispose();
      var notified = false;
      void listener() => notified = true;
      modality.addListener(listener);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(notified, isTrue);
      modality.removeListener(listener);
    });
  });

  group('collection items', () {
    final fruits = Oito2ListCollection(const ['Apple', 'Banana', 'Cherry']);

    Future<Oito2SelectionController> pumpList(
      WidgetTester tester, {
      Oito2ColorTheme? colors,
    }) async {
      final controller = Oito2SelectionController(
        collection: fruits,
        initialValues: const ['Banana'],
      );
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: Oito2ListBox(collection: fruits, controller: controller),
          ),
        ),
        colors: colors,
      );
      return controller;
    }

    testWidgets('a selected list item uses the selection color', (
      tester,
    ) async {
      await pumpList(tester);
      final colors = _colors(
        tester,
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      );
      expect(
        find.ancestor(
          of: find.text('Banana'),
          matching: _filled(colors.selection),
        ),
        findsOneWidget,
      );
      final style = DefaultTextStyle.of(tester.element(find.text('Banana')))
          .style;
      expect(style.fontWeight, Oito2Typography.emphasisWeight);
      expect(style.color, colors.onSelection);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Apple')))
            .style
            .fontWeight,
        isNot(Oito2Typography.emphasisWeight),
      );
    });

    testWidgets('the keyboard focus shows the focus layer, without a ring', (
      tester,
    ) async {
      await pumpList(tester);
      final colors = _colors(
        tester,
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      );
      await tester.tap(find.text('Apple'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      // After the click the modality is off: no focus layer, no ring.
      expect(_ringed, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      // Banana is now selected and focused.
      expect(
        find.ancestor(
          of: find.text('Banana'),
          matching: _filled(colors.focusedSelection),
        ),
        findsOneWidget,
      );
      expect(_ringed, findsNothing);
    });

    testWidgets('the keyboard focus also draws the ring at high contrast', (
      tester,
    ) async {
      await pumpList(tester, colors: Oito2ColorTheme.light(highContrast: true));
      await tester.tap(find.text('Apple'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_ringed, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        find.ancestor(of: find.text('Banana'), matching: _ringed),
        findsOneWidget,
      );
    });

    testWidgets('virtual list rows use the selection colors', (tester) async {
      final controller = Oito2SelectionController(
        collection: fruits,
        initialValues: const ['Cherry'],
      );
      addTearDown(controller.dispose);
      await pumpOito2(
        tester,
        SizedBox(
          width: 200,
          height: 200,
          child: Oito2VirtualList(collection: fruits, controller: controller),
        ),
      );
      final colors = _colors(
        tester,
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      );
      expect(
        find.ancestor(
          of: find.text('Cherry'),
          matching: _filled(colors.selection),
        ),
        findsOneWidget,
      );
    });
  });

  group('highlighted options', () {
    testWidgets('the autocomplete highlight is the selection, inset', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 280,
            child: Oito2Autocomplete<String>(
              collection: Oito2ListCollection(const ['Salvador', 'Santos']),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'sa');
      await tester.pumpAndSettle();
      final colors = _colors(
        tester,
        Theme.of(tester.element(find.byType(Scaffold)))
            .colorScheme
            .surfaceContainer,
      );
      final option = find.ancestor(
        of: find.textContaining('lvador', findRichText: true),
        matching: _filled(colors.selection),
      );
      expect(option, findsOneWidget);
      final panel = find
          .ancestor(of: option, matching: find.byType(Material))
          .first;
      final spacing = Oito2SpacingTheme.of(tester.element(option));
      expect(
        tester.getRect(option).left - tester.getRect(panel).left,
        spacing.xs,
      );
    });

    testWidgets('the palette highlight is the selection over the dialog', (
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
      );
      await tester.tap(find.text('Palette'));
      await tester.pumpAndSettle();
      final tile = tester.widget<ListTile>(find.byType(ListTile).first);
      final context = tester.element(find.byType(ListTile).first);
      final colors = Oito2SelectionColors.of(
        context,
        Oito2ChromeColors.maybeOf(context)!.dialog,
      );
      expect(tile.selected, isTrue);
      expect(tile.selectedTileColor, colors.selection);
      expect(tile.selectedColor, colors.onSelection);
      final dialog = find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first;
      expect(
        tester.getRect(find.byType(ListTile).first).left -
            tester.getRect(dialog).left,
        Oito2SpacingTheme.of(context).md,
      );
    });

    testWidgets('Tab keeps the focus off the palette results', (tester) async {
      final ran = <String>[];
      await pumpOito2(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showOito2CommandPalette(
              context,
              commands: [
                Oito2Command(
                  id: 'a',
                  label: 'Open',
                  onInvoke: () => ran.add('a'),
                ),
                Oito2Command(
                  id: 'b',
                  label: 'Close',
                  onInvoke: () => ran.add('b'),
                ),
              ],
            ),
            child: const Text('Palette'),
          ),
        ),
      );
      await tester.tap(find.text('Palette'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused == null ||
            focused.findAncestorWidgetOfExactType<ListTile>() == null,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, ['b']);
    });
  });

  group('focus ring outside collections', () {
    testWidgets('a selectable container rings only with the keyboard', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Center(
          child: Oito2SelectableContainer(
            selected: false,
            onTap: () {},
            child: const Text('Option'),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusRingShown(tester, find.text('Option')), isTrue);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.down(const Offset(5, 5));
      await mouse.up();
      await tester.pump();
      expect(_focusRingShown(tester, find.text('Option')), isFalse);
    });

    testWidgets('the sheet handle rings only with the keyboard', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showOito2Sheet<void>(
                context,
                side: Oito2SheetSide.bottom,
                snapPoints: const [0.3, 0.6],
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
      final handle = find.descendant(
        of: find.bySemanticsLabel('Resize sheet'),
        matching: find.byType(GestureDetector),
      );
      bool ringShown() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find
                                  .descendant(
                                    of: handle,
                                    matching: find.byType(Oito2FocusBorder),
                                  )
                                  .first,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .border !=
          null;
      Focus.of(tester.element(handle)).requestFocus();
      await tester.pump();
      expect(ringShown(), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(ringShown(), isTrue);
    });

    testWidgets('a pane handle thickens only with the keyboard', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const SizedBox(
          width: 900,
          height: 400,
          child: Oito2PanedView(
            initialPaneSize: 300,
            pane: SizedBox.expand(),
            page: SizedBox.expand(),
          ),
        ),
      );
      final handle = find.byType(ResizeHandle);
      double line() => tester
          .getSize(
            find.descendant(of: handle, matching: find.byType(Container)).last,
          )
          .width;
      Focus.of(
        tester.element(
          find.descendant(of: handle, matching: find.byType(SizedBox)).last,
        ),
      ).requestFocus();
      await tester.pump();
      expect(line(), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(line(), Oito2Sizes.focusBorderWidth);
    });
  });

  group('focus ring on controls', () {
    /// Presses Tab until the ring around [finder] shows, at most 20 times,
    /// and returns whether it showed.
    Future<bool> tabToRing(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        if (_focusRingShown(tester, finder)) return true;
      }
      return false;
    }

    testWidgets('a slider', (tester) async {
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: Oito2Slider(value: 0.5, onChanged: (_) {}),
          ),
        ),
      );
      expect(await tabToRing(tester, find.byType(Slider)), isTrue);
    });

    testWidgets('a tab', (tester) async {
      await pumpOito2(
        tester,
        const DefaultTabController(
          length: 2,
          child: Oito2TabBar(
            tabs: [
              Oito2Tab(label: Text('One')),
              Oito2Tab(label: Text('Two')),
            ],
          ),
        ),
      );
      expect(await tabToRing(tester, find.text('One')), isTrue);
    });

    testWidgets('a sortable column header', (tester) async {
      final files = Oito2ListCollection<(String, int)>(const [('a.txt', 10)]);
      final selection = Oito2SelectionController(collection: files);
      addTearDown(selection.dispose);
      await pumpOito2(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: Oito2DataTable<(String, int)>(
              collection: files,
              controller: selection,
              sort: const Oito2SortDescriptor('name'),
              onSortChanged: (_) {},
              columns: const [
                Oito2TableColumn<(String, int)>(
                  id: 'name',
                  label: 'Name',
                  sortable: true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(await tabToRing(tester, find.text('Name')), isTrue);
    });

    testWidgets('a table of contents entry', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final target = GlobalKey();
      await pumpOito2(
        tester,
        Row(
          children: [
            SizedBox(
              width: 200,
              child: Oito2TableOfContents(
                controller: controller,
                entries: [Oito2TocEntry(title: 'Intro', target: target)],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                child: SizedBox(key: target, height: 2000),
              ),
            ),
          ],
        ),
      );
      expect(await tabToRing(tester, find.text('Intro')), isTrue);
    });

    testWidgets('a schedule legend chip', (tester) async {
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
              ],
              schedule: List.filled(7 * 24, 0),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(await tabToRing(tester, find.text('Off')), isTrue);
    });
  });

  group('menus', () {
    testWidgets('menu items sit spacing.xs from the menu edge', (tester) async {
      await pumpOito2(
        tester,
        Center(
          child: MenuAnchor(
            menuChildren: [
              MenuItemButton(onPressed: () {}, child: const Text('Rename')),
            ],
            builder: (context, controller, _) => TextButton(
              onPressed: controller.open,
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      final item = find.byType(MenuItemButton);
      final scheme = Theme.of(tester.element(item)).colorScheme;
      final panel = find
          .ancestor(
            of: item,
            matching: find.byWidgetPredicate(
              (w) => w is Material && w.color == scheme.surfaceContainer,
            ),
          )
          .first;
      final spacing = Oito2SpacingTheme.of(tester.element(item));
      expect(
        tester.getRect(item).left - tester.getRect(panel).left,
        spacing.xs,
      );
      expect(tester.getRect(item).top - tester.getRect(panel).top, spacing.xs);
    });
  });

  group('navigation', () {
    testWidgets('a selected sidebar item with the keyboard focus', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        SizedBox(
          height: 400,
          child: Oito2Sidebar(
            selected: 'inbox',
            onSelected: (_) {},
            sections: const [
              Oito2SidebarSection(
                items: [
                  Oito2SidebarItem(
                    id: 'inbox',
                    icon: Icon(LucideIcons.inbox),
                    label: 'Inbox',
                  ),
                  Oito2SidebarItem(
                    id: 'today',
                    icon: Icon(LucideIcons.sun),
                    label: 'Today',
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final context = tester.element(find.text('Inbox'));
      final colors = Oito2SelectionColors.of(
        context,
        Oito2ChromeColors.maybeOf(context)!.frame,
      );
      Material pill() => tester.widget<Material>(
        find
            .ancestor(of: find.text('Inbox'), matching: find.byType(Material))
            .first,
      );
      expect(pill().color, colors.selection);
      Focus.of(context).requestFocus();
      await tester.pump();
      // Focused by code with the modality off: still the selection.
      expect(pill().color, colors.selection);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(Oito2FocusVisibility.isOn, isTrue);
      expect(pill().color, colors.focusedSelection);
      expect(
        tester.widget<Text>(find.text('Inbox')).style?.color,
        colors.onFocusedSelection,
      );
    });

    testWidgets('the navigation drawer selects with the selection colors', (
      tester,
    ) async {
      await pumpOito2(tester, const SizedBox());
      final context = tester.element(find.byType(SizedBox).first);
      final theme = Theme.of(context);
      final colors = Oito2SelectionColors.of(
        context,
        Oito2ChromeColors.maybeOf(context)!.dialog,
      );
      expect(theme.navigationDrawerTheme.indicatorColor, colors.selection);
      final label = theme.navigationDrawerTheme.labelTextStyle!.resolve({
        WidgetState.selected,
      })!;
      expect(label.color, colors.onSelection);
      expect(label.fontWeight, Oito2Typography.emphasisWeight);
    });

    testWidgets('a selected list tile uses the selection color', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2ListTile(selected: true, onTap: () {}, title: const Text('Wi-Fi')),
      );
      final colors = _colors(
        tester,
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      );
      expect(
        find.ancestor(
          of: find.text('Wi-Fi'),
          matching: find.byWidgetPredicate(
            (w) => w is Material && w.color == colors.selection,
          ),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('the hover ink of a row stays under the table header', (
    tester,
  ) async {
    final files = Oito2ListCollection<String>([
      for (var i = 0; i < 40; i++) 'File $i',
    ]);
    final controller = Oito2SelectionController(collection: files);
    addTearDown(controller.dispose);
    final boundary = GlobalKey();
    await pumpOito2(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: boundary,
          // The surface the table sits on, as an island is.
          child: Material(
            child: SizedBox(
              width: 300,
              height: 200,
              child: Oito2DataTable<String>(
                collection: files,
                controller: controller,
                columns: const [
                  Oito2TableColumn<String>(id: 'name', label: 'Name'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final list = tester.getRect(find.byType(Oito2VirtualList<String>));
    // Scrolls the first row half out of view, under the header.
    final scrollable = find.descendant(
      of: find.byType(Oito2VirtualList<String>),
      matching: find.byType(Scrollable),
    );
    tester.state<ScrollableState>(scrollable.first).position.jumpTo(20);
    await tester.pump();

    Future<int> pixelAt(Offset at) async {
      final render = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundary),
      );
      final bytes = await tester.runAsync(() async {
        final image = await render.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!;
      });
      final local = render.globalToLocal(at);
      return bytes!.getUint32(
        (local.dy.round() * render.size.width.round() + local.dx.round()) * 4,
      );
    }

    // A point of the header just above the list, over the hidden part of
    // the row, away from the header text.
    final header = Offset(list.center.dx + 60, list.top - 3);
    final row = Offset(list.center.dx + 60, list.top + 3);
    final headerBefore = await pixelAt(header);
    final rowBefore = await pixelAt(row);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(row);
    await tester.pumpAndSettle();
    // The visible part of the row shows the hover; the header doesn't.
    expect(await pixelAt(row), isNot(rowBefore));
    expect(await pixelAt(header), headerBefore);
  });

  test('selection colors pick the fill and the text of each state', () {
    final c = Oito2SelectionColors.over(
      const Color(0xFFFFFFFF),
      primaryText: const Color(0xFF0066CC),
    );
    expect(c.fill(selected: false, focused: false), isNull);
    expect(c.fill(selected: true, focused: false), c.selection);
    expect(c.fill(selected: false, focused: true), c.selection);
    expect(c.fill(selected: true, focused: true), c.focusedSelection);
    const other = Color(0xFF000000);
    expect(
      c.foreground(selected: false, focused: false, otherwise: other),
      other,
    );
    expect(
      c.foreground(selected: true, focused: true, otherwise: other),
      c.onFocusedSelection,
    );
    expect(
      Oito2Contrast.ratio(c.onFocusedSelection, c.focusedSelection),
      greaterThanOrEqualTo(Oito2Contrast.textAA),
    );
  });
}
