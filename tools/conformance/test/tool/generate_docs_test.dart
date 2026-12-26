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

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/src/dart_literal.dart';

void main() {
  test('dartLiteral escapes what a Dart string literal cannot hold', () {
    expect(dartLiteral('a\r\nb\tc'), r"'a\r\nb\tc'");
    expect(dartLiteral(r"it's $x \"), r"'it\'s \$x \\'");
  });

  test('generate_docs rejects an unknown argument without writing', () async {
    final result = await Process.run('dart', [
      'run',
      'tool/generate_docs.dart',
      '--chek',
    ], workingDirectory: '../..');

    expect(result.exitCode, 64, reason: '${result.stderr}');
    expect('${result.stdout}', isNot(contains('Wrote')));
    // `dart run` compiles the generator and the analyzer first, which can
    // take longer than the default 30 seconds on a busy machine.
  }, timeout: const Timeout(Duration(minutes: 3)));
}
