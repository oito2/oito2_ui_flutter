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

// Runs the widget rule suites and the text suites.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import 'src/l10n_manifest.g.dart';
import 'support.dart';

/// Returns [sort] as the vectors write it.
Map<String, Object?>? sortJson(Oito2SortDescriptor? sort) => sort == null
    ? null
    : {'column': sort.column, 'direction': sort.direction.name};

/// Returns the sort the vectors write as [json].
Oito2SortDescriptor? sortOf(Object? json) => switch (json) {
  {'column': final String column, 'direction': final String direction} =>
    Oito2SortDescriptor(column, Oito2SortDirection.values.byName(direction)),
  _ => null,
};

/// Returns the locale of the BCP 47 [tag], such as `pt-BR`, with the
/// language in lower case and the region in upper case; an empty [tag]
/// is the undetermined language `und`.
Locale localeOf(String tag) {
  final [language, ...rest] = tag.split(RegExp('[-_]'));
  return Locale(
    language.isEmpty ? 'und' : language.toLowerCase(),
    rest.isEmpty ? null : rest.first.toUpperCase(),
  );
}

/// Returns the oito2 strings of the vector [locale].
Oito2Localizations stringsOf(String locale) =>
    Oito2Localizations.forLocale(localeOf(locale));

/// Returns the BCP 47 tag of a Flutter [localeName], such as `pt-BR` for
/// `pt_BR`.
String tagOf(String localeName) => localeName.replaceAll('_', '-');

void main() {
  runSuite(
    'widgets/info-severity',
    (i) => Oito2InfoType.values.byName(i['type']! as String).severity,
  );
  runSuite('widgets/alert-stack', (i) {
    final (:visible, :hidden) = Oito2AlertStack.arrange(
      [
        for (final t in i['types']! as List)
          Oito2InfoType.values.byName(t as String),
      ],
      maxVisible: i['maxVisible']! as int,
      expanded: i['expanded']! as bool,
      leaving: (i['leaving']! as List).cast<int>().toSet(),
    );
    return {'visible': visible, 'hidden': hidden};
  });
  runSuite(
    'widgets/sort-cycle',
    (i) => sortJson(
      Oito2DataTable.nextSort(sortOf(i['current']), i['activated']! as String),
    ),
  );
  runSuite('widgets/usage-bar', (i) {
    final bar = Oito2UsageBar(
      value: number(i['value']),
      total: number(i['total']),
      warningAt: number(i['warningAt']),
      dangerAt: number(i['dangerAt']),
    );
    return {'fraction': bar.fraction, 'tone': bar.tone?.name};
  });
  runSuite(
    'widgets/column-widths',
    (i) => Oito2TableColumn.resolveWidths(
      [
        for (final c in (i['columns']! as List).cast<Map<String, Object?>>())
          Oito2TableColumn<Object?>(
            id: c['id']! as String,
            label: c['id']! as String,
            width: switch (c['width']) {
              {'fixed': final num fixed} => Oito2ColumnWidth.fixed(
                fixed.toDouble(),
              ),
              {'flex': final num flex, 'min': final num min} =>
                Oito2ColumnWidth.flex(flex.toDouble(), min: min.toDouble()),
              final other => throw ArgumentError.value(other, 'width'),
            },
          ),
      ],
      number(i['available']),
      overrides: {
        for (final MapEntry(:key, :value)
            in (i['overrides']! as Map<String, Object?>).entries)
          key: number(value),
      },
    ),
  );
  runSuite('widgets/breadcrumb', (i) {
    final widths = [for (final w in i['widths']! as List) number(w)];
    final (
      :collapsedStart,
      :collapsedEnd,
      :lastTruncated,
    ) = Oito2Breadcrumb.collapse(
      widths,
      maxWidth: number(i['maxWidth']),
      buttonWidth: number(i['buttonWidth']),
      minSegmentWidth: number(i['minSegmentWidth']),
      editWidth: number(i['editWidth']),
    );
    bool hidden(int index) => index >= collapsedStart && index < collapsedEnd;
    return {
      'visible': [
        for (var index = 0; index < widths.length; index++)
          if (!hidden(index)) index,
      ],
      'collapsed': [
        for (var index = 0; index < widths.length; index++)
          if (hidden(index)) index,
      ],
      'lastTruncated': lastTruncated,
    };
  });
  test('widgets/breadcrumb: the measures are the constants of the suite', () {
    expect(Suite.load('widgets/breadcrumb').constants, {
      'separatorWidth': Oito2Breadcrumb.separatorWidth,
      'buttonWidth': Oito2Breadcrumb.buttonWidth,
      'editGap': Oito2Spacing.xs,
      'minTouchTarget': Oito2Sizes.minTouchTarget,
    });
  });
  runSuite(
    'widgets/week-schedule-index',
    (i) => Oito2WeekScheduleGrid.indexOf(
      i['day']! as int,
      i['slot']! as int,
      slotsPerDay: i['slotsPerDay']! as int,
    ),
  );
  runSuiteAsync('widgets/week-schedule-day-order', (i) async {
    // Loads the date symbols of every locale, as an app with
    // GlobalMaterialLocalizations has them.
    await initializeDateFormatting();
    final first = Oito2WeekScheduleGrid.firstDayOfWeekIndexOf(
      i['locale']! as String,
    )!;
    return {
      'firstDayOfWeekIndex': first,
      'days': [
        for (var row = 0; row < 7; row++)
          Oito2WeekScheduleGrid.dayOfRow(row, firstDayOfWeekIndex: first),
      ],
    };
  });
  runSuite('widgets/sparkline', (i) {
    final stats = Oito2SparklineStats.of([
      for (final v in i['values']! as List) number(v),
    ], trendThreshold: number(i['trendThreshold']));
    return {
      'stats': stats == null
          ? null
          : {
              'count': stats.count,
              'min': stats.min,
              'max': stats.max,
              'first': stats.first,
              'last': stats.last,
              'minIndex': stats.minIndex,
              'maxIndex': stats.maxIndex,
              'lastIndex': stats.lastIndex,
              'trend': stats.trend.name,
            },
      'summary': {
        for (final locale in ['en', 'pt-BR'])
          locale:
              stats?.describe(stringsOf(locale)) ?? stringsOf(locale).noData,
      },
    };
  });
  runSuite(
    'widgets/pagination',
    (i) => oito2PaginationItems(
      i['page']! as int,
      i['count']! as int,
      siblingCount: i['siblingCount']! as int,
      boundaryCount: i['boundaryCount']! as int,
    ),
  );
  runWidgetSuite('widgets/avatar', (tester, i) async {
    final name = i['name']! as String;
    await tester.pumpWidget(MaterialApp(home: Oito2Avatar(name: name)));
    final color = tester
        .widget<Container>(
          find.descendant(
            of: find.byType(ClipRRect),
            matching: find.byType(Container),
          ),
        )
        .color;
    return {
      'initials': oito2Initials(name),
      'color': Oito2AccentColor.values
          .where((accent) => accent.color == color)
          .firstOrNull
          ?.name,
    };
  });
  test('widgets/avatar: the accents are the constants of the suite', () {
    expect([
      for (final accent in Oito2AccentColor.values) accent.name,
    ], Suite.load('widgets/avatar').constants['accents']);
  });
  test('widgets/sparkline: the default threshold is the constant', () {
    expect(
      Oito2SparklineStats.defaultTrendThreshold,
      Suite.load('widgets/sparkline').constants['defaultTrendThreshold'],
    );
  });

  runSuite('l10n/messages', (i) {
    final strings = stringsOf(i['locale']! as String);
    expect(tagOf(strings.localeName), i['locale']);
    return messageManifest[i['message']! as String]!(
      strings,
      i['args']! as Map<String, Object?>,
    );
  });
  runSuite(
    'l10n/locale-fallback',
    (i) => tagOf(stringsOf(i['locale']! as String).localeName),
  );
}
