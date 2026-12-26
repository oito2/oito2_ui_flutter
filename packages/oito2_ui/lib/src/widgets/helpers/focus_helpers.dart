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

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/focus_visibility.dart';
import '../../tokens/motion.dart';
import '../utilities.dart';

/// Tells a double click from two single clicks on the same target without
/// a double-tap gesture recognizer, which would delay every single click
/// until the double-click timeout.
///
/// A click completes a double click when it lands on the same target as
/// the previous one before [kDoubleTapTimeout] runs out. The timeout runs
/// on a [Timer], so it follows real time whether or not frames are drawn.
class DoubleClickDetector {
  Object? _pending;
  Timer? _timer;

  /// Records a click on [target] and returns whether it completes a double
  /// click.
  bool click(Object target) {
    if (_timer != null && _pending == target) {
      cancel();
      return true;
    }
    _timer?.cancel();
    _pending = target;
    _timer = Timer(kDoubleTapTimeout, cancel);
    return false;
  }

  /// Forgets the pending click and stops its timeout.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }
}

/// A focus node that the widget gives or, when it gives none, the state
/// owns.
///
/// [onEffectiveFocusChange] listens to the node in use and moves to the
/// new node when the widget starts or stops giving one, or gives another.
/// An owned node that a given node replaces is disposed after the frame;
/// a node still owned is disposed with the state.
mixin OwnedFocusNodeMixin<W extends StatefulWidget> on State<W> {
  FocusNode? _ownedFocusNode;
  late FocusNode _listenedFocusNode;

  /// The node [widget] gives, if any.
  FocusNode? get widgetFocusNode;

  /// Creates the node owned while the widget gives none; a plain
  /// [FocusNode] by default.
  FocusNode createOwnedFocusNode() => FocusNode();

  /// Called whenever the node in use notifies its listeners, such as when
  /// it gains or loses focus; does nothing by default.
  void onEffectiveFocusChange() {}

  /// The node in use: the widget's, or the one this state owns.
  FocusNode get effectiveFocusNode =>
      widgetFocusNode ?? (_ownedFocusNode ??= createOwnedFocusNode());

  @override
  void initState() {
    super.initState();
    _listenedFocusNode = effectiveFocusNode
      ..addListener(onEffectiveFocusChange);
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = effectiveFocusNode;
    if (identical(current, _listenedFocusNode)) return;
    _listenedFocusNode.removeListener(onEffectiveFocusChange);
    _listenedFocusNode = current..addListener(onEffectiveFocusChange);
    final owned = _ownedFocusNode;
    if (owned != null && !identical(owned, current)) {
      _ownedFocusNode = null;
      // The node may still be attached until this frame rebuilds.
      disposeAfterFrame([owned]);
    }
  }

  @override
  void dispose() {
    _listenedFocusNode.removeListener(onEffectiveFocusChange);
    _ownedFocusNode?.dispose();
    super.dispose();
  }
}

/// A controller that the widget gives or, when it gives none, the state
/// owns.
///
/// [onControllerChange] listens to the controller in use and moves to the
/// new controller when the widget starts or stops giving one, or gives
/// another, after which [didChangeController] runs. An owned controller
/// that a given controller replaces is disposed after the frame; a
/// controller still owned is disposed with the state.
mixin OwnedControllerMixin<W extends StatefulWidget, C extends ChangeNotifier>
    on State<W> {
  C? _ownedController;
  late C _listenedController;

  /// The controller [widget] gives, if any.
  C? get widgetController;

  /// Creates the controller owned while the widget gives none.
  C createOwnedController();

  /// Called when the controller in use notifies its listeners; does
  /// nothing by default.
  void onControllerChange() {}

  /// Called after the controller in use changed from [previous]; does
  /// nothing by default.
  void didChangeController(C previous) {}

  /// The controller in use: the widget's, or the one this state owns.
  C get effectiveController =>
      widgetController ?? (_ownedController ??= createOwnedController());

  @override
  void initState() {
    super.initState();
    _listenedController = effectiveController..addListener(onControllerChange);
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = effectiveController;
    final previous = _listenedController;
    if (identical(current, previous)) return;
    previous.removeListener(onControllerChange);
    _listenedController = current..addListener(onControllerChange);
    final owned = _ownedController;
    if (owned != null && !identical(owned, current)) {
      _ownedController = null;
      // Widgets below may still listen to it until this frame rebuilds.
      disposeAfterFrame([owned]);
    }
    didChangeController(previous);
  }

  @override
  void dispose() {
    _listenedController.removeListener(onControllerChange);
    _ownedController?.dispose();
    super.dispose();
  }
}

/// Returns the chevron icon pointing toward the end of [context]'s
/// reading direction when [forward], and toward its start otherwise.
IconData directionalChevron(BuildContext context, {required bool forward}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return forward != rtl ? LucideIcons.chevron_right : LucideIcons.chevron_left;
}

/// Returns the arrow keys that move toward the start (`back`) and the end
/// (`forward`) of [context]'s reading direction.
({LogicalKeyboardKey back, LogicalKeyboardKey forward}) readingArrowsOf(
  BuildContext context,
) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return rtl
      ? (
          back: LogicalKeyboardKey.arrowRight,
          forward: LogicalKeyboardKey.arrowLeft,
        )
      : (
          back: LogicalKeyboardKey.arrowLeft,
          forward: LogicalKeyboardKey.arrowRight,
        );
}

/// Scrolls the scroll view around [item] to center it, unless it is
/// already fully visible.
///
/// The scroll animates for [duration], or jumps when it is null or
/// animations are disabled. Returns false when [item] isn't laid out in a
/// scroll view, and true otherwise.
bool revealCentered(BuildContext item, {Duration? duration}) {
  final box = item.findRenderObject();
  if (box == null || !box.attached) return false;
  final viewport = RenderAbstractViewport.maybeOf(box);
  final position = Scrollable.maybeOf(item)?.position;
  if (viewport == null || position == null) return false;
  final atTop = viewport.getOffsetToReveal(box, 0).offset;
  final atBottom = viewport.getOffsetToReveal(box, 1).offset;
  if (position.pixels >= atBottom && position.pixels <= atTop) return true;
  final target = viewport
      .getOffsetToReveal(box, 0.5)
      .offset
      .clamp(position.minScrollExtent, position.maxScrollExtent);
  final reduced = MediaQuery.maybeDisableAnimationsOf(item) ?? false;
  if (duration != null && !reduced) {
    position.animateTo(target, duration: duration, curve: Oito2Motion.standard);
  } else {
    position.jumpTo(target);
  }
  return true;
}

/// Disposes [notifiers], such as focus nodes and text controllers, after
/// the current frame, once the widgets that still hold them are rebuilt.
void disposeAfterFrame(Iterable<ChangeNotifier> notifiers) {
  final pending = notifiers.toList();
  if (pending.isEmpty) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    for (final notifier in pending) {
      notifier.dispose();
    }
  });
}

/// Switches a widget between showing a value and editing it in place in a
/// text field, moving the focus into the field and back.
///
/// The state builds a `TextField` with [editController] and [editFocus]
/// while [isEditing], and calls [startEditing] and [stopEditing].
mixin InPlaceEditMixin<W extends StatefulWidget> on State<W> {
  /// The text of the field while editing.
  final editController = TextEditingController();

  /// The focus node of the field while editing.
  late final FocusNode editFocus = FocusNode(
    debugLabel: '${W.toString()} field',
  )..addListener(_onEditFocus);

  /// Whether the field is shown.
  bool get isEditing => _isEditing;
  bool _isEditing = false;

  /// The node that takes the focus back when editing stops.
  FocusNode? get editReturnFocus;

  /// Called when the field loses the focus while editing.
  void onEditFocusLost();

  void _onEditFocus() {
    if (!editFocus.hasFocus && _isEditing) onEditFocusLost();
  }

  /// Shows the field with [text] all selected and focuses it once it is
  /// built.
  void startEditing(String text) {
    editController.value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    setState(() => _isEditing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isEditing) editFocus.requestFocus();
    });
  }

  /// Hides the field, giving the focus to [editReturnFocus] after the
  /// frame when [refocus]; does nothing when not editing.
  void stopEditing({required bool refocus}) {
    if (!_isEditing) return;
    setState(() => _isEditing = false);
    if (refocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) editReturnFocus?.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    editFocus
      ..removeListener(_onEditFocus)
      ..dispose();
    editController.dispose();
    super.dispose();
  }
}

/// An [Oito2FocusBorder] that shows only while the control [builder]
/// builds has the keyboard focus itself, not a control inside it, such
/// as a switch at the end of a tappable row.
///
/// [builder] receives the focus node to hand to the control, such as an
/// [InkWell]: [focusNode] when given, or one this widget owns.
class OwnFocusBorder extends StatefulWidget {
  /// Creates a border around the control [builder] builds.
  const OwnFocusBorder({
    super.key,
    required this.builder,
    this.focusNode,
    this.borderRadius,
  });

  /// Builds the control with the given focus node.
  final Widget Function(FocusNode focusNode) builder;

  /// The focus node of the control; one is created when null.
  final FocusNode? focusNode;

  /// The ring corner radius; defaults to that of [Oito2FocusBorder].
  final BorderRadius? borderRadius;

  @override
  State<OwnFocusBorder> createState() => _OwnFocusBorderState();
}

class _OwnFocusBorderState extends State<OwnFocusBorder> {
  FocusNode? _ownedNode;

  FocusNode get _node =>
      widget.focusNode ?? (_ownedNode ??= FocusNode(debugLabel: 'OwnFocus'));

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(OwnFocusBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.focusNode ?? _ownedNode;
    if (!identical(old, _node)) {
      old?.removeListener(_onFocus);
      _node.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    _ownedNode?.dispose();
    super.dispose();
  }

  /// Rebuilds as the focus moves onto or off the control itself.
  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Oito2FocusVisibilityBuilder(
    builder: (context, keyboard, child) => Oito2FocusBorder(
      focused: keyboard && _node.hasPrimaryFocus,
      borderRadius: widget.borderRadius,
      child: child!,
    ),
    child: widget.builder(_node),
  );
}

/// One [GlobalKey] per item of a list of items, kept while the selection
/// moves, so the focused item keeps its element and its focus.
mixin ItemKeysMixin<W extends StatefulWidget> on State<W> {
  final Map<int, GlobalKey> _itemKeys = {};

  /// Returns the key of the item at [index], made on first use.
  GlobalKey keyForItem(int index) =>
      _itemKeys.putIfAbsent(index, GlobalKey.new);

  /// Drops the keys of the items at [length] and after, which no longer
  /// exist.
  void pruneItemKeys(int length) =>
      _itemKeys.removeWhere((index, _) => index >= length);

  /// Returns the context of the item at [index], or null when it isn't
  /// built.
  BuildContext? itemContext(int index) => _itemKeys[index]?.currentContext;
}
