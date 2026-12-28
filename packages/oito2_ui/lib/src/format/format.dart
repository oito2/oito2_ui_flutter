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
import 'package:intl/number_symbols.dart' show NumberSymbols;
import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../l10n/oito2_localizations.dart';

/// The units of [Oito2Format.bytes].
enum Oito2ByteUnits {
  /// Powers of 1000: B, kB, MB, GB, TB, PB.
  si,

  /// Powers of 1024: B, KiB, MiB, GiB, TiB, PiB.
  iec,
}

/// Locale-aware formatting of byte sizes, numbers, dates, times and
/// relative times, such as "1.5 MB", "1.23K", "11/09/2026", "9:30 PM" and
/// "3 minutes ago".
///
/// Numbers follow the [locale] through `intl`; the words, such as the
/// names of months, are the [strings] of [Oito2Localizations].
/// [Oito2Format.of] takes both from a widget context.
///
/// Dates and times have one fixed format in English (`en` and `en_US`)
/// and one in Portuguese. In every other locale the order of the parts,
/// the separators and the clock follow the date data of `intl`, which
/// `GlobalMaterialLocalizations` loads; without that data they are the
/// English ones.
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

  /// Formats [value] with exactly [fractionDigits] decimals and grouped
  /// thousands, such as `1234.5` with two decimals as "1,234.50" (or
  /// "1.234,50" in Portuguese).
  ///
  /// The value is rounded half away from zero on its exact binary value,
  /// so `1.115` reads "1.11" with two decimals. A number that rounds to
  /// zero has no sign.
  String number(double value, {int fractionDigits = 0}) {
    final format = _numberFormats.putIfAbsent(
      (locale, fractionDigits),
      () => NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: fractionDigits,
      ),
    );
    return format.format(roundTo(value, fractionDigits));
  }

  /// Returns [value] rounded to [fractionDigits] decimals, half away from
  /// zero on its exact binary value; the result is never negative zero.
  static double roundTo(double value, int fractionDigits) =>
      double.parse(value.toStringAsFixed(fractionDigits)) + 0.0;

  /// Reads [text] as a number written in the [locale], or returns null
  /// when it isn't one.
  ///
  /// One sign may come first: `+`, `-`, `−` (U+2212) or the signs of the
  /// locale. White space and the grouping separator are ignored wherever
  /// they are. The rest must be digits, ASCII or the locale's own, with at
  /// most one decimal separator; an exponent, a percent sign or the name
  /// of a value that isn't finite gives null.
  double? parseNumber(String text) {
    final symbols = _numberSymbols.putIfAbsent(
      locale,
      () => NumberFormat.decimalPattern(locale).symbols,
    );
    var rest = text.trim();
    var negative = false;
    for (final sign in [symbols.MINUS_SIGN, '-', '\u2212']) {
      if (!rest.startsWith(sign)) continue;
      negative = true;
      rest = rest.substring(sign.length);
      break;
    }
    if (!negative) {
      for (final sign in [symbols.PLUS_SIGN, '+']) {
        if (!rest.startsWith(sign)) continue;
        rest = rest.substring(sign.length);
        break;
      }
    }
    rest = rest.replaceAll(_whiteSpace, '').replaceAll(symbols.GROUP_SEP, '');
    // A dot that is neither separator of the locale is not a number.
    if (symbols.DECIMAL_SEP != '.' && rest.contains('.')) return null;
    final zero = symbols.ZERO_DIGIT.codeUnitAt(0);
    final plain = StringBuffer();
    for (final unit in rest.replaceAll(symbols.DECIMAL_SEP, '.').codeUnits) {
      final digit = unit - zero;
      plain.writeCharCode(digit >= 0 && digit <= 9 ? 0x30 + digit : unit);
    }
    final match = _plainNumber.firstMatch(plain.toString());
    if (match == null) return null;
    final whole = match.group(1)!;
    final fraction = match.group(2) ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    final value = double.parse('0$whole.${fraction}0');
    return negative && value != 0 ? -value : value;
  }

  /// Formats [date] in the compact form of the date fields, such as
  /// "11/09/2026" in English and "09/11/2026" in Portuguese for November
  /// 9: two digits for the month and the day and four for the year.
  ///
  /// The other locales write it as their `intl` data does, such as
  /// "9.11.2026" in German.
  String date(DateTime date) {
    final format = _dateFormat;
    if (format != null) return format.format(date);
    final month = _two(date.month);
    final day = _two(date.day);
    final year = date.year.toString().padLeft(4, '0');
    return _isPortuguese ? '$day/$month/$year' : '$month/$day/$year';
  }

  /// The hint of an empty date field: the order of the parts of a date as
  /// [date] writes it, such as "mm/dd/yyyy".
  String get dateHint {
    final pattern = _dateFormat?.pattern;
    // The text of the catalog tells the order of its own language only.
    if (pattern == null ||
        strings.dateHint != const Oito2StringsEn().dateHint &&
            _languageOf(strings.localeName) == _languageOf(locale)) {
      return strings.dateHint;
    }
    return pattern
        .replaceAll("'", '')
        .replaceAll(RegExp('d+'), 'dd')
        .replaceAll(RegExp('[ML]+'), 'mm')
        .replaceAll(RegExp('y+'), 'yyyy');
  }

  /// Reads [text], without regard to surrounding spaces, as a date in the
  /// form [date] writes, or returns null when it isn't one.
  ///
  /// A year written with one or two digits is the year with those last
  /// digits that falls from 80 years before to 19 years after the year of
  /// [reference] (today when null). A year written with three or more
  /// digits is used as written. The year must be from 1 to 9999.
  DateTime? parseDate(String text, {DateTime? reference}) {
    final trimmed = text.trim();
    final int year;
    final int month;
    final int day;
    final bool shortYear;
    if (_dateFormat case final format?) {
      try {
        final date = format.parseStrict(trimmed);
        (year, month, day) = (date.year, date.month, date.day);
      } on FormatException {
        return null;
      }
      shortYear = year < 100 && !_longNumber.hasMatch(trimmed);
    } else {
      final parts = _slashDate.firstMatch(trimmed);
      if (parts == null) return null;
      final first = int.tryParse(parts.group(1)!);
      final second = int.tryParse(parts.group(2)!);
      final last = int.tryParse(parts.group(3)!);
      if (first == null || second == null || last == null) return null;
      (month, day) = _isPortuguese ? (second, first) : (first, second);
      year = last;
      shortYear = parts.group(3)!.length <= 2;
    }
    var fullYear = year;
    if (shortYear) {
      final referenceYear = (reference ?? DateTime.now()).year;
      fullYear += referenceYear - referenceYear % 100;
      if (fullYear > referenceYear + 19) {
        fullYear -= 100;
      } else if (fullYear < referenceYear - 80) {
        fullYear += 100;
      }
    }
    if (fullYear < 1 || fullYear > 9999) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime(fullYear, month, day);
    return date.month == month ? date : null;
  }

  /// Formats [date] in full with [strings], such as "Monday, November 9,
  /// 2026", as assistive technologies read it.
  String fullDate(DateTime date) => strings.fullDate(
    strings.weekdayName(_weekday(date.weekday)),
    date.day,
    strings.monthName(Oito2Month.values[date.month - 1]),
    date.year,
  );

  /// Formats the month and the year of [date] with [strings], such as
  /// "November 2026", as the heading of a calendar shows them.
  String monthYear(DateTime date) => strings.monthYear(
    strings.monthName(Oito2Month.values[date.month - 1]),
    date.year,
  );

  /// Returns the short name of [weekday], from [DateTime.monday] to
  /// [DateTime.sunday], such as "Mon".
  String weekdayShort(int weekday) => strings.weekdayShort(_weekday(weekday));

  /// Returns the one-letter name of [weekday], from [DateTime.monday] to
  /// [DateTime.sunday], such as "M".
  String weekdayNarrow(int weekday) => strings.weekdayNarrow(_weekday(weekday));

  /// Returns the name of [weekday], from [DateTime.monday] to
  /// [DateTime.sunday], such as "Monday".
  String weekdayName(int weekday) => strings.weekdayName(_weekday(weekday));

  /// Formats [time] on the 24-hour clock when [use24Hour] is true or the
  /// locale writes it so, such as "21:30", and otherwise on the 12-hour
  /// clock with the markers of [strings], such as "9:30 PM".
  String time(TimeOfDay time, {bool use24Hour = false}) {
    final pattern = _timePattern ?? (_isPortuguese ? 'HH:mm' : 'h:mm a');
    // Quoted text may hold letters that aren't fields.
    final fields = pattern.replaceAll(RegExp("'[^']*'"), '');
    final minute = _two(time.minute);
    final separator = _separatorOf(pattern);
    if (use24Hour || !fields.contains('a')) {
      final padded = use24Hour || fields.contains('HH');
      final hour = padded ? _two(time.hour) : '${time.hour}';
      return '$hour$separator$minute';
    }
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final marker = time.hour < 12 ? strings.timeAm : strings.timePm;
    final clock = '$hour$separator$minute';
    return fields.trimLeft().startsWith('a')
        ? '$marker $clock'
        : '$clock $marker';
  }

  /// Returns what stands between the hour and the minute of the time
  /// [pattern], when a time field reads it back, or `:`.
  static String _separatorOf(String pattern) {
    final between = RegExp('[Hh]+(.*?)m')
        .firstMatch(pattern)
        ?.group(1)
        ?.replaceAll("'", '');
    return between != null && _timeSeparators.contains(between.trim())
        ? between
        : ':';
  }

  /// The separators a time field reads between the hour and the minute.
  static const _timeSeparators = {':', '.', 'h'};

  /// Returns the catalog name of [weekday], counted from Monday 1 to
  /// Sunday 7.
  static Oito2Weekday _weekday(int weekday) => Oito2Weekday.values[weekday % 7];

  /// Returns [value] with at least two digits.
  static String _two(int value) => value.toString().padLeft(2, '0');

  /// Returns the language of [locale], such as `pt` for `pt_BR`.
  static String _languageOf(String locale) =>
      locale.split(RegExp('[-_]')).first.toLowerCase();

  /// Whether dates and times are written the Portuguese way.
  bool get _isPortuguese => _languageOf(locale) == 'pt';

  /// Whether the dates and times of the locale have a fixed format instead
  /// of the one of the `intl` data.
  bool get _hasFixedDates =>
      _isPortuguese || locale == 'en' || locale == 'en_US';

  /// The compact date format of a locale without a fixed one, or null when
  /// the locale has one or `intl` has no date data loaded for it.
  DateFormat? get _dateFormat => _intlDates((locale) => DateFormat.yMd(locale));

  /// The time pattern of a locale without a fixed one, or null as in
  /// [_dateFormat].
  String? get _timePattern =>
      _intlDates((locale) => DateFormat.jm(locale))?.pattern;

  /// Returns the format [create] makes for the locale, or null as in
  /// [_dateFormat].
  DateFormat? _intlDates(DateFormat Function(String locale) create) {
    if (_hasFixedDates) return null;
    try {
      // The data of a region may be under its language only, as for `ar_EG`.
      for (final known in {locale, _languageOf(locale)}) {
        if (DateFormat.localeExists(known)) return create(known);
      }
      return null;
    } on Exception {
      // intl throws its unexported LocaleDataException when the date
      // symbols aren't loaded.
      return null;
    }
  }

  /// The formats [number] built, by locale and number of decimals.
  static final Map<(String, int), NumberFormat> _numberFormats = {};

  /// The symbols [parseNumber] read, by locale.
  static final Map<String, NumberSymbols> _numberSymbols = {};

  /// Three groups of ASCII digits separated by slashes.
  static final _slashDate = RegExp(r'^([0-9]+)/([0-9]+)/([0-9]+)$');

  /// Matches a run of three or more decimal digits in any script.
  static final _longNumber = RegExp(r'\p{Nd}{3,}', unicode: true);

  /// White space, the no-break spaces some locales group digits with
  /// included.
  static final _whiteSpace = RegExp(r'\s+');

  /// ASCII digits with an optional decimal point.
  static final _plainNumber = RegExp(r'^([0-9]*)(?:\.([0-9]*))?$');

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
