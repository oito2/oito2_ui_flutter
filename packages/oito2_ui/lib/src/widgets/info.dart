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

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/contrast.dart';
import '../l10n/oito2_localizations.dart';
import '../theme/extensions/semantic_colors.dart';
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';
import '../tokens/geometry.dart';
import 'widget_helpers.dart';

/// The kind of message shown by [Oito2InfoBox] and [Oito2InfoBadge].
enum Oito2InfoType {
  /// Neutral information.
  information(LucideIcons.info),

  /// A successful or positive outcome.
  success(LucideIcons.circle_check),

  /// Something that needs attention.
  warning(LucideIcons.triangle_exclamation_point),

  /// An error or a destructive consequence.
  danger(LucideIcons.circle_x),

  /// Something the user should notice, in the accent color.
  important(LucideIcons.star);

  const Oito2InfoType(this.icon);

  /// The icon that represents this kind.
  final IconData icon;

  /// Returns how urgent this kind is, from 0 for [success] to 4 for
  /// [danger]: [danger], [warning], [important], [information], then
  /// [success].
  int get severity => switch (this) {
    danger => 4,
    warning => 3,
    important => 2,
    information => 1,
    success => 0,
  };

  /// Returns the localized name of this kind from [strings], such as
  /// "Warning", for assistive technologies.
  String labelIn(Oito2Localizations strings) => switch (this) {
    information => strings.infoInformation,
    success => strings.infoSuccess,
    warning => strings.infoWarning,
    danger => strings.infoDanger,
    important => strings.infoImportant,
  };

  /// Returns the color of this kind in [colors].
  Color colorIn(Oito2SemanticColors colors) => switch (this) {
    information => colors.info,
    success => colors.success,
    warning => colors.warning,
    danger => colors.errorText,
    important => colors.primaryText,
  };
}

/// A message box tinted by its [type], with an icon, a title, an optional
/// subtitle, extra content and a trailing widget.
class Oito2InfoBox extends StatelessWidget {
  /// Creates an info box.
  const Oito2InfoBox({
    super.key,
    required this.type,
    this.title,
    this.subtitle,
    this.child,
    this.trailing,
    this.icon,
  });

  /// The kind of message.
  final Oito2InfoType type;

  /// The headline, in the type color.
  final Widget? title;

  /// The message text.
  final Widget? subtitle;

  /// Extra content below the subtitle.
  final Widget? child;

  /// A widget at the end, such as a close or action button.
  final Widget? trailing;

  /// Replaces the type icon; unlike the default icon, it carries no kind
  /// label for assistive technologies.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    final trailing = this.trailing;
    return InfoFrame(
      type: type,
      padding: EdgeInsets.all(Oito2SpacingTheme.of(context).md),
      builder: (context, frame) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          frame.icon(icon),
          SizedBox(width: Oito2SpacingTheme.of(context).md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: Oito2SpacingTheme.of(context).xs,
              children: [?frame.title(title), ?frame.message(subtitle), ?child],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: Oito2SpacingTheme.of(context).sm),
            trailing,
          ],
        ],
      ),
    );
  }
}

/// The tinted, bordered box of an [Oito2Info] or an alert, announced as a
/// live region for urgent types.
///
/// [builder] lays out the content with the [InfoFrameParts] of [type],
/// which style the icon, the title and the message alike in both.
class InfoFrame extends StatelessWidget {
  /// Creates the frame of a [type] message.
  const InfoFrame({
    super.key,
    required this.type,
    required this.padding,
    this.minHeight = 0,
    required this.builder,
  });

  /// The kind of message, which picks the colors and the icon.
  final Oito2InfoType type;

  /// The space between the border and the content.
  final EdgeInsetsGeometry padding;

  /// The smallest height of the box.
  final double minHeight;

  /// Builds the content with the parts styled for [type].
  final Widget Function(BuildContext context, InfoFrameParts parts) builder;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = infoColorsOf(context, type, 0.08);
    return Semantics(
      container: true,
      liveRegion: type == Oito2InfoType.danger || type == Oito2InfoType.warning,
      child: Container(
        padding: padding,
        constraints: BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(
          color: background,
          borderRadius: Oito2ShapeTheme.of(context).mAll,
          border: Border.all(color: foreground.withValues(alpha: 0.5)),
        ),
        child: builder(context, InfoFrameParts._of(context, type, foreground)),
      ),
    );
  }
}

/// The icon, title and message of an [InfoFrame], styled for its type.
class InfoFrameParts {
  InfoFrameParts._(
    this.foreground,
    this._typeIcon,
    this._typeLabel,
    this._titleStyle,
    this._messageStyle,
  );

  /// Resolves the parts of [type] with [foreground] from the theme and the
  /// strings of [context], keeping only the values.
  factory InfoFrameParts._of(
    BuildContext context,
    Oito2InfoType type,
    Color foreground,
  ) {
    final theme = Theme.of(context);
    return InfoFrameParts._(
      foreground,
      type.icon,
      type.labelIn(Oito2Localizations.of(context)),
      theme.textTheme.titleSmall?.copyWith(color: foreground),
      theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
    );
  }

  final IconData _typeIcon;
  final String _typeLabel;
  final TextStyle? _titleStyle;
  final TextStyle? _messageStyle;

  /// The type color, adjusted to reach 4.5:1 on the frame background.
  final Color foreground;

  /// Returns [icon], or the type icon labelled with the kind for assistive
  /// technologies, in [foreground] at the control icon size.
  Widget icon(Widget? icon) => IconTheme.merge(
    data: IconThemeData(color: foreground, size: Oito2Sizes.iconSize),
    // The kind is read out, not only shown by color and icon.
    child: icon ?? Icon(_typeIcon, semanticLabel: _typeLabel),
  );

  /// Returns [title] in the small title style and [foreground], or null.
  Widget? title(Widget? title) => title == null
      ? null
      : DefaultTextStyle.merge(style: _titleStyle, child: title);

  /// Returns [message] in the medium body style on the surface, or null.
  Widget? message(Widget? message) {
    if (message == null) return null;
    return DefaultTextStyle.merge(style: _messageStyle, child: message);
  }
}

/// A small pill-shaped label tinted by its [type], for statuses and
/// counters.
class Oito2InfoBadge extends StatelessWidget {
  /// Creates an info badge.
  const Oito2InfoBadge({super.key, required this.type, required this.label});

  /// The kind of status.
  final Oito2InfoType type;

  /// The badge text, usually a [Text].
  final Widget label;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = infoColorsOf(context, type, 0.14);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Oito2SpacingTheme.of(context).sm,
        vertical: Oito2Spacing.xxs,
      ),
      decoration: ShapeDecoration(
        color: background,
        shape: Oito2ShapeTheme.of(context).fullShape(),
      ),
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        child: label,
      ),
    );
  }
}

/// Returns the tinted background and the readable foreground for [type]
/// over the scheme surface: the type color at [tint] opacity for the
/// background and the type color adjusted to reach 4.5:1 on it.
(Color background, Color foreground) infoColorsOf(
  BuildContext context,
  Oito2InfoType type,
  double tint,
) {
  final surface = Theme.of(context).colorScheme.surface;
  final color = type.colorIn(semanticColorsOf(context));
  // Rounds each channel to 8 bits, as the background is painted, so the
  // contrast is checked against the color that reaches the screen.
  final background = Color(
    Color.alphaBlend(color.withValues(alpha: tint), surface).toARGB32(),
  );
  return (
    background,
    Oito2Contrast.ensure(color, [background], Oito2Contrast.textAA),
  );
}
