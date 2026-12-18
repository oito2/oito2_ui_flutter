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

/// Copies the conformance vectors of an OITO2 UI release into
/// `tools/conformance`.
///
/// Usage: `dart run tool/sync_conformance.dart <product-repository> <tag>`,
/// from the workspace root, such as
/// `dart run tool/sync_conformance.dart ../oito2_ui v0.5.0`. It reads the
/// files of [tag] with `git show`, so the product checkout may be on any
/// branch and needs no network: every file under `conformance/` goes to
/// `tools/conformance/vectors/`, the generated message manifest of the
/// tokens package goes to `tools/conformance/test/src/`, and
/// `tools/conformance/vectors/source.json` records the tag and its commit.
/// The previous vectors are removed first.
library;

import 'dart:convert';
import 'dart:io';

/// The message manifest of the tokens package, in the product repository.
const _manifest = 'packages/dart/oito2_ui_tokens/test/src/l10n_manifest.g.dart';

/// The folder the vectors are copied to.
const _vectors = 'tools/conformance/vectors';

/// The file the message manifest is copied to.
const _manifestCopy = 'tools/conformance/test/src/l10n_manifest.g.dart';

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/sync_conformance.dart <product-repository> <tag>',
    );
    exitCode = 64;
    return;
  }
  final [repository, tag] = args;
  try {
    final commit = (await _git(repository, [
      'rev-parse',
      '--verify',
      '$tag^{commit}',
    ])).trim();
    final files = LineSplitter.split(
      await _git(repository, [
        'ls-tree',
        '-r',
        '--name-only',
        tag,
        '--',
        'conformance',
      ]),
    ).toList();
    if (files.isEmpty) {
      throw _SyncException('$tag has no conformance/ folder');
    }

    final target = Directory(_vectors);
    if (target.existsSync()) target.deleteSync(recursive: true);
    for (final path in files) {
      final out = File('$_vectors/${path.substring('conformance/'.length)}');
      out.parent.createSync(recursive: true);
      out.writeAsStringSync(await _git(repository, ['show', '$tag:$path']));
    }
    File(_manifestCopy)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(await _git(repository, ['show', '$tag:$_manifest']));
    File('$_vectors/source.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'repository': 'oito2/oito2_ui', 'tag': tag, 'commit': commit})}\n',
    );
    stdout.writeln(
      'Copied ${files.length} files of $tag ($commit) to $_vectors.',
    );
  } on _SyncException catch (e) {
    stderr.writeln('error: ${e.message}');
    exitCode = 1;
  }
}

/// Runs `git -C [repository]` with [args] and returns its standard output.
///
/// Throws a [_SyncException] when git exits with an error.
Future<String> _git(String repository, List<String> args) async {
  final result = await Process.run('git', ['-C', repository, ...args]);
  if (result.exitCode != 0) {
    throw _SyncException(
      'git ${args.join(' ')} failed: ${(result.stderr as String).trim()}',
    );
  }
  return result.stdout as String;
}

/// A failure to read the vectors from the product repository.
class _SyncException implements Exception {
  /// Creates the failure with [message].
  _SyncException(this.message);

  /// What went wrong.
  final String message;
}
