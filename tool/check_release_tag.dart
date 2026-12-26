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

/// Checks a package release tag, `<package>-v<version>`: the package must
/// be under packages/, with that version in its pubspec.yaml and a section
/// for it in its CHANGELOG.md. Prints the package folder.
///
/// Usage: `dart run tool/check_release_tag.dart <tag>`
///
/// Exits with code 64 on wrong arguments and 1 when the tag doesn't match
/// the package, printing each problem.
library;

import 'dart:io';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: check_release_tag.dart <package>-v<version>');
    exitCode = 64;
    return;
  }
  final problems = checkReleaseTag(args[0]);
  if (problems.isNotEmpty) {
    for (final problem in problems) {
      stderr.writeln('::error::$problem');
    }
    exitCode = 1;
    return;
  }
  stdout.writeln(releaseTagDirectory(args[0]));
}

/// The form of a package release tag: the package name, then `-v` and the
/// version.
final _tagPattern = RegExp(r'^(oito2_ui[a-z0-9_]*)-v(\d+\.\d+\.\d+)$');

/// Returns the folder of the package [tag] releases, relative to the
/// workspace root, such as `packages/oito2_ui`.
///
/// Throws a [FormatException] when [tag] is not `<package>-v<version>`.
String releaseTagDirectory(String tag) {
  final match = _tagPattern.firstMatch(tag);
  if (match == null) throw FormatException('Not a release tag', tag);
  return 'packages/${match.group(1)}';
}

/// Returns the problems of [tag] for the workspace at [root]: a tag that
/// is not `<package>-v<version>`, a package missing from packages/, a
/// pubspec.yaml with another version, or a CHANGELOG.md without a section
/// for the version. Returns an empty list when there are none.
List<String> checkReleaseTag(String tag, {String root = '.'}) {
  final match = _tagPattern.firstMatch(tag);
  if (match == null) return ['The tag $tag is not <package>-v<version>.'];
  final package = match.group(1)!;
  final version = match.group(2)!;
  final directory = 'packages/$package';
  final pubspec = File('$root/$directory/pubspec.yaml');
  if (!pubspec.existsSync()) {
    return ['There is no package $package in packages/.'];
  }
  final pubspecVersion = RegExp(
    r'^version:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync())?.group(1);
  final changelog = File('$root/$directory/CHANGELOG.md');
  final hasSection =
      changelog.existsSync() &&
      changelog.readAsLinesSync().any(
        (line) => line.startsWith('## [$version]'),
      );
  return [
    if (pubspecVersion != version)
      '$directory/pubspec.yaml has version $pubspecVersion, not $version.',
    if (!hasSection) '$directory/CHANGELOG.md has no [$version] section.',
  ];
}
