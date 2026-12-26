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

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/oito2_localizations.dart';

/// The units of [Oito2Format.bytes].
enum Oito2ByteUnits {
  /// Powers of 1000: B, kB, MB, GB, TB, PB.
  si,

  /// Powers of 1024: B, KiB, MiB, GiB, TiB, PiB.
  iec,
}

/// Locale-aware formatting of byte sizes, compact numbers and relative
/// times, such as "1.5 MB", "1.23K" and "3 minutes ago".
///
/// Numbers follow the [locale] through `intl`; relative times use the
/// [strings] of [Oito2Localizations]. [Oito2Format.of] takes both from a
/// widget context. Plain numbers, dates and times are formatted with
/// `intl` directly.
@immutable
class Oito2Format {
  /// Creates a formatter for [locale], such as `en`, `pt-BR` or `pt_BR`,
  /// with the relative-time [strings], by default those of [locale]'s own
  /// language (Portuguese for any `pt` locale, English otherwise); locales
  /// `intl` doesn't know fall back to English number formats.
  Oito2Format({String locale = 'en', Oito2Localizations? strings})
    : strings = strings ?? Oito2Localizations.forLocale(_localeOf(locale)),
      locale =
          Intl.verifiedLocale(
            _intlTag(locale),
            NumberFormat.localeExists,
            onFailure: (_) => 'en',
          ) ??
          'en';

  /// Creates a formatter for the locale and the [Oito2Localizations] of
  /// [context], with English when [context] has no locale.
  factory Oito2Format.of(BuildContext context) => Oito2Format(
    locale: Localizations.maybeLocaleOf(context)?.toString() ?? 'en',
    strings: Oito2Localizations.maybeOf(context),
  );

  /// Returns the [Locale] of the tag [locale], read without regard to case
  /// and with `_` as `-`.
  /// Returns [locale] in the form `intl` knows, whatever its case: the
  /// language in lower case, a four-letter script capitalized and the
  /// region in upper case, joined by `_`, so `PT-pt` reads as `pt_PT`.
  static String _intlTag(String locale) {
    final parts = locale.replaceAll('-', '_').split('_');
    return [
      parts.first.toLowerCase(),
      for (final part in parts.skip(1))
        part.length == 4
            ? '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}'
            : part.toUpperCase(),
    ].join('_');
  }

  static Locale _localeOf(String locale) =>
      Locale(locale.replaceAll('_', '-').split('-').first.toLowerCase());

  /// The `intl` locale of the number formats.
  final String locale;

  /// The relative-time strings.
  final Oito2Localizations strings;

  /// The decimal formats [bytes] built, by locale and maximum number of
  /// decimals, reused since building one parses the locale's patterns.
  static final Map<(String, int), NumberFormat> _decimalFormats = {};

  /// The compact formats [compactNumber] built, by locale.
  static final Map<String, NumberFormat> _compactFormats = {};

  static const _siUnits = ['B', 'kB', 'MB', 'GB', 'TB', 'PB'];
  static const _iecUnits = ['B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB'];

  /// Formats a byte count in [units], such as `1536` as "1.5 kB" (or
  /// "1,5 kB" in Portuguese), with at most [fractionDigits] decimals.
  ///
  /// Picks the largest unit, up to petabytes, that keeps the value at
  /// least 1; counts below one kilobyte keep no decimals. Negative counts
  /// keep their sign.
  ///
  /// Throws an [AssertionError] in debug mode when [fractionDigits] is
  /// negative.
  String bytes(
    int bytes, {
    Oito2ByteUnits units = Oito2ByteUnits.si,
    int fractionDigits = 1,
  }) {
    assert(fractionDigits >= 0, 'fractionDigits must not be negative.');
    final base = units == Oito2ByteUnits.si ? 1000 : 1024;
    final names = units == Oito2ByteUnits.si ? _siUnits : _iecUnits;
    final sign = bytes < 0 ? '-' : '';
    // Converted first, so the smallest 64-bit integer doesn't overflow.
    var value = bytes.toDouble().abs();
    var unit = 0;
    while (value >= base && unit < names.length - 1) {
      value /= base;
      unit++;
    }
    // Moves to the next unit when rounding would show the base itself,
    // such as "1,000 kB".
    final factor = math.pow(10, unit == 0 ? 0 : fractionDigits);
    if (unit > 0 &&
        unit < names.length - 1 &&
        (value * factor).round() / factor >= base) {
      value /= base;
      unit++;
    }
    final digits = unit == 0 ? 0 : fractionDigits;
    final format = _decimalFormats.putIfAbsent(
      (locale, digits),
      () => NumberFormat.decimalPattern(locale)..maximumFractionDigits = digits,
    );
    return '$sign${format.format(value)} ${names[unit]}';
  }

  /// Formats [value] in compact form with three significant digits, such
  /// as `1234` as "1.23K" (or "1,23 mil" in Portuguese).
  ///
  /// Negative zero reads "0"; NaN, positive and negative infinity read
  /// "NaN", "∞" and "-∞" in every locale.
  String compactNumber(num value) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value > 0 ? '∞' : '-∞';
    final format = _compactFormats.putIfAbsent(
      locale,
      () => NumberFormat.compact(locale: locale),
    );
    return format.format(value == 0 ? 0 : value);
  }

  /// Describes [time] relative to [now] (the current time by default),
  /// such as "3 minutes ago" or "in 2 days", with [strings].
  ///
  /// Times within 45 seconds read as [Oito2Localizations.justNow]. Larger
  /// differences are rounded to minutes below 45 minutes, hours below 22
  /// hours, days below six and a half days, weeks below 30 days, months
  /// (of 30 days) below 365 days and years beyond.
  String relativeTime(DateTime time, {DateTime? now}) {
    final difference = time.difference(now ?? DateTime.now());
    final future = !difference.isNegative;
    final seconds = difference.inSeconds.abs();
    if (seconds < 45) return strings.justNow;
    final (count, unit) = switch (seconds) {
      < 45 * 60 => (math.max(1, (seconds / 60).round()), Oito2TimeUnit.minute),
      < 22 * 3600 => ((seconds / 3600).round(), Oito2TimeUnit.hour),
      // Six and a half days round to a week, not to "7 days".
      < 13 * 43200 => ((seconds / 86400).round(), Oito2TimeUnit.day),
      < 30 * 86400 => ((seconds / (7 * 86400)).round(), Oito2TimeUnit.week),
      < 365 * 86400 => (
        math.max(1, (seconds / (30 * 86400)).round()),
        Oito2TimeUnit.month,
      ),
      _ => ((seconds / (365 * 86400)).round(), Oito2TimeUnit.year),
    };
    return future
        ? strings.timeFromNow(count, unit)
        : strings.timeAgo(count, unit);
  }
}
