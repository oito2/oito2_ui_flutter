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
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

/// A scaffold whose app keeps the collapsed state and the selected entry.
class _App extends StatefulWidget {
  const _App();

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  bool _collapsed = false;
  Object _selected = 'home';

  @override
  Widget build(BuildContext context) => Oito2SidebarScaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Align(
        alignment: AlignmentDirectional.centerStart,
        child: Oito2SidebarToggleButton(),
      ),
    ),
    onCollapsedChanged: (collapsed) => setState(() => _collapsed = collapsed),
    sidebar: Oito2Sidebar(
      collapsed: _collapsed,
      selected: _selected,
      onSelected: (id) => setState(() => _selected = id),
      sections: const [
        Oito2SidebarSection(
          items: [
            Oito2SidebarItem(id: 'home', icon: Icon(Icons.home), label: 'Home'),
          ],
        ),
        Oito2SidebarSection(
          title: 'Folders',
          collapsible: true,
          items: [
            Oito2SidebarItem(
              id: 'work',
              icon: Icon(Icons.folder),
              label: 'Work',
            ),
          ],
        ),
      ],
    ),
    body: Center(child: Text('page $_selected')),
  );
}

void main() {
  const wide = Size(1000, 700);
  const narrow = Size(500, 700);
  final toggle = find.byType(Oito2SidebarToggleButton);
  final sidebar = find.byType(Oito2Sidebar);

  Future<void> pump(WidgetTester tester, Size size, {ThemeData? theme}) async {
    await pumpOito2(
      tester,
      const _App(),
      size: size,
      theme: theme,
      scaffold: false,
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(toggle);
    await tester.pumpAndSettle();
  }

  bool toggleFocused() => FocusManager.instance.primaryFocus!.debugLabel!
      .contains('Sidebar toggle');

  testWidgets('beside the body, the button collapses and expands', (
    tester,
  ) async {
    await pump(tester, wide);
    expect(find.byType(Drawer), findsNothing);
    expect(tester.getSize(sidebar).width, Oito2Layout.sidebarWidth);
    expect(find.byTooltip('Hide sidebar'), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, Oito2Layout.sidebarWidthCollapsed);
    expect(find.byTooltip('Show sidebar'), findsOneWidget);
  });

  testWidgets('on touch the sidebar is a drawer at any width', (tester) async {
    await pump(
      tester,
      wide,
      theme: Oito2Theme.light(
        platform: const Oito2Platform(
          targetPlatform: TargetPlatform.android,
          isWeb: false,
        ),
      ),
    );
    expect(sidebar, findsNothing);
    await open(tester);
    expect(find.byType(Drawer), findsOneWidget);
  });

  testWidgets('choosing an entry closes the drawer and focuses the button', (
    tester,
  ) async {
    await pump(tester, narrow);
    expect(sidebar, findsNothing);
    await open(tester);
    expect(tester.getSize(sidebar).width, Oito2Layout.drawerWidth);
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    expect(find.text('page work'), findsOneWidget);
    expect(toggleFocused(), isTrue);
  });

  testWidgets('Escape and a click outside close the drawer', (tester) async {
    await pump(tester, narrow);
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    expect(toggleFocused(), isTrue);
    await open(tester);
    await tester.tapAt(const Offset(450, 400));
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    expect(toggleFocused(), isTrue);
  });

  testWidgets('a wider window brings the sidebar back as it was', (
    tester,
  ) async {
    await pump(tester, wide);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await pump(tester, narrow);
    await open(tester);
    // The drawer shows the whole sidebar; a section closed there stays so.
    expect(tester.getSize(sidebar).width, Oito2Layout.drawerWidth);
    await tester.tap(find.text('Folders'));
    await tester.pumpAndSettle();
    expect(find.text('Work'), findsNothing);
    await pump(tester, wide);
    expect(find.byType(Drawer), findsNothing);
    expect(tester.getSize(sidebar).width, Oito2Layout.sidebarWidthCollapsed);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Folders'), findsOneWidget);
    expect(find.text('Work'), findsNothing);
    // The drawer doesn't open by itself in a narrow window.
    await pump(tester, narrow);
    expect(sidebar, findsNothing);
  });

  testWidgets('the toggle button alone is disabled', (tester) async {
    await pumpOito2(tester, const Oito2SidebarToggleButton());
    expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, null);
  });
}
