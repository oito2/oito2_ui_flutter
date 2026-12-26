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

import '../../../../tool/check_web_build.dart' as check;

/// The content security policy of the showcase.
const _policy =
    "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; "
    "object-src 'none'; base-uri 'self'";

void main() {
  group('checkContentSecurityPolicy', () {
    test('accepts the policy of the showcase', () {
      expect(check.checkContentSecurityPolicy(_policy), isEmpty);
    });

    test('reports a required directive that is missing or weaker', () {
      expect(
        check.checkContentSecurityPolicy("default-src *; object-src 'none'"),
        [
          "The Content-Security-Policy does not set default-src 'self'.",
          "The Content-Security-Policy does not set base-uri 'self'.",
          'The Content-Security-Policy allows * in default-src.',
        ],
      );
    });

    test("reports 'unsafe-eval' and sources on other origins", () {
      expect(
        check.checkContentSecurityPolicy(
          "script-src 'self' 'unsafe-eval' https://cdn.example; "
          "img-src http:; $_policy",
        ),
        [
          "The Content-Security-Policy allows 'unsafe-eval' in script-src.",
          'The Content-Security-Policy allows the origin https://cdn.example '
              'in script-src.',
          'The Content-Security-Policy allows the origin http: in img-src.',
        ],
      );
    });

    test("reports inline and data: scripts and a wildcard source", () {
      expect(
        check.checkContentSecurityPolicy(
          "script-src 'self' 'unsafe-inline' data:; connect-src *; $_policy",
        ),
        [
          "The Content-Security-Policy allows 'unsafe-inline' scripts in "
              'script-src.',
          'The Content-Security-Policy allows data: scripts in script-src.',
          'The Content-Security-Policy allows * in connect-src.',
        ],
      );
    });

    test('reads a repeated directive by its first occurrence', () {
      expect(
        check.checkContentSecurityPolicy(
          "default-src 'self' 'unsafe-inline'; $_policy",
        ),
        [
          "The Content-Security-Policy allows 'unsafe-inline' scripts in "
              'default-src.',
        ],
      );
    });
  });

  group('checkWebBuild', () {
    late Directory root;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('check_web_build');
      for (final path in ['main.dart.js', 'canvaskit/canvaskit.wasm']) {
        File('${root.path}/$path').createSync(recursive: true);
      }
      File(
        '${root.path}/flutter_bootstrap.js',
      ).writeAsStringSync('_flutter.loader.load({fontFallbackBaseUrl: "a"})');
    });

    tearDown(() => root.delete(recursive: true));

    void writeIndex(String policy) {
      File('${root.path}/index.html').writeAsStringSync(
        '<base href="/app/">\n'
        '<meta http-equiv="Content-Security-Policy"\n'
        '      content="$policy">\n'
        '<script src="main.dart.js"></script>',
      );
    }

    test('accepts a complete build', () {
      writeIndex(_policy);
      expect(check.checkWebBuild(root, '/app/'), isEmpty);
    });

    test('reads the policy of index.html', () {
      writeIndex("default-src 'self'; object-src 'none'");
      expect(check.checkWebBuild(root, '/app/'), [
        "The Content-Security-Policy does not set base-uri 'self'.",
      ]);
    });

    test('reports a missing linked file', () {
      writeIndex(_policy);
      File('${root.path}/main.dart.js').deleteSync();
      expect(check.checkWebBuild(root, '/app/'), ['main.dart.js is missing.']);
    });

    test('reports a wrong base path', () {
      writeIndex(_policy);
      expect(
        check.checkWebBuild(root, '/other/'),
        contains('index.html does not set <base href="/other/">.'),
      );
    });
  });
}
