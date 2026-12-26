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

import '../collections/list_collection.dart';
import '../foundation/focus_visibility.dart';
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';
import '../theme/selection_colors.dart';
import '../tokens/geometry.dart';
import '../tokens/typography.dart';
import 'highlighted_text.dart';
import 'widget_helpers.dart';

/// The suggestion list of an autocomplete field: [options] in a panel
/// below the field, with [query] highlighted in each label and the
/// keyboard-highlighted option scrolled into view.
class AutocompleteOptionsView<T extends Object> extends StatelessWidget {
  /// Creates the suggestion list.
  const AutocompleteOptionsView({
    super.key,
    required this.options,
    required this.collection,
    required this.query,
    required this.onSelected,
    required this.maxHeight,
    required this.width,
  });

  /// The options shown.
  final List<T> options;

  /// Gives each option its label.
  final Oito2ListCollection<T> collection;

  /// The text to highlight.
  final String query;

  /// Called with the chosen option.
  final AutocompleteOnSelected<T> onSelected;

  /// The largest list height.
  final double maxHeight;

  /// The list width.
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlighted = AutocompleteHighlightedOption.of(context);
    final colors = selectionColorsOf(context, scheme.surfaceContainer);
    final touch = padsTapTargets(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: EdgeInsets.only(top: Oito2SpacingTheme.of(context).xs),
        child: Material(
          color: scheme.surfaceContainer,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: Oito2ShapeTheme.of(context).xsAll,
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: width),
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(
                vertical: Oito2SpacingTheme.of(context).xs,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final selected = index == highlighted;
                return _RevealWhenSelected(
                  selected: selected,
                  // The ring of the highlighted option follows the
                  // keyboard modality as it changes.
                  child: Oito2FocusVisibilityBuilder(
                    builder: (context, keyboard, _) => _option(
                      context,
                      option,
                      selected,
                      touch,
                      colors,
                      keyboard: keyboard,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the row of [option], inset from the panel edges, highlighted
  /// in the selection [colors] when [selected] and at least 48 pixels tall
  /// when [touch].
  ///
  /// The highlighted option is the one Enter picks, so it shows whatever
  /// the keyboard modality, with its label in the emphasis weight; at the
  /// high contrast level it also draws the focus ring while the modality
  /// is on.
  Widget _option(
    BuildContext context,
    T option,
    bool selected,
    bool touch,
    Oito2SelectionColors colors, {
    required bool keyboard,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = Oito2SpacingTheme.of(context);
    final radius = Oito2ShapeTheme.of(context).sAll;
    final ring = keyboard && selected && highContrastOf(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          mouseCursor: WidgetStateMouseCursor.clickable,
          borderRadius: radius,
          onTap: () => onSelected(option),
          child: Container(
            decoration: BoxDecoration(
              color: selected ? colors.selection : null,
              borderRadius: radius,
            ),
            foregroundDecoration: ring
                ? BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: semanticColorsOf(context).primaryText,
                      width: Oito2Sizes.focusBorderWidth,
                    ),
                  )
                : null,
            // On touch platforms each row reaches the 48-pixel
            // minimum tap target.
            constraints: touch
                ? const BoxConstraints(minHeight: Oito2Sizes.minTouchTarget)
                : null,
            alignment: touch ? AlignmentDirectional.centerStart : null,
            padding: EdgeInsets.symmetric(
              horizontal: spacing.sm,
              vertical: spacing.sm,
            ),
            child: Oito2HighlightedText(
              collection.labelOf(option),
              query: query,
              style: TextStyle(
                color: selected ? colors.onSelection : scheme.onSurface,
                fontWeight: selected ? Oito2Typography.emphasisWeight : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolls its row into view after the frame in which it becomes
/// selected, or is built selected; its own context makes the row, not the
/// whole list, scroll.
class _RevealWhenSelected extends StatefulWidget {
  const _RevealWhenSelected({required this.selected, required this.child});

  /// Whether the row is the highlighted option.
  final bool selected;

  /// The row.
  final Widget child;

  @override
  State<_RevealWhenSelected> createState() => _RevealWhenSelectedState();
}

class _RevealWhenSelectedState extends State<_RevealWhenSelected> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal();
  }

  @override
  void didUpdateWidget(_RevealWhenSelected oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _reveal();
  }

  /// Scrolls the row to the middle of the list after the frame.
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
