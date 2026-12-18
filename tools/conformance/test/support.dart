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

// Loads the conformance suites and compares results with their expected
// values.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';

/// The folder the vectors are copied to by `tool/sync_conformance.dart`.
const vectorsDirectory = 'vectors';

/// A conformance suite: its cases, constants and number tolerance.
class Suite {
  /// Creates a suite from the decoded JSON of its file.
  Suite.fromJson(this.id, Map<String, Object?> json)
    : tolerance = (json['tolerance'] as num?)?.toDouble(),
      constants = (json['constants'] as Map<String, Object?>?) ?? const {},
      cases = [
        for (final c in json['cases']! as List)
          Case.fromJson(c as Map<String, Object?>),
      ];

  /// Reads the suite [id] from [vectorsDirectory].
  factory Suite.load(String id) => Suite.fromJson(
    id,
    jsonDecode(File('$vectorsDirectory/$id.json').readAsStringSync())
        as Map<String, Object?>,
  );

  /// The suite id, such as `color/contrast-ratio`.
  final String id;

  /// The absolute tolerance for numbers, or null for exact comparison.
  final double? tolerance;

  /// The values the rule uses for every case.
  final Map<String, Object?> constants;

  /// The cases of the suite.
  final List<Case> cases;
}

/// One case of a suite: an input and the value expected for it.
class Case {
  /// Creates a case from its decoded JSON.
  Case.fromJson(Map<String, Object?> json)
    : name = json['name'] as String?,
      input = json['input']! as Map<String, Object?>,
      expected = json['expected'];

  /// The optional name of the case.
  final String? name;

  /// The input values.
  final Map<String, Object?> input;

  /// The expected result.
  final Object? expected;

  /// A short description of the case for the test name.
  String get description {
    final text = name ?? jsonEncode(input);
    return text.length > 120 ? '${text.substring(0, 117)}...' : text;
  }
}

/// Defines one test for each case of the suite [id], comparing what
/// [run] returns for the case's input with its expected value.
void runSuite(String id, Object? Function(Map<String, Object?> input) run) {
  final suite = Suite.load(id);
  group(id, () {
    for (final c in suite.cases) {
      test(c.description, () {
        expect(run(c.input), conforms(c.expected, suite.tolerance));
      });
    }
  });
}

/// Like [runSuite] for a rule whose result comes asynchronously.
void runSuiteAsync(
  String id,
  Future<Object?> Function(Map<String, Object?> input) run,
) {
  final suite = Suite.load(id);
  group(id, () {
    for (final c in suite.cases) {
      test(c.description, () async {
        expect(await run(c.input), conforms(c.expected, suite.tolerance));
      });
    }
  });
}

/// Like [runSuite] for a rule measured on built widgets.
void runWidgetSuite(
  String id,
  Future<Object?> Function(WidgetTester tester, Map<String, Object?> input) run,
) {
  final suite = Suite.load(id);
  group(id, () {
    for (final c in suite.cases) {
      testWidgets(c.description, (tester) async {
        expect(
          await run(tester, c.input),
          conforms(c.expected, suite.tolerance),
        );
      });
    }
  });
}

/// Returns a matcher of a JSON-like [expected] value: maps, lists,
/// strings, booleans and null compare exactly, and numbers within
/// [tolerance] when it is given.
Matcher conforms(Object? expected, double? tolerance) =>
    tolerance == null ? equals(expected) : _Conforms(expected, tolerance);

class _Conforms extends Matcher {
  const _Conforms(this.expected, this.tolerance);

  final Object? expected;
  final double tolerance;

  @override
  bool matches(Object? item, Map<dynamic, dynamic> matchState) =>
      _equal(item, expected);

  bool _equal(Object? actual, Object? expected) => switch ((actual, expected)) {
    (final num a, final num e) => (a - e).abs() <= tolerance,
    (final List<Object?> a, final List<Object?> e) =>
      a.length == e.length &&
          [for (var i = 0; i < a.length; i++) i]
              .every((i) => _equal(a[i], e[i])),
    (final Map<Object?, Object?> a, final Map<Object?, Object?> e) =>
      a.length == e.length &&
          e.keys.every((k) => a.containsKey(k) && _equal(a[k], e[k])),
    _ => actual == expected,
  };

  @override
  Description describe(Description description) => description
      .add('conforms to ')
      .addDescriptionOf(expected)
      .add(' within $tolerance');
}

/// Returns [color] as `#RRGGBB`, with `AA` appended when it isn't opaque.
String hex(Color color) {
  final argb = color.toARGB32();
  final rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  final alpha = (argb >>> 24) & 0xFF;
  final suffix = alpha == 0xFF ? '' : alpha.toRadixString(16).padLeft(2, '0');
  return '#$rgb$suffix'.toUpperCase();
}

/// Returns the color written as `#RRGGBB` or `#RRGGBBAA` in [value].
Color color(String value) {
  final digits = value.substring(1);
  final rgb = int.parse(digits.substring(0, 6), radix: 16);
  final alpha = digits.length == 8
      ? int.parse(digits.substring(6), radix: 16)
      : 0xFF;
  return Color(alpha << 24 | rgb);
}

/// Returns the number of a JSON value, reading the strings `NaN`,
/// `Infinity` and `-Infinity`.
double number(Object? value) => switch (value) {
  'NaN' => double.nan,
  'Infinity' => double.infinity,
  '-Infinity' => double.negativeInfinity,
  final num n => n.toDouble(),
  _ => throw ArgumentError.value(value, 'value', 'Not a number'),
};

/// Returns [value] as a JSON number, or as `NaN`, `Infinity` or
/// `-Infinity` when it isn't finite.
Object jsonNumber(double value) => value.isFinite
    ? value
    : value.isNaN
    ? 'NaN'
    : value > 0
    ? 'Infinity'
    : '-Infinity';
