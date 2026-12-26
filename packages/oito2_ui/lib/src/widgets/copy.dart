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

import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import 'form.dart' show Oito2FieldLabel;
import 'icon_buttons.dart';
import 'swap.dart';
import 'touch_target.dart';
import 'widget_helpers.dart';

/// An icon button that copies [text] to the clipboard.
///
/// After a copy the icon turns into a check mark and the tooltip into
/// "Copied" for [feedbackDuration], and assistive technologies hear the
/// change. When the platform refuses the copy, such as a browser without
/// clipboard permission, the button shows a cross and "Couldn't copy"
/// instead, and [onError] receives the error.
///
/// With [clearAfter], the clipboard is emptied that long after a copy,
/// even when the button left the tree meanwhile; a later copy from any
/// such button starts the wait again. The clipboard isn't read first, so
/// whatever it holds by then is emptied too.
class Oito2CopyButton extends StatefulWidget {
  /// Creates a copy button.
  const Oito2CopyButton({
    super.key,
    required this.text,
    this.tooltip,
    this.onCopied,
    this.onError,
    this.feedbackDuration = const Duration(milliseconds: 1500),
    this.clearAfter,
  });

  /// The text copied.
  final String text;

  /// The tooltip before copying; defaults to the localized "Copy".
  final String? tooltip;

  /// Called after each copy.
  final VoidCallback? onCopied;

  /// Called with the error when the platform refuses a copy.
  final ValueChanged<Object>? onError;

  /// How long the check mark and the "Copied" tooltip, or the failure,
  /// show.
  final Duration feedbackDuration;

  /// How long after a copy the clipboard is emptied; never when null.
  final Duration? clearAfter;

  @override
  State<Oito2CopyButton> createState() => _Oito2CopyButtonState();
}

/// The pending emptying of the clipboard after a copy with
/// [Oito2CopyButton.clearAfter], shared so the latest copy decides.
Timer? _clearTimer;

/// Empties the clipboard after [delay], replacing a pending emptying.
void _clearClipboardAfter(Duration delay) {
  _clearTimer?.cancel();
  _clearTimer = Timer(delay, () {
    _clearTimer = null;
    // A refused write leaves the clipboard as it is.
    Clipboard.setData(const ClipboardData(text: '')).ignore();
  });
}

/// Tracks the copied state of [Oito2CopyButton] and the timer that
/// resets it.
class _Oito2CopyButtonState extends State<Oito2CopyButton> {
  /// Whether the last copy succeeded, while its feedback shows; null
  /// shows the idle state.
  bool? _copied;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Copies the text, reports the copy or the error and schedules the
  /// emptying of the clipboard, even when the button left the tree during
  /// the copy; then shows whether it worked and schedules the reset after
  /// the feedback duration.
  Future<void> _copy() async {
    final clearAfter = widget.clearAfter;
    final onCopied = widget.onCopied;
    final onError = widget.onError;
    Object? error;
    try {
      await Clipboard.setData(ClipboardData(text: widget.text));
    } on Exception catch (e) {
      error = e;
    }
    if (error == null) {
      if (clearAfter != null) _clearClipboardAfter(clearAfter);
      onCopied?.call();
    } else {
      onError?.call(error);
    }
    if (!mounted) return;
    setState(() => _copied = error == null);
    _timer?.cancel();
    _timer = Timer(widget.feedbackDuration, () {
      if (mounted) setState(() => _copied = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = Oito2Localizations.of(context);
    final colors = semanticColorsOf(context);
    final copied = _copied;
    final tooltip = switch (copied) {
      true => strings.copied,
      false => strings.copyFailed,
      null =>
        widget.tooltip ?? MaterialLocalizations.of(context).copyButtonLabel,
    };
    return Semantics(
      liveRegion: copied != null,
      child: Oito2IconButton(
        tooltip: tooltip,
        onPressed: _copy,
        icon: Oito2Swap(
          swapped: copied != null,
          effect: Oito2SwapEffect.scale,
          off: const Icon(LucideIcons.copy),
          on: copied == false
              ? Icon(LucideIcons.x, color: colors.errorText)
              : Icon(LucideIcons.check, color: colors.success),
        ),
      ),
    );
  }
}

/// A read-only field showing [value], such as a link or a token, with an
/// [Oito2CopyButton] at its end.
class Oito2CopyField extends StatefulWidget {
  /// Creates a copy field.
  const Oito2CopyField({
    super.key,
    required this.value,
    this.labelText,
    this.obscure = false,
    this.onCopied,
    this.onError,
  });

  /// The text shown and copied.
  final String value;

  /// The field label, shown above the field by [Oito2FieldLabel].
  final String? labelText;

  /// Whether the value shows as dots, such as for a secret; the clipboard
  /// is then emptied 60 seconds after a copy.
  final bool obscure;

  /// Called after each copy.
  final VoidCallback? onCopied;

  /// Called with the error when the platform refuses a copy.
  final ValueChanged<Object>? onError;

  @override
  State<Oito2CopyField> createState() => _Oito2CopyFieldState();
}

/// Keeps the read-only field text of [Oito2CopyField] in sync with its
/// value.
class _Oito2CopyFieldState extends State<Oito2CopyField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(Oito2CopyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On touch platforms the field and its copy button reach 48-pixel tap
    // targets without growing the field.
    return Oito2FieldLabel(
      label: widget.labelText,
      child: Oito2TouchTarget(
        child: TextField(
          controller: _controller,
          readOnly: true,
          obscureText: widget.obscure,
          decoration: InputDecoration(
            suffixIcon: FieldButtonSlot(
              child: Oito2CopyButton(
                text: widget.value,
                clearAfter: widget.obscure ? const Duration(seconds: 60) : null,
                onCopied: widget.onCopied,
                onError: widget.onError,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
