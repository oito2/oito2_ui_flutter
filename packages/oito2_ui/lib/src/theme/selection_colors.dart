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

import '../foundation/contrast.dart';
import '../tokens/colors.dart';
import 'extensions/chrome_colors.dart';
import 'extensions/semantic_colors.dart';

/// The colors of a selected or focused item of a collection over one
/// background: a list, a tree, a table, the options of a select or an
/// autocomplete field, the results of the command palette, or a sidebar
/// or a navigation bar or rail.
///
/// - [selection] is the primary text color at [Oito2Opacity.selected]
///   over [background], quantized to 8 bits. It is also the background of
///   a focused item that is not selected, since the focus layer has the
///   same opacity.
/// - [focusedSelection] is the focus layer, the primary text color at
///   [Oito2Opacity.focus], over the quantized [selection], quantized
///   again: the background of a selected item with the keyboard focus.
/// - [onSelection] and [onFocusedSelection] are the primary text color
///   raised to the text contrast target against each: 4.5:1, or 7:1 at
///   the high contrast level.
///
/// Over the frame of the chrome, [selection] and [onSelection] equal
/// [Oito2ChromeColors.selection] and [Oito2ChromeColors.onSelection].
@immutable
class Oito2SelectionColors {
  /// Creates selection colors from explicit values.
  const Oito2SelectionColors({
    required this.background,
    required this.selection,
    required this.onSelection,
    required this.focusedSelection,
    required this.onFocusedSelection,
  });

  /// Returns the selection colors over [background] from [primaryText],
  /// with the 7:1 text target when [highContrast].
  factory Oito2SelectionColors.over(
    Color background, {
    required Color primaryText,
    bool highContrast = false,
  }) {
    final key = (background, primaryText, highContrast);
    final cached = _cache[key];
    if (cached != null) return cached;
    final target = highContrast ? Oito2Contrast.textAAA : Oito2Contrast.textAA;
    final selection = _blend(primaryText, Oito2Opacity.selected, background);
    final focused = _blend(primaryText, Oito2Opacity.focus, selection);
    final colors = Oito2SelectionColors(
      background: background,
      selection: selection,
      onSelection: Oito2Contrast.ensure(primaryText, [selection], target),
      focusedSelection: focused,
      onFocusedSelection: Oito2Contrast.ensure(primaryText, [focused], target),
    );
    if (_cache.length >= _cacheSize) _cache.clear();
    return _cache[key] = colors;
  }

  /// Returns the selection colors over [background] in the closest
  /// theme, from its primary text color and its high contrast level.
  static Oito2SelectionColors of(BuildContext context, Color background) {
    final theme = Theme.of(context);
    return Oito2SelectionColors.over(
      background,
      primaryText: Oito2SemanticColors.of(context).primaryText,
      highContrast: theme.extension<Oito2ChromeColors>()?.highContrast ?? false,
    );
  }

  /// Returns [color] at [opacity] over [background], quantized to 8 bits.
  static Color _blend(Color color, double opacity, Color background) => Color(
    Color.alphaBlend(color.withValues(alpha: opacity), background).toARGB32(),
  );

  /// The colors already computed, by background, primary text color and
  /// contrast level.
  static final Map<(Color, Color, bool), Oito2SelectionColors> _cache = {};

  /// How many entries [_cache] holds before it starts over.
  static const int _cacheSize = 64;

  /// The background the item sits on.
  final Color background;

  /// The background of a selected item, and of a focused item that is not
  /// selected.
  final Color selection;

  /// The text and icon color on [selection].
  final Color onSelection;

  /// The background of a selected item that has the keyboard focus.
  final Color focusedSelection;

  /// The text and icon color on [focusedSelection].
  final Color onFocusedSelection;

  /// Returns the background of an item that is [selected] and [focused]:
  /// [focusedSelection] for both, [selection] for either, and null for
  /// neither.
  Color? fill({required bool selected, required bool focused}) {
    if (selected && focused) return focusedSelection;
    if (selected || focused) return selection;
    return null;
  }

  /// Returns the text color of an item that is [selected] and [focused],
  /// readable on [fill]; [otherwise] for an item that is neither.
  Color foreground({
    required bool selected,
    required bool focused,
    required Color otherwise,
  }) {
    if (selected && focused) return onFocusedSelection;
    if (selected || focused) return onSelection;
    return otherwise;
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2SelectionColors &&
      other.background == background &&
      other.selection == selection &&
      other.onSelection == onSelection &&
      other.focusedSelection == focusedSelection &&
      other.onFocusedSelection == onFocusedSelection;

  @override
  int get hashCode => Object.hash(
    background,
    selection,
    onSelection,
    focusedSelection,
    onFocusedSelection,
  );
}
