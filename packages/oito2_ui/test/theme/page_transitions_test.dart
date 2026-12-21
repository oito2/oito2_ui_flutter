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

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

/// Pumps an app on [platform] that shows a page named `First`, inside a
/// [MediaQuery] that asks to disable animations, as an app setting does.
Future<GlobalKey<NavigatorState>> _pumpApp(
  WidgetTester tester,
  TargetPlatform platform,
) async {
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData.fromView(tester.view)
          .copyWith(disableAnimations: true),
      child: MaterialApp(
        navigatorKey: navigator,
        theme: Oito2Theme.light(
          platform: Oito2Platform(targetPlatform: platform, isWeb: false),
        ),
        home: const Scaffold(body: Center(child: Text('First'))),
      ),
    ),
  );
  return navigator;
}

/// Expects the text [label] to be shown in its final place, with no fade,
/// slide or scale of the route around it.
void _expectSettled(WidgetTester tester, String label) {
  final finder = find.text(label);
  expect(finder, findsOneWidget);
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(of: finder, matching: find.byType(FadeTransition)),
  )) {
    expect(fade.opacity.value, 1);
  }
  final box = tester.renderObject<RenderBox>(finder);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(
    box.localToGlobal(Offset.zero) + box.size.center(Offset.zero),
    Offset(size.width / 2, size.height / 2),
  );
}

void main() {
  for (final platform in [
    TargetPlatform.linux,
    TargetPlatform.windows,
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  ]) {
    testWidgets('pages change at once without animations on ${platform.name}', (
      tester,
    ) async {
      final navigator = await _pumpApp(tester, platform);
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Center(child: Text('Second'))),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      _expectSettled(tester, 'Second');

      navigator.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('Second'), findsNothing);
      _expectSettled(tester, 'First');
      await tester.pumpAndSettle();
    });
  }

  test('the theme keeps each platform transition behind the reduced-motion '
      'wrapper', () {
    final builders = oito2PageTransitionsTheme().builders;
    expect(
      builders[TargetPlatform.linux],
      isA<Oito2DesktopPageTransitionsBuilder>(),
    );
    final defaults = const PageTransitionsTheme().builders;
    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      expect(
        builders[platform]!.transitionDuration,
        defaults[platform]!.transitionDuration,
      );
      expect(
        builders[platform]!.delegatedTransition == null,
        defaults[platform]!.delegatedTransition == null,
      );
    }
  });
}
