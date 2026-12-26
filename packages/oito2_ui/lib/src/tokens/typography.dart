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
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart'
    show Oito2TextStyleToken, Oito2TypographyTokens;

/// Returns the height of one line of code in [style] scaled by
/// [textScaler]: the preferred line height of its font, as code blocks
/// and editors lay their lines out.
double oito2CodeLineHeight(
  TextStyle style, {
  TextScaler textScaler = TextScaler.noScaling,
}) {
  final painter = TextPainter(
    text: TextSpan(text: ' ', style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();
  final height = painter.preferredLineHeight;
  painter.dispose();
  return height;
}

/// Typography tokens: the bundled Inter font and the oito2 [TextTheme].
abstract final class Oito2Typography {
  /// The font family name of Inter, as bundled by this package.
  ///
  /// Use it directly as `TextStyle.fontFamily`; it already carries the
  /// package prefix, so don't pass `package: 'oito2_ui'` along with it.
  static const String fontFamily = 'packages/oito2_ui/Inter';

  /// System font families used for glyphs Inter lacks, in order.
  static const List<String> fontFamilyFallback =
      Oito2TypographyTokens.fontFamilyFallback;

  /// Font size of [TextTheme.titleLarge], the page title: 22.
  static const double pageTitleSize = Oito2TypographyTokens.fontSizePageTitle;

  /// Font size of [TextTheme.titleMedium], the section title: 15.
  static const double sectionTitleSize =
      Oito2TypographyTokens.fontSizeSectionTitle;

  /// Font size of [TextTheme.bodyLarge]: 16.
  static const double bodyLargeSize = Oito2TypographyTokens.fontSizeBodyLarge;

  /// Font size of [TextTheme.bodyMedium], the body text: 14.
  static const double bodyMediumSize = Oito2TypographyTokens.fontSizeBodyMedium;

  /// Font size of [TextTheme.bodySmall], the small body text: 13.
  static const double bodySmallSize = Oito2TypographyTokens.fontSizeBodySmall;

  /// Font size of [TextTheme.labelSmall], the caption: 12.
  static const double captionSize = Oito2TypographyTokens.fontSizeCaption;

  /// Font size of monospace text, such as code: 12.
  static const double monoSize = Oito2TypographyTokens.fontSizeMono;

  /// Weight applied to headlines, titles and [TextTheme.labelLarge].
  static const FontWeight emphasisWeight = FontWeight.w600;

  /// Line height of code blocks and code editors, in pixels: 18.
  static const double codeLineHeight = Oito2TypographyTokens.codeLineHeight;

  /// Font features that give every digit the same width, so numbers in
  /// columns and counters line up and don't shift as they change.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// Returns the oito2 text theme for [brightness], in [family].
  ///
  /// Builds every style from the type scale of [Oito2TypographyTokens]
  /// (size, weight, letter spacing and line height), over the Material
  /// 2021 typography for the colors and baselines (white glyphs for dark,
  /// black glyphs for light), with [family], the bundled Inter by default,
  /// and [fontFamilyFallback] on every style.
  static TextTheme textTheme(
    Brightness brightness, {
    String family = fontFamily,
  }) {
    final typography = Typography.material2021();
    final base = brightness == Brightness.dark
        ? typography.white
        : typography.black;
    TextStyle style(Oito2TextStyleToken token) => TextStyle(
      fontSize: token.fontSize,
      fontWeight: _weightOf(token.fontWeight),
      letterSpacing: token.letterSpacing,
      height: token.lineHeight,
    );
    final scale = TextTheme(
      displayLarge: style(Oito2TypographyTokens.scaleDisplayLarge),
      displayMedium: style(Oito2TypographyTokens.scaleDisplayMedium),
      displaySmall: style(Oito2TypographyTokens.scaleDisplaySmall),
      headlineLarge: style(Oito2TypographyTokens.scaleHeadlineLarge),
      headlineMedium: style(Oito2TypographyTokens.scaleHeadlineMedium),
      headlineSmall: style(Oito2TypographyTokens.scaleHeadlineSmall),
      titleLarge: style(Oito2TypographyTokens.scaleTitleLarge),
      titleMedium: style(Oito2TypographyTokens.scaleTitleMedium),
      titleSmall: style(Oito2TypographyTokens.scaleTitleSmall),
      bodyLarge: style(Oito2TypographyTokens.scaleBodyLarge),
      bodyMedium: style(Oito2TypographyTokens.scaleBodyMedium),
      bodySmall: style(Oito2TypographyTokens.scaleBodySmall),
      labelLarge: style(Oito2TypographyTokens.scaleLabelLarge),
      labelMedium: style(Oito2TypographyTokens.scaleLabelMedium),
      labelSmall: style(Oito2TypographyTokens.scaleLabelSmall),
    );
    return base
        .merge(scale)
        .apply(fontFamily: family, fontFamilyFallback: fontFamilyFallback);
  }
}

/// Returns the [FontWeight] of a token [value] from 100 to 900; a value
/// outside that range asserts in debug builds and takes the nearest
/// weight otherwise.
FontWeight _weightOf(int value) {
  assert(
    value >= 100 && value <= 900 && value % 100 == 0,
    'A font weight token must be a multiple of 100 from 100 to 900: $value',
  );
  return FontWeight.values[(value ~/ 100 - 1).clamp(0, 8)];
}
