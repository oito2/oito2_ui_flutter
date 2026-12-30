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
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart' show Oito2MotionTokens;

/// Animation durations and the easing curve of OITO2 UI.
///
/// Every transition of a component uses one of these durations and
/// [standard]; the animated icons and the skeleton's pulse are
/// illustrations and keep their own timing. When the system or the app
/// asks for reduced motion, components change state at once instead.
abstract final class Oito2Motion {
  /// Hover and press feedback and small state changes: 100 ms.
  static const Duration fast = Oito2MotionTokens.durationFast;

  /// The default for markers sliding, sections opening and fades: 160 ms.
  static const Duration normal = Oito2MotionTokens.durationNormal;

  /// Panels, sheets and drawers entering and leaving, and scrolling to a
  /// position: 240 ms.
  static const Duration slow = Oito2MotionTokens.durationSlow;

  /// Rare emphasis on a large change of the screen: 360 ms.
  static const Duration emphasis = Oito2MotionTokens.durationEmphasis;

  /// The standard easing, `cubic-bezier(0.2, 0, 0, 1)`: fast at the start
  /// and gentle at the end.
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// How long the pointer rests on a control before its tooltip shows:
  /// 500 ms.
  static const Duration tooltipDelay = Oito2MotionTokens.delayTooltip;

  /// How long the pointer rests on an element before its hover card opens:
  /// 500 ms.
  static const Duration hoverCardOpenDelay =
      Oito2MotionTokens.delayHoverCardOpen;

  /// How long a hover card stays open after the pointer leaves it and its
  /// element: 300 ms.
  static const Duration hoverCardCloseDelay =
      Oito2MotionTokens.delayHoverCardClose;

  /// How long a toast stays on screen before it closes by itself: 4 s.
  static const Duration toastDelay = Oito2MotionTokens.delayToast;

  /// How long a copy button shows that the text was copied: 1.5 s.
  static const Duration copiedDelay = Oito2MotionTokens.delayCopied;

  /// The pause after which the next key typed in a list or a tree starts a
  /// new search: 600 ms.
  static const Duration typeAheadDelay = Oito2MotionTokens.delayTypeAhead;

  /// How long a finger rests on an element before it counts as a long
  /// press: 500 ms.
  static const Duration longPressDelay = Oito2MotionTokens.delayLongPress;
}
