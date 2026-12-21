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

// Runs the syntax, format, password, QR code and file suites.

import 'package:flutter_test/flutter_test.dart';
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_extras/oito2_ui_extras.dart';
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
