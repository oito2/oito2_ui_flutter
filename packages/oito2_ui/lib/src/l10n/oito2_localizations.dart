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

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';

export 'package:oito2_ui_tokens/oito2_ui_tokens.dart'
    show
        Oito2Month,
        Oito2Strings,
        Oito2StringsEn,
        Oito2StringsForwarder,
        Oito2StringsPtBr,
        Oito2TimeUnit,
        Oito2Weekday;

/// Strings of the oito2_ui widgets, such as the labels of search, copy
/// and page controls, the names of months and days, window controls,
/// relative times, the command palette, form fields and file uploads.
///
/// The texts come from the OITO2 UI text catalog, [Oito2Strings] of the
/// `oito2_ui_tokens` package; this class adds the Flutter delegate and
/// lookup. Register [delegate] in the app's `localizationsDelegates`.
/// Without it, [of] falls back to English. A label passed explicitly to a
/// widget always wins over these strings.
///
/// An app adds a language of its own by mixing [Oito2StringsForwarder] into
/// a subclass, so every text it doesn't override comes from the catalog
/// strings it forwards to, and a text added to the catalog later needs no
/// change:
///
/// ```dart
/// class MyLocalizationsEs extends Oito2Localizations
///     with Oito2StringsForwarder {
///   const MyLocalizationsEs() : super('es');
///
///   @override
///   String get localeName => 'es';
///
///   @override
///   Oito2Strings get strings => const Oito2StringsEn();
///
///   @override
///   String get minimizeWindow => 'Minimizar';
/// }
/// ```
abstract class Oito2Localizations implements Oito2Strings {
  /// Creates localizations for [localeName].
  const Oito2Localizations(this.localeName);

  /// The locale these strings are written for, such as `en` or `pt_BR`.
  @override
  final String localeName;

  /// The delegate that loads [Oito2Localizations] for the app's locale.
  static const LocalizationsDelegate<Oito2Localizations> delegate =
      _Oito2LocalizationsDelegate();

  /// The locales with translated strings: English and Brazilian
  /// Portuguese.
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('pt', 'BR'),
  ];

  /// Returns the strings of the closest [Localizations], or null when
  /// [delegate] isn't registered.
  static Oito2Localizations? maybeOf(BuildContext context) =>
      Localizations.of<Oito2Localizations>(context, Oito2Localizations);

  /// Returns the strings of the closest [Localizations], or the English
  /// strings when [delegate] isn't registered.
  static Oito2Localizations of(BuildContext context) =>
      maybeOf(context) ?? const Oito2LocalizationsEn();

  /// Returns the strings for [locale], picked by the fallback of
  /// [Oito2Strings.forLocale]: Portuguese for any `pt` locale, English
  /// otherwise.
  static Oito2Localizations forLocale(Locale locale) =>
      switch (Oito2Strings.forLocale(locale.toLanguageTag())) {
        Oito2StringsPtBr() => const Oito2LocalizationsPtBr(),
        _ => const Oito2LocalizationsEn(),
      };
}

/// [Oito2Localizations] that return the texts of an [Oito2Strings] of the
/// text catalog.
abstract class _Oito2CatalogLocalizations extends Oito2Localizations
    with Oito2StringsForwarder {
  /// Creates localizations for [localeName] with the texts of [strings].
  const _Oito2CatalogLocalizations(this.localeName, this.strings)
    : super(localeName);

  /// The locale these strings are written for, such as `en` or `pt_BR`,
  /// in the Flutter form rather than the catalog's BCP 47 tag, which
  /// [Oito2StringsForwarder] would return.
  @override
  final String localeName;

  /// The catalog texts these localizations return.
  @override
  final Oito2Strings strings;
}

/// The English [Oito2Localizations], from [Oito2StringsEn].
class Oito2LocalizationsEn extends _Oito2CatalogLocalizations {
  /// Creates the English strings.
  const Oito2LocalizationsEn() : super('en', const Oito2StringsEn());
}

/// The Brazilian Portuguese [Oito2Localizations], from [Oito2StringsPtBr].
class Oito2LocalizationsPtBr extends _Oito2CatalogLocalizations {
  /// Creates the Brazilian Portuguese strings.
  const Oito2LocalizationsPtBr() : super('pt_BR', const Oito2StringsPtBr());
}

/// Loads [Oito2Localizations.forLocale] synchronously for English and
/// Portuguese locales.
class _Oito2LocalizationsDelegate
    extends LocalizationsDelegate<Oito2Localizations> {
  const _Oito2LocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'pt';

  @override
  Future<Oito2Localizations> load(Locale locale) =>
      SynchronousFuture(Oito2Localizations.forLocale(locale));

  @override
  bool shouldReload(_Oito2LocalizationsDelegate old) => false;
}
