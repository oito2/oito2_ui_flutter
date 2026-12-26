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

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../format/format.dart';

/// Returns the locale of [context] as `intl` number formats take it,
/// English when `intl` has no number data for it.
String numberLocaleOf(BuildContext context) => Oito2Format.of(context).locale;

/// The integer and percent formats built so far, by locale.
final Map<String, NumberFormat> _integerFormats = {};
final Map<String, NumberFormat> _decimalFormats = {};
final Map<String, NumberFormat> _percentFormats = {};

/// Returns [value] rounded to a whole number and written as the locale of
/// [context] writes numbers, such as `1,200` in English.
String formatInteger(BuildContext context, num value) {
  final locale = numberLocaleOf(context);
  return _integerFormats
      .putIfAbsent(locale, () => NumberFormat.decimalPattern(locale))
      .format(value.round());
}

/// Returns [value] written as the locale of [context] writes decimal
/// numbers, such as `1,234.5` in English.
String formatDecimal(BuildContext context, num value) {
  final locale = numberLocaleOf(context);
  return _decimalFormats
      .putIfAbsent(locale, () => NumberFormat.decimalPattern(locale))
      .format(value);
}

/// Returns [fraction] as a whole percentage written as the locale of
/// [context] writes it, such as `50%` in English and `50 %` in German.
String formatPercent(BuildContext context, double fraction) {
  final locale = numberLocaleOf(context);
  return _percentFormats
      .putIfAbsent(locale, () => NumberFormat.percentPattern(locale))
      .format(fraction);
}
