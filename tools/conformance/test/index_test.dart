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

// Checks that every suite of the copied vectors has a runner and that the
// copy records the release it came from.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Returns the decoded JSON object of the file [name] in the vectors.
Map<String, Object?> _read(String name) =>
    jsonDecode(File('$vectorsDirectory/$name').readAsStringSync())
        as Map<String, Object?>;

void main() {
  test('every suite of the index has a runner', () {
    final suites = (_read('index.json')['suites']! as List).cast<String>();
    final sources = [
      for (final file in Directory('test').listSync())
        if (file is File && file.path.endsWith('_test.dart'))
          file.readAsStringSync(),
    ].join('\n');
    final missing = [
      for (final suite in suites)
        if (!RegExp("run(Widget)?Suite(Async)?\\(\\s*'$suite'")
            .hasMatch(sources))
          suite,
    ];
    expect(missing, isEmpty);
  });

  test('the vectors come from the release of their spec version', () {
    final spec = _read('index.json')['spec']! as String;
    final source = _read('source.json');
    expect(source['repository'], 'oito2/oito2_ui');
    expect(source['tag'], 'v$spec');
    expect(source['commit'], matches(RegExp(r'^[0-9a-f]{40}$')));
  });
}
