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

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/sync_conformance.dart' as sync;

/// The manifest path of the tokens package in the product repository.
const _manifest = 'packages/dart/oito2_ui_tokens/test/src/l10n_manifest.g.dart';

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('sync_conformance');
    File('${root.path}/${sync.vectorsFolder}/old.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('old');
    File('${root.path}/${sync.manifestCopy}')
      ..createSync(recursive: true)
      ..writeAsStringSync('old manifest');
  });

  tearDown(() => root.delete(recursive: true));

  /// A git runner that serves [files] of tag v1 at commit abc and fails on
  /// anything else, with [origin] as the URL of the origin remote.
  sync.GitRunner fakeGit(
    Map<String, String> files, {
    String? origin = 'git@github.com:someone/oito2_ui.git',
  }) {
    return (args) async {
      final text = switch (args) {
        ['rev-parse', '--verify', 'v1^{commit}'] => 'abc\n',
        ['ls-tree', '-r', '-z', '--name-only', 'abc', '--', 'conformance'] =>
          files.keys.where((p) => p.startsWith('conformance/')).join('\x00'),
        ['show', final spec]
            when spec.startsWith('abc:') &&
                files.containsKey(spec.substring(4)) =>
          files[spec.substring(4)],
        ['remote', 'get-url', 'origin'] when origin != null => origin,
        _ => throw sync.SyncException('git ${args.join(' ')} failed'),
      };
      return utf8.encode(text!);
    };
  }

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  test('copies the vectors, the manifest and the source of the tag', () async {
    final count = await sync.syncConformance(
      tag: 'v1',
      root: root.path,
      git: fakeGit({
        'conformance/a.json': '{"a": 1}',
        'conformance/nested/b.json': '{"b": 2}',
        _manifest: 'new manifest',
      }),
    );

    expect(count, 2);
    final vectors = sync.vectorsFolder;
    expect(read('$vectors/a.json'), '{"a": 1}');
    expect(read('$vectors/nested/b.json'), '{"b": 2}');
    expect(File('${root.path}/$vectors/old.json').existsSync(), isFalse);
    expect(read(sync.manifestCopy), 'new manifest');
    expect(jsonDecode(read('$vectors/source.json')), {
      'repository': 'someone/oito2_ui',
      'tag': 'v1',
      'commit': 'abc',
    });
    expect(Directory('${root.path}/$vectors.tmp').existsSync(), isFalse);
  });

  test(
    'keeps the previous copy when a file of the tag cannot be read',
    () async {
      final run = sync.syncConformance(
        tag: 'v1',
        root: root.path,
        git: fakeGit({'conformance/a.json': '{"a": 1}'}),
      );

      await expectLater(run, throwsA(isA<sync.SyncException>()));
      expect(read('${sync.vectorsFolder}/old.json'), 'old');
      expect(
        File('${root.path}/${sync.vectorsFolder}/a.json').existsSync(),
        isFalse,
      );
      expect(read(sync.manifestCopy), 'old manifest');
    },
  );

  test('copies a file whose name git would quote', () async {
    await sync.syncConformance(
      tag: 'v1',
      root: root.path,
      git: fakeGit({
        'conformance/a "b".json': '{"a": 1}',
        _manifest: 'new manifest',
      }),
    );
    expect(read('${sync.vectorsFolder}/a "b".json'), '{"a": 1}');
  });

  test('refuses a tag that git would read as an option', () async {
    final run = sync.syncConformance(
      tag: '--output=x',
      root: root.path,
      git: (args) async => throw StateError('git ran: ${args.join(' ')}'),
    );
    await expectLater(run, throwsA(isA<sync.SyncException>()));
  });

  test('fails without touching the copy when the tag has no vectors', () async {
    final run = sync.syncConformance(
      tag: 'v1',
      root: root.path,
      git: fakeGit({_manifest: 'new manifest'}),
    );

    await expectLater(run, throwsA(isA<sync.SyncException>()));
    expect(read('${sync.vectorsFolder}/old.json'), 'old');
  });

  test(
    'records the product repository when the origin is not on GitHub',
    () async {
      await sync.syncConformance(
        tag: 'v1',
        root: root.path,
        git: fakeGit({
          'conformance/a.json': '{}',
          _manifest: 'm',
        }, origin: null),
      );

      final source = jsonDecode(read('${sync.vectorsFolder}/source.json'));
      expect((source as Map<String, Object?>)['repository'], 'oito2/oito2_ui');
    },
  );
}
