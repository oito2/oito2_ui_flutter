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

import '../../../../tool/release_notes.dart' as notes;

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('release_notes');
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'workspace:\n  - packages/b\n  - packages/a\n  - example\n',
    );
  });

  tearDown(() => root.delete(recursive: true));

  void changelog(String package, String text) {
    File('${root.path}/packages/$package/CHANGELOG.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }

  test('lists the packages of the workspace in its order', () {
    expect(
      notes.workspacePackages(
        File('${root.path}/pubspec.yaml').readAsStringSync(),
      ),
      ['b', 'a'],
    );
  });

  test('takes the section of the version, with headings lowered', () {
    expect(
      notes.changelogSection(
        '# Changelog\n\n## [Unreleased]\n\n## [1.0.0]\n\n### Added\n\n'
            '- One.\n\n## [0.9.0]\n\n- Old.\n',
        '1.0.0',
      ),
      '#### Added\n\n- One.',
    );
    expect(notes.changelogSection('## [0.9.0]\n', '1.0.0'), isNull);
  });

  test('joins the sections of every package with the version', () {
    changelog('a', '## [1.0.0]\n\n- A.\n');
    changelog('b', '## [1.0.0]\n\n- B.\n');

    expect(
      notes.releaseNotes('1.0.0', root: root.path),
      '## b 1.0.0\n\n<https://pub.dev/packages/b/versions/1.0.0>\n\n- B.\n\n'
      '## a 1.0.0\n\n<https://pub.dev/packages/a/versions/1.0.0>\n\n- A.',
    );
  });

  test('returns null when no package has the version', () {
    changelog('a', '## [0.9.0]\n\n- A.\n');
    expect(notes.releaseNotes('1.0.0', root: root.path), isNull);
  });
}
