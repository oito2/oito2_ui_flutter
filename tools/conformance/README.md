# OITO2 UI conformance

`tools/conformance` proves that the oito2_ui packages behave as the [OITO2 UI specification](https://github.com/oito2/oito2_ui/tree/main/spec) says. It runs every case of the specification's conformance vectors against the packages and fails when a result differs from the expected value.

## Contents

| Path | Content |
|---|---|
| `vectors/` | A copy of `conformance/` from a tagged release of [oito2/oito2_ui](https://github.com/oito2/oito2_ui): `index.json` and one JSON file per suite. |
| `vectors/source.json` | The repository, tag and commit the copy was taken from. |
| `test/src/l10n_manifest.g.dart` | The message manifest of the `oito2_ui_tokens` tests, copied from the same release: it calls each message of the text catalog by name. |
| `test/*_test.dart` | One runner for each suite: it reads the case input, calls the package and turns the result into the form of `expected`. |

`index_test.dart` checks that every suite of `index.json` has a runner and that `source.json` names the release of the specification version.

## Running

```bash
cd tools/conformance
flutter test
```

## Updating the vectors

When the product publishes a new release, copy its vectors from a local checkout of the product repository, then run the tests:

```bash
dart run tool/sync_conformance.dart ../oito2_ui v0.8.0
```

The script, run from the workspace root, reads the files of the tag with `git show`, so the checkout may be on any branch. It replaces `vectors/` and the message manifest and writes `vectors/source.json`. Until 1.0.0 the minor version of the packages follows the minor version of the specification they pass.
