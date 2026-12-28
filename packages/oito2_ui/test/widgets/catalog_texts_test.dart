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

// The texts, dates, numbers and commands the widgets take from the text
// catalog and the format rules instead of the framework.

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../support/pump.dart';

/// Pumps [child] in a page in [locale], with the strings of the framework
/// and of the kit.
Future<void> _pumpIn(
  WidgetTester tester,
  Locale locale,
  Widget child, {
  bool use24Hour = false,
}) async {
  tester.view.physicalSize = const Size(1000, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: [
        // The kit has no texts of its own in other languages.
        if (Oito2Localizations.delegate.isSupported(locale))
          Oito2Localizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: [locale],
      theme: Oito2Theme.light(platform: testPlatform),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
        child: child!,
      ),
      home: Scaffold(
        body: Center(child: SizedBox(width: 400, child: child)),
      ),
    ),
  );
}

/// Localizations whose dismiss text differs from the framework's, to tell
/// which one a widget uses.
class _MarkedLocalizations extends Oito2Localizations
    with Oito2StringsForwarder {
  const _MarkedLocalizations() : super('en');

  @override
  String get localeName => 'en';

  @override
  Oito2Strings get strings => const Oito2StringsEn();

  @override
  String get dismiss => 'Marked dismiss';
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

const _ptBr = Locale('pt', 'BR');

/// The text the only field of the page shows.
String _fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

/// A number entry that keeps no value of its own.
Widget _numberEntry(
  double value, {
  int decimals = 0,
  double min = double.negativeInfinity,
  ValueChanged<double>? onChanged,
}) => Oito2NumberEntry(
  value: value,
  min: min,
  decimals: decimals,
  onChanged: onChanged ?? (_) {},
);

void main() {
  group('Portuguese texts', () {
    testWidgets('a search field uses the catalog', (tester) async {
      final controller = TextEditingController(text: 'a');
      addTearDown(controller.dispose);
      await _pumpIn(tester, _ptBr, Oito2SearchField(controller: controller));
      expect(find.byTooltip('Limpar texto'), findsOneWidget);
      controller.clear();
      await tester.pump();
      expect(find.text('Pesquisar'), findsOneWidget);
    });

    testWidgets('a date entry uses the catalog', (tester) async {
      await _pumpIn(
        tester,
        _ptBr,
        Oito2DateEntry(firstDate: DateTime(2020), lastDate: DateTime(2030)),
      );
      expect(find.text('Inserir data'), findsOneWidget);
      expect(find.byTooltip('Selecionar data'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '31/02/2026');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Insira uma data válida'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '01/02/2040');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Fora do intervalo permitido'), findsOneWidget);
    });

    testWidgets('a time entry and its picker use the catalog', (tester) async {
      await _pumpIn(tester, _ptBr, const Oito2TimeEntry());
      expect(find.text('Inserir horário'), findsOneWidget);
      await tester.tap(find.byTooltip('Selecionar horário'));
      await tester.pumpAndSettle();
      expect(find.text('Selecionar horário'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });
  });

  testWidgets('the barrier of a sheet takes its text from the catalog', (
    tester,
  ) async {
    await pumpOito2(
      tester,
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          delegates: const [_MarkedDelegate()],
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showOito2Sheet<void>(
                context,
                builder: (_) => const Text('Content'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<ModalBarrier>(find.byType(ModalBarrier))
          .map((barrier) => barrier.semanticsLabel),
      contains('Marked dismiss'),
    );
  });

  group('dates', () {
    testWidgets('an English date picker writes two digits', (tester) async {
      await _pumpIn(
        tester,
        const Locale('en'),
        Oito2DatePicker(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          value: DateTime(2026, 3, 9),
          onChanged: (_) {},
        ),
      );
      expect(_fieldText(tester), '03/09/2026');
    });

    for (final text in ['01/01/0000', '01/01/10000']) {
      testWidgets('a date entry refuses the year of $text', (tester) async {
        final values = <DateTime?>[];
        await _pumpIn(
          tester,
          const Locale('en'),
          Oito2DateEntry(
            firstDate: DateTime(-10),
            lastDate: DateTime(20000),
            onChanged: values.add,
          ),
        );
        await tester.enterText(find.byType(TextField), text);
        expect(values, isEmpty);
      });
    }

    testWidgets('the hint of another locale follows its date format', (
      tester,
    ) async {
      await _pumpIn(
        tester,
        const Locale('de'),
        Oito2DateEntry(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialDate: DateTime(2026, 3, 9),
        ),
      );
      expect(_fieldText(tester), '9.3.2026');
      expect(
        tester.widget<TextField>(find.byType(TextField)).decoration!.hintText,
        'dd.mm.yyyy',
      );
    });
  });

  group('number entry', () {
    testWidgets('rounds the value the app sets like a typed one', (
      tester,
    ) async {
      await pumpOito2(tester, _numberEntry(1.115, decimals: 2));
      expect(_fieldText(tester), '1.11');
    });

    testWidgets('shows a value that rounds to zero without a sign', (
      tester,
    ) async {
      await pumpOito2(tester, _numberEntry(-0.4));
      expect(_fieldText(tester), '0');
    });

    testWidgets('reads the minus sign U+2212', (tester) async {
      final values = <double>[];
      await pumpOito2(tester, _numberEntry(1, onChanged: values.add));
      await tester.enterText(find.byType(TextField), '\u22125');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(values.last, -5);
    });

    testWidgets('ignores the narrow no-break space', (tester) async {
      final values = <double>[];
      await pumpOito2(tester, _numberEntry(1, onChanged: values.add));
      await tester.enterText(find.byType(TextField), '1\u202F234');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(values.last, 1234);
    });
  });

  testWidgets('the palette hides the command a disabled one replaces', (
    tester,
  ) async {
    late BuildContext inner;
    await pumpOito2(
      tester,
      Oito2Commands(
        commands: [
          Oito2Command(id: 'save', label: 'Save all', onInvoke: () {}),
          Oito2Command(id: 'open', label: 'Open', onInvoke: () {}),
        ],
        child: Oito2Commands(
          commands: [
            Oito2Command(
              id: 'save',
              label: 'Save',
              onInvoke: () {},
              enabled: false,
            ),
          ],
          child: Builder(
            builder: (context) {
              inner = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    showOito2CommandPalette(inner).ignore();
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
  });
}
