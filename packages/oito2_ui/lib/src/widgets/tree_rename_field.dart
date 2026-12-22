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

part of 'tree_view.dart';

/// The inline field of a node being renamed: Enter or leaving it keeps
/// the text, Escape cancels.
class _RenameField extends StatefulWidget {
  const _RenameField({
    required this.initial,
    required this.onDone,
    required this.onDiscarded,
  });

  final String initial;

  /// Called once with the new text, or null when cancelled; `byKey` is
  /// true when Enter or Escape ended the edit, and false when the field
  /// lost the focus.
  final void Function(String? text, {required bool byKey}) onDone;

  /// Called after the frame in which the field is removed without having
  /// reported through [onDone], such as when its row is filtered out,
  /// removed or scrolled away.
  final VoidCallback onDiscarded;

  @override
  State<_RenameField> createState() => _RenameFieldState();
}

class _RenameFieldState extends State<_RenameField> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );
  final _focus = FocusNode();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _finish(_controller.text.trim(), byKey: false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    if (!_done) {
      _done = true;
      // The tree may still be building, so it learns after the frame.
      final discarded = widget.onDiscarded;
      WidgetsBinding.instance.addPostFrameCallback((_) => discarded());
    }
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Reports [text] through [_RenameField.onDone] the first time only;
  /// [byKey] tells whether a key ended the edit.
  void _finish(String? text, {bool byKey = true}) {
    if (_done) return;
    _done = true;
    widget.onDone(text, byKey: byKey);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => _finish(null),
      },
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        onSubmitted: (text) => _finish(text.trim()),
        decoration: bareInputDecoration(),
      ),
    );
  }
}
