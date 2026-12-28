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

// Runs the syntax, format, date, search, password, QR code and file
// suites.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';
// The kit keeps the folding function internal.
// ignore: implementation_imports
import 'package:oito2_ui/src/collections/text_folding.dart' show foldText;
import 'package:oito2_ui_extras/oito2_ui_extras.dart';
import 'package:oito2_ui_files/oito2_ui_files.dart';
import 'package:oito2_ui_syntax/oito2_ui_syntax.dart';

import 'support.dart';

/// The moment the relative times of the format suite are counted from.
final _now = DateTime.utc(2026, 10, 20, 12);

/// Returns the formatter of the vector [locale]: `en`, `pt-BR` or another
/// tag, which formats in English.
Oito2Format formatFor(String locale) => switch (locale) {
  'en' => Oito2Format(),
  'pt-BR' => Oito2Format(
    locale: 'pt_BR',
    strings: const Oito2LocalizationsPtBr(),
  ),
  _ => Oito2Format(locale: locale.replaceAll('-', '_')),
};

/// Returns the day the vectors write as [text], such as `2026-11-09`.
DateTime dayOf(String text) => DateTime.parse(text);

/// Returns [date] as the vectors write it, or null.
String? dayText(DateTime? date) => date == null
    ? null
    : [
        date.year.toString().padLeft(4, '0'),
        for (final part in [date.month, date.day])
          part.toString().padLeft(2, '0'),
      ].join('-');

/// Returns the locale of the tag [tag], such as `pt-BR`.
Locale localeOf(String tag) {
  final [language, ...rest] = tag.split(RegExp('[-_]'));
  return Locale(language, rest.firstOrNull);
}

void main() {
  runSuite(
    'syntax/scope-roles',
    (i) => Oito2HighlighterTheme.scopeRoles[i['scope']! as String]?.name,
  );
  test('syntax/scope-roles: the cases cover every scope', () {
    expect({
      for (final c in Suite.load('syntax/scope-roles').cases) c.input['scope'],
    }, Oito2HighlighterTheme.scopeRoles.keys.toSet());
  });
  test('syntax/scope-roles: the default languages are the constants', () {
    expect(
      oito2DefaultLanguages.keys.toList()..sort(),
      Suite.load('syntax/scope-roles').constants['languages'],
    );
  });

  runSuite(
    'format/bytes',
    (i) => formatFor(i['locale']! as String).bytes(
      i['bytes']! as int,
      units: Oito2ByteUnits.values.byName(i['units']! as String),
      fractionDigits: i['fractionDigits']! as int,
    ),
  );
  runSuite(
    'format/compact-number',
    (i) => formatFor(i['locale']! as String).compactNumber(switch (i['value']) {
      final num value => value,
      final other => number(other),
    }),
  );
  runSuite(
    'format/relative-time',
    (i) => formatFor(i['locale']! as String).relativeTime(
      _now.add(Duration(seconds: i['offsetSeconds']! as int)),
      now: _now,
    ),
  );

  runWidgetSuite('format/duration', (tester, i) async {
    final time = Duration(milliseconds: i['milliseconds']! as int);
    final tenths = i['tenths']! as bool;
    if (i['countdown'] != true) {
      return oito2FormatDuration(time, tenths: tenths);
    }
    // The time left of a countdown shows in the timer text, which rounds
    // it; a countdown never goes past its end.
    final controller = Oito2TimerController(countdown: time);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Oito2TimerText(controller: controller, tenths: tenths),
      ),
    );
    return tester.widget<Text>(find.byType(Text)).data;
  });
  runSuite(
    'format/number',
    (i) =>
        formatFor(i['locale']! as String)
            .number(number(i['value']), fractionDigits: i['decimals']! as int),
  );
  runSuite(
    'format/parse-number',
    (i) => formatFor(i['locale']! as String).parseNumber(i['text']! as String),
  );

  runSuite('dates/format-date', (i) {
    final format = Oito2Format(locale: i['locale']! as String);
    final date = dayOf(i['date']! as String);
    return switch (i['format']) {
      'compact' => format.date(date),
      'full' => format.fullDate(date),
      'monthYear' => format.monthYear(date),
      final other => throw ArgumentError.value(other, 'format'),
    };
  });
  runSuite(
    'dates/parse-date',
    (i) => dayText(
      Oito2DateEntry.parseDate(
        i['text']! as String,
        localeOf(i['locale']! as String),
        reference: DateTime(i['referenceYear']! as int, 6, 15),
      ),
    ),
  );
  runSuite('dates/format-time', (i) {
    final [hour, minute] = (i['time']! as String).split(':');
    return Oito2Format(locale: i['locale']! as String).time(
      TimeOfDay(hour: int.parse(hour), minute: int.parse(minute)),
      use24Hour: i['use24Hour']! as bool,
    );
  });
  runSuite('dates/parse-time', (i) {
    final strings = Oito2Localizations.forLocale(
      localeOf(i['locale']! as String),
    );
    final time = Oito2TimeEntry.parseTime(
      i['text']! as String,
      am: strings.timeAm,
      pm: strings.timePm,
    );
    return time == null
        ? null
        : [
            for (final part in [time.hour, time.minute])
              part.toString().padLeft(2, '0'),
          ].join(':');
  });
  runSuite(
    'dates/week-number',
    (i) => oito2IsoWeekNumber(dayOf(i['date']! as String)),
  );

  runSuite('search/fold', (i) => foldText(i['text']! as String));
  runSuite('search/highlight', (i) {
    final text = i['text']! as String;
    // The vectors count code points and Dart counts UTF-16 units.
    int points(int offset) => text.substring(0, offset).runes.length;
    return [
      for (final range in Oito2HighlightedText.matches(
        text,
        i['query']! as String,
        queries: (i['queries']! as List).cast<String>(),
        splitWords: i['splitWords']! as bool,
        ignoreCase: i['ignoreCase']! as bool,
        wholeWords: i['wholeWords']! as bool,
        matchAll: i['matchAll']! as bool,
      ))
        [points(range.start), points(range.end)],
    ];
  });
  runSuite('search/rank-commands', (i) {
    final commands = [
      for (final c in (i['commands']! as List).cast<Map<String, Object?>>())
        Oito2Command(
          id: c['id']! as String,
          label: c['label']! as String,
          description: c['description'] as String?,
          group: c['group'] as String?,
          keywords: (c['keywords']! as List).cast<String>(),
          onInvoke: () {},
        ),
    ];
    return [
      for (final command in Oito2Commands.search(
        commands,
        i['query']! as String,
      ))
        command.id,
    ];
  });

  runSuite('password/strength', (i) {
    final strength = Oito2PasswordStrength.estimate(
      i['password']! as String,
      userInputs: (i['userInputs']! as List).cast<String>(),
    );
    return {
      'level': strength.level,
      'hints': [for (final hint in strength.hints) hint.name],
    };
  });
  test('password/strength: the hints are the constants of the suite', () {
    expect([
      for (final hint in Oito2PasswordHint.values) hint.name,
    ], Suite.load('password/strength').constants['hints']);
  });

  runSuite('qr/encode', (i) {
    try {
      final qr = oito2QrModules(
        i['data']! as String,
        errorLevel: Oito2QrErrorLevel.values.byName(i['errorLevel']! as String),
      );
      return {
        'moduleCount': qr.moduleCount,
        'rows': [
          for (final row in qr.modules)
            row.map((dark) => dark ? '1' : '0').join(),
        ],
      };
    } on ArgumentError {
      return {'error': 'tooLong'};
    }
  });

  runSuite(
    'files/accept',
    (i) => oito2FileMatchesTypes(
      XFile(
        '/tmp/${i['name']! as String}',
        name: i['name']! as String,
        mimeType: i['mimeType'] as String?,
      ),
      [
        for (final group in (i['groups']! as List).cast<Map<String, Object?>>())
          XTypeGroup(
            extensions: (group['extensions']! as List).cast<String>(),
            mimeTypes: (group['mimeTypes']! as List).cast<String>(),
          ),
      ],
    ),
  );
  runSuite(
    'files/mime-icon',
    (i) => Oito2FreedesktopIcons.forMimeType(i['mimeType']! as String).iconName,
  );
  runSuite(
    'files/gitignore-trim',
    (i) => Oito2GitignoreRule.trimTrailingSpaces(i['line']! as String),
  );
  runSuite('files/gitignore-match', (i) {
    final matcher = Oito2GitignoreMatcher.parse(
      i['text']! as String,
      ignoreCase: i['ignoreCase']! as bool,
    );
    return {
      'rules': [
        for (final rule in matcher.rules)
          {
            'line': rule.line,
            'pattern': rule.pattern,
            'negated': rule.negated,
            'directoryOnly': rule.directoryOnly,
            'anchored': rule.anchored,
            'isValid': rule.isValid,
          },
      ],
      'paths': [
        for (final p in (i['paths']! as List).cast<Map<String, Object?>>())
          () {
            final path = p['path']! as String;
            final isDirectory = p['isDirectory']! as bool;
            final match = matcher.match(path, isDirectory: isDirectory);
            return {
              'path': path,
              'isIgnored': matcher.isIgnored(path, isDirectory: isDirectory),
              'match': match == null
                  ? null
                  : {
                      'line': match.rule.line,
                      'pattern': match.rule.pattern,
                      'negated': match.rule.negated,
                      'path': match.path,
                    },
            };
          }(),
      ],
    };
  });
}
