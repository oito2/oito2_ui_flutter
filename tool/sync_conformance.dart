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
/// `dart run tool/sync_conformance.dart ../oito2_ui v0.6.0`. It reads the
/// files of [tag] with `git show`, so the product checkout may be on any
/// branch and needs no network: every file under `conformance/` goes to
/// `tools/conformance/vectors/`, the generated message manifest of the
/// tokens package goes to `tools/conformance/test/src/`, and
/// `tools/conformance/vectors/source.json` records the repository, the tag
/// and its commit.
///
/// Every file is read before anything is written, and the new vectors are
/// written to a staging folder that replaces the previous vectors only once
/// it is complete, so a failure leaves the previous copy untouched.
library;

import 'dart:convert';
import 'dart:io';

/// The message manifest of the tokens package, in the product repository.
const _manifest = 'packages/dart/oito2_ui_tokens/test/src/l10n_manifest.g.dart';

/// The folder the vectors are copied to, relative to the workspace root.
const vectorsFolder = 'tools/conformance/vectors';

/// The file the message manifest is copied to, relative to the workspace
/// root.
const manifestCopy = 'tools/conformance/test/src/l10n_manifest.g.dart';

/// The repository recorded when the product checkout has no GitHub origin.
const _defaultRepository = 'oito2/oito2_ui';

/// Runs git in the product repository with [args] and returns its standard
/// output as bytes.
typedef GitRunner = Future<List<int>> Function(List<String> args);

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
    final count = await syncConformance(
      tag: tag,
      git: (args) => _git(repository, args),
    );
    stdout.writeln('Copied $count files of $tag to $vectorsFolder.');
  } on SyncException catch (e) {
    stderr.writeln('error: ${e.message}');
    exitCode = 1;
  } on ProcessException catch (e) {
    stderr.writeln('error: could not run git: ${e.message}');
    exitCode = 1;
  } on FileSystemException catch (e) {
    stderr.writeln('error: ${e.message}: ${e.path}');
    exitCode = 1;
  }
}

/// Copies the conformance vectors and the message manifest of [tag], read
/// through [git], into the workspace at [root].
///
/// Returns the number of vector files copied. Throws a [SyncException]
/// when [tag] has no `conformance/` folder or git fails; the previous
/// vectors and manifest are kept in both cases.
Future<int> syncConformance({
  required String tag,
  required GitRunner git,
  String root = '.',
}) async {
  Future<String> text(List<String> args) async =>
      utf8.decode(await git(args)).trim();

  // A tag that starts with a dash would read as an option of git.
  if (tag.startsWith('-')) throw SyncException('invalid tag $tag');
  final commit = await text(['rev-parse', '--verify', '$tag^{commit}']);
  // NUL-separated names, which git doesn't quote, read from the resolved
  // commit, so every file comes from the same commit as the list.
  final paths = utf8
      .decode(
        await git([
          'ls-tree',
          '-r',
          '-z',
          '--name-only',
          commit,
          '--',
          'conformance',
        ]),
      )
      .split('\x00')
      .where((path) => path.isNotEmpty)
      .toList();
  if (paths.isEmpty) {
    throw SyncException('$tag has no conformance/ folder');
  }
  final files = <String, List<int>>{
    for (final path in paths)
      path.substring('conformance/'.length): await git([
        'show',
        '$commit:$path',
      ]),
  };
  final manifest = await git(['show', '$commit:$_manifest']);
  final source = {
    'repository': _repositoryName(await _originOf(git)),
    'tag': tag,
    'commit': commit,
  };
  files['source.json'] = utf8.encode(
    '${const JsonEncoder.withIndent('  ').convert(source)}\n',
  );

  final target = Directory('$root/$vectorsFolder');
  final staging = Directory('${target.path}.tmp');
  if (staging.existsSync()) staging.deleteSync(recursive: true);
  for (final MapEntry(key: path, value: bytes) in files.entries) {
    File('${staging.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }
  final manifestStaging = File('$root/$manifestCopy.tmp')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(manifest);
  if (target.existsSync()) target.deleteSync(recursive: true);
  staging.renameSync(target.path);
  manifestStaging.renameSync('$root/$manifestCopy');
  return paths.length;
}

/// Returns the URL of the `origin` remote read through [git], or null when
/// there is none.
Future<String?> _originOf(GitRunner git) async {
  try {
    final url = utf8.decode(await git(['remote', 'get-url', 'origin'])).trim();
    return url.isEmpty ? null : url;
  } on SyncException {
    return null;
  }
}

/// Returns the `owner/name` of the GitHub repository at [url], or the
/// default product repository when [url] is null or not on GitHub.
String _repositoryName(String? url) {
  final match = RegExp(r'github\.com[:/]([^/]+/[^/]+?)(?:\.git)?/?$')
      .firstMatch(url ?? '');
  return match?.group(1) ?? _defaultRepository;
}

/// Runs `git -C [repository]` with [args] and returns its standard output.
///
/// Throws a [SyncException] when git exits with an error.
Future<List<int>> _git(String repository, List<String> args) async {
  final result = await Process.run('git', [
    '-C',
    repository,
    ...args,
  ], stdoutEncoding: null);
  if (result.exitCode != 0) {
    throw SyncException(
      'git ${args.join(' ')} failed: ${(result.stderr as String).trim()}',
    );
  }
  return result.stdout as List<int>;
}

/// A failure to read the vectors from the product repository.
class SyncException implements Exception {
  /// Creates the failure with [message].
  SyncException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => 'SyncException: $message';
}
