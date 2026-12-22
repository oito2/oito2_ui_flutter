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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/src/widgets/row_drag.dart';

import '../support/pump.dart';

void main() {
  test('reorderIndex counts the gap before the item is taken out', () {
    expect(reorderIndex(2, 0), 0);
    expect(reorderIndex(2, 2), 2);
    expect(reorderIndex(2, 3), 2);
    expect(reorderIndex(2, 5), 4);
  });

  group('DragFeedback', () {
    testWidgets('shows the label at the pointer, follows it and hides', (
      tester,
    ) async {
      final feedback = DragFeedback();
      addTearDown(feedback.dispose);
      await pumpOito2(tester, const Center(child: Text('Row')));
      final context = tester.element(find.text('Row'));

      feedback.show(context, 'Moving row', const Offset(100, 50));
      await tester.pump();
      expect(feedback.isShowing, isTrue);
      expect(tester.getTopLeft(find.text('Moving row')).dx, greaterThan(100));
      final before = tester.getTopLeft(find.text('Moving row'));

      feedback.move(const Offset(200, 150));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Moving row')) - before,
        const Offset(100, 100),
      );

      feedback.hide();
      await tester.pump();
      expect(feedback.isShowing, isFalse);
      expect(find.text('Moving row'), findsNothing);
    });

    testWidgets('marks a place where the drop is not allowed', (tester) async {
      final feedback = DragFeedback();
      addTearDown(feedback.dispose);
      await pumpOito2(tester, const Center(child: Text('Row')));
      feedback.show(tester.element(find.text('Row')), 'Row', Offset.zero);
      await tester.pump();
      final icons = find.descendant(
        of: find.ancestor(
          of: find.text('Row').last,
          matching: find.byType(DecoratedBox),
        ),
        matching: find.byType(Icon),
      );
      final allowedIcons = icons.evaluate().length;

      feedback.allowed = false;
      await tester.pump();
      expect(icons.evaluate().length, greaterThan(allowedIcons));
      feedback.allowed = true;
      await tester.pump();
      expect(icons.evaluate().length, allowedIcons);
    });

    testWidgets('a second show replaces the first label', (tester) async {
      final feedback = DragFeedback();
      addTearDown(feedback.dispose);
      await pumpOito2(tester, const Center(child: Text('Row')));
      final context = tester.element(find.text('Row'));
      feedback
        ..show(context, 'First', Offset.zero)
        ..show(context, 'Second', Offset.zero);
      await tester.pump();
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('shows nothing without an overlay', (tester) async {
      final feedback = DragFeedback();
      addTearDown(feedback.dispose);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Text('Row'),
        ),
      );
      feedback.show(tester.element(find.text('Row')), 'Row', Offset.zero);
      expect(feedback.isShowing, isFalse);
    });
  });
}
