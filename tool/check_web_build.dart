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

/// Checks the showcase's web build: the base path, the content security
/// policy, that every file index.html links to exists, and that the engine
/// and fonts come from the site itself.
///
/// Usage: `dart run tool/check_web_build.dart <build/web> <base href>`
///
/// Exits with code 64 on wrong arguments and 1 when a check fails.
library;

import 'dart:io';

/// The directives the content security policy must contain, each with the
/// sources it must list.
const requiredPolicy = {
  'default-src': ["'self'"],
  'object-src': ["'none'"],
  'base-uri': ["'self'"],
};

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('Usage: check_web_build.dart <build dir> <base href>');
    exit(64);
  }
  final root = Directory(args[0]);
  final problems = checkWebBuild(root, args[1]);
  if (problems.isEmpty) {
    stdout.writeln('The web build in ${root.path} is complete.');
    return;
  }
  problems.forEach(stderr.writeln);
  exit(1);
}

/// Returns the problems of the web build in [root] served under [base],
/// or an empty list when there are none.
List<String> checkWebBuild(Directory root, String base) {
  final problems = <String>[];

  // Resolves a path relative to the build folder.
  File file(String path) => File('${root.path}/$path');

  final index = file('index.html');
  if (!index.existsSync()) return ['${index.path} is missing.'];
  final html = index.readAsStringSync();

  if (!html.contains('<base href="$base">')) {
    problems.add('index.html does not set <base href="$base">.');
  }
  final policy = RegExp(
    r'http-equiv="Content-Security-Policy"\s+content="([^"]*)"',
  ).firstMatch(html)?.group(1);
  if (policy == null) {
    problems.add('index.html has no Content-Security-Policy.');
  } else {
    problems.addAll(checkContentSecurityPolicy(policy));
  }

  // Links resolve against the base path, which maps to the build folder.
  final links = RegExp(r'''(?:href|src)="([^"]+)"''').allMatches(html);
  for (final match in links) {
    final link = match.group(1)!;
    if (link == base ||
        link.startsWith('http:') ||
        link.startsWith('https:') ||
        link.startsWith('data:') ||
        link.startsWith('#')) {
      continue;
    }
    final path = link.startsWith(base) ? link.substring(base.length) : link;
    if (!file(path).existsSync()) problems.add('$link is missing.');
  }

  final bootstrap = file('flutter_bootstrap.js');
  if (!bootstrap.existsSync()) {
    problems.add('flutter_bootstrap.js is missing.');
  } else if (!bootstrap.readAsStringSync().contains('fontFallbackBaseUrl')) {
    problems.add('flutter_bootstrap.js keeps the font fallback on a CDN.');
  }
  if (!file('canvaskit/canvaskit.wasm').existsSync()) {
    problems.add(
      'CanvasKit is not bundled; build with --no-web-resources-cdn.',
    );
  }
  return problems;
}

/// The directives that decide which scripts run.
const _scriptDirectives = {'script-src', 'default-src'};

/// Returns the problems of the content security [policy]: a directive of
/// [requiredPolicy] that is missing or lacks its sources, `'unsafe-eval'`
/// or `*` anywhere, `'unsafe-inline'` or `data:` for scripts, or a source
/// on another origin (any `http:` or `https:` source). A repeated directive
/// counts once, by its first occurrence, as browsers read it. Returns an
/// empty list when there are none.
List<String> checkContentSecurityPolicy(String policy) {
  final directives = <String, List<String>>{};
  for (final directive in policy.split(';')) {
    final words = directive.trim().split(RegExp(r'\s+'));
    if (words.first.isEmpty) continue;
    directives.putIfAbsent(words.first.toLowerCase(), () => words.sublist(1));
  }
  return [
    for (final MapEntry(key: name, value: sources) in requiredPolicy.entries)
      for (final source in sources)
        if (!(directives[name]?.contains(source) ?? false))
          'The Content-Security-Policy does not set $name $source.',
    for (final MapEntry(key: name, value: sources) in directives.entries)
      for (final source in sources)
        if (source == "'unsafe-eval'" || source == '*')
          'The Content-Security-Policy allows $source in $name.'
        else if (_scriptDirectives.contains(name) &&
            (source == "'unsafe-inline'" || source == 'data:'))
          'The Content-Security-Policy allows $source scripts in $name.'
        else if (source.startsWith('http:') || source.startsWith('https:'))
          'The Content-Security-Policy allows the origin $source in $name.',
  ];
}
