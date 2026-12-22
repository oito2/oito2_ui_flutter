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
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

/// Loads the default English Material texts for any locale, so a test can
/// use a locale the Material delegates don't support.
class _AnyMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyMaterial();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(locale);

  @override
  bool shouldReload(_AnyMaterial old) => false;
}

/// Loads the default widget texts for any locale.
class _AnyWidgets extends LocalizationsDelegate<WidgetsLocalizations> {
  const _AnyWidgets();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      DefaultWidgetsLocalizations.load(locale);

  @override
  bool shouldReload(_AnyWidgets old) => false;
}

/// Pumps [child] under [locale].
Future<void> _pumpIn(WidgetTester tester, Locale locale, Widget child) =>
    pumpOito2(
      tester,
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          locale: locale,
          delegates: const [_AnyMaterial(), _AnyWidgets()],
          child: Center(child: child),
        ),
      ),
    );

void main() {
  testWidgets('a number entry builds in a locale intl has no data for', (
    tester,
  ) async {
    await _pumpIn(
      tester,
      const Locale('xx'),
      Oito2NumberEntry(value: 1234.5, decimals: 1, onChanged: (_) {}),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('1,234.5'), findsOneWidget);
  });

  testWidgets('a rating builds in a locale intl has no data for', (
    tester,
  ) async {
    await _pumpIn(
      tester,
      const Locale('xx'),
      Oito2Rating(value: 3, onChanged: (_) {}),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(Oito2Rating), findsOneWidget);
  });

  testWidgets('page numbers follow the locale', (tester) async {
    await _pumpIn(
      tester,
      const Locale('pt', 'BR'),
      SizedBox(
        width: 800,
        child: Oito2Pagination(page: 1000, pageCount: 1200, onChanged: (_) {}),
      ),
    );
    expect(find.text('1.000'), findsOneWidget);
    expect(find.text('1.200'), findsOneWidget);
  });

  testWidgets('the sheet snap percentages follow the locale', (tester) async {
    // The sheet opens on the app's navigator, so the app holds the locale.
    await tester.pumpWidget(
      MaterialApp(
        theme: Oito2Theme.fromColors(Oito2ColorTheme.light()),
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showOito2Sheet<void>(
                context,
                side: Oito2SheetSide.bottom,
                snapPoints: const [0.5, 1],
                builder: (_) => const Text('Body'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final values = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((s) => s.properties.value)
        .whereType<String>();
    expect(values, contains('50\u00a0%'));
  });
}
