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
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The keyboard modality of the app: whether the user is moving through
/// the interface with the keyboard, which is when focus rings show.
///
/// The value starts false. A navigation key (Tab, an arrow key, Home,
/// End, Page Up or Page Down, with or without modifiers) turns it on; a
/// mouse button, a touch or a pen press turns it off. Moving the pointer,
/// hovering, scrolling and other keys leave it unchanged.
///
/// The modality drives [FocusManager.highlightStrategy]: while it is on
/// the strategy is [FocusHighlightStrategy.alwaysTraditional], and while
/// it is off [FocusHighlightStrategy.alwaysTouch], so every widget that
/// follows [FocusManager.highlightMode] shows the keyboard focus only
/// while the modality is on. Apps that use it should not set the
/// strategy themselves.
///
/// Text fields show their focus border whatever the modality, since they
/// hold the caret.
class Oito2FocusVisibility extends ChangeNotifier
    implements ValueListenable<bool> {
  Oito2FocusVisibility._();

  static final Oito2FocusVisibility _instance = Oito2FocusVisibility._();

  /// The modality of the app, attached to the current [FocusManager].
  ///
  /// Reading it starts tracking the keyboard and the pointer. When the
  /// focus manager is replaced (as between widget tests), the modality
  /// starts over, off.
  static Oito2FocusVisibility get instance => _instance.._attach();

  /// Whether the keyboard modality is on, which reads the [instance].
  static bool get isOn => instance.value;

  /// The navigation keys that turn the modality on.
  static final Set<LogicalKeyboardKey> navigationKeys = Set.unmodifiable({
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.home,
    LogicalKeyboardKey.end,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.pageDown,
  });

  FocusManager? _manager;
  bool _value = false;

  /// Does nothing: the modality lives as long as the app, so disposing it
  /// would break every widget that follows it.
  @override
  // ignore: must_call_super
  void dispose() {}

  @override
  bool get value => _value;

  /// Starts tracking the keyboard and the pointer for the current focus
  /// manager, once per manager, with the modality off.
  void _attach() {
    final manager = FocusManager.instance;
    if (identical(manager, _manager)) return;
    final pointer = GestureBinding.instance.pointerRouter;
    if (_manager != null) {
      HardwareKeyboard.instance.removeHandler(_onKey);
      pointer.removeGlobalRoute(_onPointer);
    }
    _manager = manager;
    _value = false;
    HardwareKeyboard.instance.addHandler(_onKey);
    pointer.addGlobalRoute(_onPointer);
    _applyStrategy();
  }

  /// Sets the highlight strategy of the focus manager from the modality.
  ///
  /// A change of strategy notifies the widgets that follow the highlight
  /// mode, so during a frame it waits until the frame ends.
  void _applyStrategy() {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks ||
        scheduler.schedulerPhase == SchedulerPhase.midFrameMicrotasks) {
      scheduler.addPostFrameCallback((_) => _applyStrategy());
      return;
    }
    final strategy = _value
        ? FocusHighlightStrategy.alwaysTraditional
        : FocusHighlightStrategy.alwaysTouch;
    final manager = _manager;
    if (manager != null && manager.highlightStrategy != strategy) {
      manager.highlightStrategy = strategy;
    }
  }

  /// Turns the modality on for a navigation key press or repeat; lets
  /// every key go on to the app.
  bool _onKey(KeyEvent event) {
    if (event is! KeyUpEvent && navigationKeys.contains(event.logicalKey)) {
      _set(true);
    }
    return false;
  }

  /// Turns the modality off for a pointer press.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _set(false);
  }

  /// Stores [value], applies it to the focus manager and, when it
  /// changed, rebuilds the widgets around the focused one and notifies
  /// the listeners.
  void _set(bool value) {
    if (value == _value) return;
    _value = value;
    _applyStrategy();
    _rebuildAroundFocus();
    notifyListeners();
  }

  /// Rebuilds the closest ancestors of the focused widget, so that
  /// controls that resolve their focus ring from their focused state
  /// draw or drop it although the focus itself did not move.
  ///
  /// It stops at a scrollable, an overlay or a navigator, which hold whole
  /// lists and pages that a change of the ring never needs to rebuild.
  void _rebuildAroundFocus() {
    final context = _manager?.primaryFocus?.context;
    if (context is! Element || !context.mounted) return;
    var depth = 0;
    context.markNeedsBuild();
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Scrollable || widget is Overlay || widget is Navigator) {
        return false;
      }
      element.markNeedsBuild();
      return ++depth < _rebuildDepth;
    });
  }

  /// How many ancestors of the focused widget [_rebuildAroundFocus]
  /// rebuilds: enough to reach the control that owns the focus node.
  static const int _rebuildDepth = 32;

  /// Sets the modality, as a navigation key or a pointer press would.
  @visibleForTesting
  void debugSet(bool value) {
    _attach();
    _set(value);
  }
}

/// Builds its content again whenever the keyboard modality of
/// [Oito2FocusVisibility] changes.
class Oito2FocusVisibilityBuilder extends StatelessWidget {
  /// Creates a builder that follows the keyboard modality.
  const Oito2FocusVisibilityBuilder({
    super.key,
    required this.builder,
    this.child,
  });

  /// Builds the content from whether the modality is on and [child].
  final ValueWidgetBuilder<bool> builder;

  /// A part of the content that does not depend on the modality.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Oito2FocusVisibility.instance,
      builder: builder,
      child: child,
    );
  }
}
