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

import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import '../docs/api_reference.g.dart';
import '../docs/doc_widgets.dart';
import '../docs/markdown.dart';

/// The packages whose changelogs the changelog page shows, in order: the
/// documented packages of the generated API reference.
const changelogPackages = documentedPackages;

/// A documentation page built from the Markdown file at [asset].
class MarkdownDocPage extends StatefulWidget {
  /// Creates a page for the Markdown [asset].
  const MarkdownDocPage({
    super.key,
    required this.title,
    required this.asset,
    this.description,
  });

  /// The page title.
  final String title;

  /// The lead paragraph.
  final String? description;

  /// The asset path of the Markdown file.
  final String asset;

  @override
  State<MarkdownDocPage> createState() => _MarkdownDocPageState();
}

/// Loads the Markdown file once, and again only when the asset changes.
class _MarkdownDocPageState extends State<MarkdownDocPage> {
  Future<String>? _source;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _source ??= DefaultAssetBundle.of(context).loadString(widget.asset);
  }

  @override
  void didUpdateWidget(MarkdownDocPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _source = DefaultAssetBundle.of(context).loadString(widget.asset);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _source,
      builder: (context, snapshot) => DocPage(
        title: widget.title,
        description: widget.description,
        children: [
          if (snapshot.data case final source?)
            ...markdownWidgets(source)
          else if (snapshot.hasError)
            const DocNote('This page could not be loaded.')
          else
            const Center(
              child: Oito2CircularProgressIndicator(
                semanticsLabel: 'Loading the page',
              ),
            ),
        ],
      ),
    );
  }
}

/// The changelogs of every package, one section each, with every version
/// collapsed until it is opened.
class ChangelogPage extends StatefulWidget {
  /// Creates the changelog page.
  const ChangelogPage({super.key});

  @override
  State<ChangelogPage> createState() => _ChangelogPageState();
}

/// Loads and parses the changelogs once.
class _ChangelogPageState extends State<ChangelogPage> {
  Future<List<List<_ChangelogVersion>>>? _changelogs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    _changelogs ??= Future.wait([
      for (final package in changelogPackages)
        bundle
            .loadString('assets/docs/changelog/$package.md')
            .then(_changelogVersions),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<_ChangelogVersion>>>(
      future: _changelogs,
      builder: (context, snapshot) => DocPage(
        title: 'Changelog',
        description:
            'The notable changes of each package, newest first; open a '
            'version to read its changes. The packages follow semantic '
            'versioning.',
        children: [
          if (snapshot.data case final changelogs?)
            for (var i = 0; i < changelogPackages.length; i++) ...[
              DocHeading(changelogPackages[i]),
              for (final version in changelogs[i])
                _ChangelogVersionView(version),
            ]
          else if (snapshot.hasError)
            const DocNote('The changelogs could not be loaded.')
          else
            const Center(
              child: Oito2CircularProgressIndicator(
                semanticsLabel: 'Loading the changelogs',
              ),
            ),
        ],
      ),
    );
  }
}

/// A version of a changelog: the title of its `##` heading and the blocks
/// under it.
typedef _ChangelogVersion = ({String title, List<MdBlock> blocks});

/// The title of the `[Unreleased]` section of a changelog.
const unreleasedTitle = 'Unreleased (in development)';

/// The note at the top of the `[Unreleased]` section of a changelog.
const unreleasedNote =
    'These changes are on the main branch, which this showcase runs, but '
    'not yet on pub.dev: they ship in the next release.';

/// Returns the versions of the changelog [source], in order; the blocks
/// before the first `##` heading are left out. The `[Unreleased]` section
/// gets [unreleasedTitle] and starts with [unreleasedNote], and is left out
/// when it holds no changes, as in a build of a release.
List<_ChangelogVersion> _changelogVersions(String source) {
  final versions = <_ChangelogVersion>[];
  for (final block in parseMarkdown(source)) {
    if (block case MdHeading(level: 2, :final text)) {
      final title = headingText(text);
      versions.add(
        title.toLowerCase() == 'unreleased'
            ? (
                title: unreleasedTitle,
                blocks: [const MdParagraph('*$unreleasedNote*')],
              )
            : (title: title, blocks: []),
      );
    } else if (versions.isNotEmpty) {
      versions.last.blocks.add(block);
    }
  }
  // An empty [Unreleased] section holds only its note.
  return [
    for (final version in versions)
      if (!(version.title == unreleasedTitle && version.blocks.length == 1))
        version,
  ];
}

/// A collapsed section of one changelog version, whose changes are built
/// only once it is opened.
class _ChangelogVersionView extends StatelessWidget {
  const _ChangelogVersionView(this.version);

  final _ChangelogVersion version;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Oito2Spacing.sm),
      child: Oito2Expandable(
        header: Text(version.title),
        child: Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: markdownBlockWidgets(version.blocks, levelOffset: 1),
          ),
        ),
      ),
    );
  }
}
