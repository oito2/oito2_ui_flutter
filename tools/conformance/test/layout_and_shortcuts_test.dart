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

// Runs the layout and keyboard shortcut suites.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import 'support.dart';

/// Returns the [TargetPlatform] the vectors name [os], such as `macos`.
TargetPlatform targetPlatform(String os) =>
    TargetPlatform.values.firstWhere((p) => p.name.toLowerCase() == os);

/// The keys the vectors write by name instead of by label.
final Map<LogicalKeyboardKey, String> _named = {
  LogicalKeyboardKey.enter: 'Enter',
  LogicalKeyboardKey.escape: 'Esc',
  LogicalKeyboardKey.space: 'Space',
  LogicalKeyboardKey.tab: 'Tab',
  LogicalKeyboardKey.backspace: 'Backspace',
  LogicalKeyboardKey.delete: 'Delete',
  LogicalKeyboardKey.arrowUp: 'Up',
  LogicalKeyboardKey.arrowDown: 'Down',
  LogicalKeyboardKey.arrowLeft: 'Left',
  LogicalKeyboardKey.arrowRight: 'Right',
  LogicalKeyboardKey.home: 'Home',
  LogicalKeyboardKey.end: 'End',
  LogicalKeyboardKey.pageUp: 'PageUp',
  LogicalKeyboardKey.pageDown: 'PageDown',
  LogicalKeyboardKey.numpadEnter: 'NumpadEnter',
  for (var i = 0; i < 12; i++)
    LogicalKeyboardKey(LogicalKeyboardKey.f1.keyId + i): 'F${i + 1}',
};

/// Returns the name the vectors give [key].
String keyName(LogicalKeyboardKey key) =>
    _named[key] ?? key.keyLabel.toUpperCase();

/// Returns the logical key the vectors name [name]: a key name of
/// [_named], or the label a key types, such as `?`; a character Flutter
/// has no named key for, such as `¨`, becomes the key of its code point.
LogicalKeyboardKey logicalKey(String name) =>
    _named.entries.where((e) => e.value == name).firstOrNull?.key ??
    LogicalKeyboardKey.knownLogicalKeys
        .where((k) => k.keyLabel == name)
        .firstOrNull ??
    LogicalKeyboardKey(name.runes.single);

/// Returns the physical key of the W3C key [code], such as `IntlRo`.
PhysicalKeyboardKey physicalKey(String code) => PhysicalKeyboardKey
    .knownPhysicalKeys
    .firstWhere((k) => k.debugName?.replaceAll(' ', '') == code);

/// Returns [chord] as the vectors write it.
Map<String, Object> chordJson(Oito2KeyChord chord) => {
  'key': keyName(chord.key),
  'primary': chord.primary,
  'control': chord.control,
  'shift': chord.shift,
  'alt': chord.alt,
  'meta': chord.meta,
};

/// Builds [child] in a box [width] wide on a page with the oito2 theme of
/// a touch platform when [touch] is true, or of Linux.
Widget sized(double width, Widget child, {bool touch = false}) => MaterialApp(
  key: UniqueKey(),
  theme: Oito2Theme.light(
    platform: Oito2Platform(
      targetPlatform: touch ? TargetPlatform.android : TargetPlatform.linux,
      isWeb: false,
    ),
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, height: 600, child: child),
    ),
  ),
);

/// Sets a test view large enough for every layout case.
void largeView(WidgetTester tester) {
  tester.view.physicalSize = const Size(2400, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The destinations of the navigation style cases.
final _items = [
  for (final label in ['One', 'Two', 'Three'])
    Oito2NavigationItem(icon: const Icon(Icons.circle), label: label),
];

void main() {
  // The tap target follows the theme's MaterialTapTargetSize, padded with
  // touch input and shrink-wrapped with a pointer.
  runWidgetSuite('layout/tap-target', (tester, i) async {
    const key = Key('control');
    await tester.pumpWidget(
      sized(
        200,
        Center(
          child: Builder(
            builder: (context) => RawMaterialButton(
              key: key,
              onPressed: () {},
              materialTapTargetSize: Theme.of(context).materialTapTargetSize,
              constraints: BoxConstraints.tight(
                Size(number(i['width']), number(i['height'])),
              ),
              padding: EdgeInsets.zero,
              child: const SizedBox.shrink(),
            ),
          ),
        ),
        touch: i['usesTouchInput']! as bool,
      ),
    );
    final size = tester.getSize(find.byKey(key));
    return {'width': size.width, 'height': size.height};
  });
  test('layout/tap-target: the touch minimum is the constant', () {
    expect(
      Oito2Sizes.minTouchTarget,
      Suite.load('layout/tap-target').constants['minTouchTarget'],
    );
  });

  runWidgetSuite('layout/navigation-style', (tester, i) async {
    largeView(tester);
    await tester.pumpWidget(
      sized(
        number(i['width']),
        Oito2NavigationPage(
          items: _items.sublist(0, i['destinations']! as int),
          pageBuilder: (_, _) => const SizedBox(),
          compactBreakpoint: (i['compactBreakpoint'] as num?)?.toDouble(),
          extendedBreakpoint: (i['extendedBreakpoint'] as num?)?.toDouble(),
          railStyle: switch (i['style']) {
            final String style => Oito2NavigationRailStyle.values.byName(style),
            _ => null,
          },
        ),
        touch: i['usesTouchInput']! as bool,
      ),
    );
    if (find.byType(NavigationBar).evaluate().isNotEmpty) return 'bottomBar';
    return tester
        .widget<Oito2NavigationRail>(find.byType(Oito2NavigationRail))
        .style
        .name;
  });

  runWidgetSuite('layout/master-detail', (tester, i) async {
    largeView(tester);
    await tester.pumpWidget(
      sized(
        number(i['width']),
        Oito2MasterDetailPage(
          length: 3,
          tileBuilder: (_, index, _, _) => Text('$index'),
          pageBuilder: (_, index) => Text('page $index'),
          breakpoint: (i['breakpoint'] as num?)?.toDouble(),
        ),
      ),
    );
    return find.byType(Oito2PanedView).evaluate().isNotEmpty
        ? 'wide'
        : 'narrow';
  });

  runWidgetSuite('layout/pane-size', (tester, i) async {
    largeView(tester);
    const paneKey = Key('pane');
    await tester.pumpWidget(
      sized(
        number(i['available']),
        Oito2PanedView(
          key: UniqueKey(),
          pane: const SizedBox.expand(key: paneKey),
          page: const SizedBox.expand(),
          initialPaneSize: number(i['size']),
          minPaneSize: number(i['minPaneSize']),
          minPageSize: number(i['minPageSize']),
        ),
      ),
    );
    return tester.getSize(find.byKey(paneKey)).width;
  });

  runSuite('shortcuts/parse', (i) {
    try {
      return [
        for (final chord in Oito2Shortcut.parse(i['text']! as String).chords)
          chordJson(chord),
      ];
    } on FormatException catch (e) {
      final name = RegExp('"(.*)"').firstMatch(e.message)!.group(1)!;
      return {
        'error': e.message.startsWith('Unknown key')
            ? 'unknownKey'
            : 'unknownModifier',
        'name': name,
      };
    }
  });
  runSuite('shortcuts/match', (i) {
    final shortcut = Oito2Shortcut.parse(i['shortcut']! as String);
    final other = Oito2Shortcut.parse(i['other']! as String);
    final platform = targetPlatform(i['os']! as String);
    return {
      'matches': shortcut.matches(other, platform),
      'startsWith': shortcut.startsWith(other, platform),
    };
  });
  runSuite(
    'shortcuts/label',
    (i) =>
        Oito2Shortcut.parse(i['shortcut']! as String)
            .label(targetPlatform(i['os']! as String)),
  );
  runWidgetSuite('shortcuts/event-key', (tester, i) async {
    const shiftDown = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.shiftLeft,
      logicalKey: LogicalKeyboardKey.shiftLeft,
      timeStamp: Duration.zero,
    );
    const shiftUp = KeyUpEvent(
      physicalKey: PhysicalKeyboardKey.shiftLeft,
      logicalKey: LogicalKeyboardKey.shiftLeft,
      timeStamp: Duration.zero,
    );
    final shift = i['shift']! as bool;
    final keyboard = HardwareKeyboard.instance;
    if (shift) keyboard.handleKeyEvent(shiftDown);
    try {
      final chord = Oito2KeyChord.fromEvent(
        KeyDownEvent(
          physicalKey: physicalKey(i['code']! as String),
          logicalKey: logicalKey(i['key']! as String),
          timeStamp: Duration.zero,
        ),
      );
      expect(chord.shift, shift);
      return keyName(chord.key);
    } finally {
      if (shift) keyboard.handleKeyEvent(shiftUp);
    }
  });
  runWidgetSuite('shortcuts/dispatch', (tester, i) async {
    final platform = targetPlatform(i['os']! as String);
    final ran = <String>[];
    Widget child = i['textField']! as bool
        ? const TextField(autofocus: true)
        : Focus(autofocus: true, child: const SizedBox.expand());
    // Whether a scope of the case declares clashing shortcuts on purpose.
    var expectsClash = false;
    for (final scope in (i['scopes']! as List).cast<List<Object?>>()) {
      final commands = [
        for (final entry in scope.cast<Map<String, Object?>>())
          Oito2Command(
            id: entry['command']! as String,
            label: entry['command']! as String,
            shortcut: Oito2Shortcut.parse(
              (entry['shortcuts']! as List).first! as String,
            ),
            alternateShortcuts: [
              for (final text in (entry['shortcuts']! as List).skip(1))
                Oito2Shortcut.parse(text! as String),
            ],
            onInvoke: () => ran.add(entry['command']! as String),
          ),
      ];
      if (Oito2Commands.conflicts(commands, platform: platform).isNotEmpty) {
        expectsClash = true;
      }
      child = Oito2Commands(commands: commands, child: child);
    }
    // Clashing shortcuts are reported in debug builds; some cases declare
    // them on purpose to check which command wins, and only those may
    // report a clash.
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      final clash = details.exceptionAsString().contains('clash');
      if (!(expectsClash && clash)) onError?.call(details);
    };
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Material(child: child),
        ),
      );
      await tester.pump();
      final held = <LogicalKeyboardKey>{};
      LogicalKeyboardKey? down;
      Future<void> hold(LogicalKeyboardKey key, bool wanted) async {
        if (wanted && held.add(key)) await tester.sendKeyDownEvent(key);
        if (!wanted && held.remove(key)) await tester.sendKeyUpEvent(key);
      }

      for (final press
          in (i['presses']! as List).cast<Map<String, Object?>>()) {
        final chord = Oito2Shortcut.parse(press['chord']! as String)
            .chords
            .single;
        final repeat = press['repeat'] == true;
        if (down != null && !(repeat && down == chord.key)) {
          await tester.sendKeyUpEvent(down);
          down = null;
        }
        await hold(LogicalKeyboardKey.controlLeft, chord.control);
        await hold(LogicalKeyboardKey.altLeft, chord.alt);
        await hold(LogicalKeyboardKey.shiftLeft, chord.shift);
        await hold(LogicalKeyboardKey.metaLeft, chord.meta);
        if (repeat && down == chord.key) {
          await tester.sendKeyRepeatEvent(chord.key);
        } else {
          await tester.sendKeyDownEvent(chord.key);
          down = chord.key;
        }
      }
      if (down != null) await tester.sendKeyUpEvent(down);
      for (final key in [...held]) {
        await hold(key, false);
      }
    } finally {
      FlutterError.onError = onError;
    }
    return ran;
  });
}
