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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

/// A square-cornered theme, where the full radius step is a rounded
/// rectangle instead of a stadium.
ThemeData _square() => Oito2Theme.fromColors(
  Oito2ColorTheme.light(),
  platform: testPlatform,
  roundness: Oito2Roundness.square,
);

/// Returns the shape of the first [ShapeDecoration] inside [of].
ShapeBorder _decorationShape(WidgetTester tester, Finder of) {
  final box = tester
      .widgetList<DecoratedBox>(
        find.descendant(of: of, matching: find.byType(DecoratedBox)),
      )
      .firstWhere((box) => box.decoration is ShapeDecoration);
  return (box.decoration as ShapeDecoration).shape;
}

void main() {
  group('consistency', () {
    testWidgets('a banner is not announced as an unselected item', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpOito2(
        tester,
        Oito2Banner.tile(title: const Text('Update ready'), onTap: () {}),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Update ready'))
          .getSemanticsData();
      expect(data.flagsCollection.isSelected, Tristate.none);
      semantics.dispose();
    });

    testWidgets('the JSON tree names its root in the app language', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: Oito2Localizations.supportedLocales,
          localizationsDelegates: const [
            Oito2Localizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(body: Oito2JsonTreeView(data: {'a': 1})),
        ),
      );
      expect(find.textContaining('raiz'), findsOneWidget);
      expect(find.textContaining('root'), findsNothing);
    });

    test('the raw text theme carries the whole type scale', () {
      final theme = Oito2Typography.textTheme(Brightness.light);
      expect(theme.headlineSmall?.fontSize, 24);
      expect(theme.labelLarge?.fontSize, 14);
      expect(theme.labelLarge?.height, closeTo(20 / 14, 0.01));
      expect(theme.bodyMedium?.fontWeight, FontWeight.w400);
    });

    testWidgets('badges and pills follow the full radius step', (tester) async {
      await pumpOito2(
        tester,
        const Column(
          children: [
            Oito2InfoBadge(type: Oito2InfoType.information, label: Text('New')),
            Oito2StatusPill(label: 'Online'),
          ],
        ),
        theme: _square(),
      );
      expect(
        _decorationShape(tester, find.byType(Oito2InfoBadge)),
        isNot(isA<StadiumBorder>()),
      );
      expect(
        _decorationShape(tester, find.byType(Oito2StatusPill)),
        isNot(isA<StadiumBorder>()),
      );
    });

    testWidgets('menu items show the focus layer, without a ring', (
      tester,
    ) async {
      await pumpOito2(tester, const SizedBox());
      Oito2FocusVisibility.instance.debugSet(true);
      final context = tester.element(find.byType(SizedBox).first);
      final style = Theme.of(context).menuButtonTheme.style!;
      expect(style.side!.resolve({WidgetState.focused}), BorderSide.none);
      final layer = style.overlayColor!.resolve({WidgetState.focused})!;
      expect(layer.a, closeTo(Oito2Opacity.focus, 0.01));
      expect(
        layer.withValues(alpha: 1),
        Oito2SemanticColors.of(context).primaryText,
      );
    });

    testWidgets('menu items show the focus ring at the high contrast level', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        const SizedBox(),
        theme: Oito2Theme.fromColors(Oito2ColorTheme.light(highContrast: true)),
      );
      final style = Theme.of(tester.element(find.byType(SizedBox).first))
          .menuButtonTheme
          .style!;
      Oito2FocusVisibility.instance.debugSet(true);
      expect(
        style.side!.resolve({WidgetState.focused})?.width,
        Oito2Sizes.focusBorderWidth,
      );
      Oito2FocusVisibility.instance.debugSet(false);
      expect(style.side!.resolve({WidgetState.focused}), BorderSide.none);
      expect(style.side!.resolve({}), BorderSide.none);
    });

    testWidgets('tabs use the hover state opacity', (tester) async {
      await pumpOito2(
        tester,
        DefaultTabController(
          length: 2,
          child: Oito2TabBar(tabs: const [Text('One'), Text('Two')]),
        ),
      );
      final bar = tester.widget<TabBar>(find.byType(TabBar));
      final hover = bar.overlayColor!.resolve({WidgetState.hovered})!;
      expect(hover.a, closeTo(Oito2Opacity.hover, 0.01));
    });

    testWidgets('the rail uses the touch icon size on touch platforms', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Oito2NavigationRail(
          items: const [
            Oito2NavigationItem(icon: Icon(Icons.home), label: 'Home'),
            Oito2NavigationItem(icon: Icon(Icons.settings), label: 'Settings'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
        theme: Oito2Theme.fromColors(
          Oito2ColorTheme.light(),
          platform: const Oito2Platform(
            targetPlatform: TargetPlatform.android,
            isWeb: false,
          ),
        ),
      );
      final icon = tester.element(find.byIcon(Icons.home));
      expect(IconTheme.of(icon).size, Oito2Sizes.iconSizeTouch);
    });

    testWidgets('a disabled switch fades with the disabled opacity', (
      tester,
    ) async {
      await pumpOito2(tester, const Oito2Switch(value: true, onChanged: null));
      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(Oito2Switch),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, Oito2Opacity.disabled);
    });

    testWidgets('tiles, expandable headers and chip segments show the ring', (
      tester,
    ) async {
      await pumpOito2(
        tester,
        Column(
          children: [
            Oito2Tile(title: const Text('Tile'), onTap: () {}),
            const Oito2Expandable(header: Text('Header'), child: Text('Body')),
            Oito2ChoiceChipBar(
              labels: const [Text('A'), Text('B')],
              isSelected: const [true, false],
              onSelected: (_) {},
            ),
          ],
        ),
      );
      for (final type in [Oito2Tile, Oito2Expandable, Oito2ChoiceChipBar]) {
        expect(
          find.descendant(
            of: find.byType(type),
            matching: find.byType(Oito2FocusBorder),
          ),
          findsAtLeastNWidgets(1),
          reason: '$type',
        );
      }
    });
  });
}
