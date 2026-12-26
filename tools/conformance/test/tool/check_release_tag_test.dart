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

import '../../../../tool/check_release_tag.dart' as tag;

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('check_release_tag');
    Directory('${root.path}/packages/oito2_ui_extras')
        .createSync(recursive: true);
    File('${root.path}/packages/oito2_ui_extras/pubspec.yaml')
        .writeAsStringSync('name: oito2_ui_extras\nversion: 0.8.0\n');
    File('${root.path}/packages/oito2_ui_extras/CHANGELOG.md')
        .writeAsStringSync('# Changelog\n\n## [0.8.0] - 2026-12-27\n\n- A.\n');
  });

  tearDown(() => root.delete(recursive: true));

  List<String> check(String name) => tag.checkReleaseTag(name, root: root.path);

  test('accepts a tag of a package with its version and section', () {
    expect(check('oito2_ui_extras-v0.8.0'), isEmpty);
    expect(
      tag.releaseTagDirectory('oito2_ui_extras-v0.8.0'),
      'packages/oito2_ui_extras',
    );
  });

  test('refuses a tag in another form', () {
    for (final name in ['v0.8.0', 'oito2_ui_extras-0.8.0', 'other-v0.8.0']) {
      expect(check(name), ['The tag $name is not <package>-v<version>.']);
    }
  });

  test('refuses a package missing from packages/', () {
    expect(check('oito2_ui_files-v0.8.0'), [
      'There is no package oito2_ui_files in packages/.',
    ]);
  });

  test('refuses a version the pubspec and the changelog do not have', () {
    expect(check('oito2_ui_extras-v0.8.1'), [
      'packages/oito2_ui_extras/pubspec.yaml has version 0.8.0, not 0.8.1.',
      'packages/oito2_ui_extras/CHANGELOG.md has no [0.8.1] section.',
    ]);
  });
}
