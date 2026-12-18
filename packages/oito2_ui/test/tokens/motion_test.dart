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
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart' show Oito2MotionTokens;

void main() {
  test('durations are the motion tokens', () {
    expect(Oito2Motion.fast, const Duration(milliseconds: 100));
    expect(Oito2Motion.normal, const Duration(milliseconds: 160));
    expect(Oito2Motion.slow, const Duration(milliseconds: 240));
    expect(Oito2Motion.emphasis, const Duration(milliseconds: 360));
  });

  test('the standard curve is the standard easing token', () {
    const token = Oito2MotionTokens.easingStandard;
    final curve = Oito2Motion.standard as Cubic;
    expect(
      [curve.a, curve.b, curve.c, curve.d],
      [token.x1, token.y1, token.x2, token.y2],
    );
  });

  test('desktop page transitions last the slow duration both ways', () {
    const builder = Oito2DesktopPageTransitionsBuilder();
    expect(builder.transitionDuration, Oito2Motion.slow);
    expect(builder.reverseTransitionDuration, Oito2Motion.slow);
  });
}
