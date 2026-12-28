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

// Runs the color, platform and window suites.

import 'dart:ui' show Brightness, Color;

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:oito2_ui/oito2_ui.dart';
import 'package:oito2_ui_settings/oito2_ui_settings.dart';
// The portal sources read a live bus; only the way they map its values is
// used here.
// ignore: implementation_imports
import 'package:oito2_ui_settings/src/io_sources.dart';

import 'support.dart';

/// Returns the platform the vectors name [os] and [isWeb].
Oito2Platform platformOf(Map<String, Object?> input) => Oito2Platform(
  targetPlatform: targetPlatform(input['os']! as String),
  isWeb: input['isWeb']! as bool,
);

/// Returns the [TargetPlatform] the vectors name [os], such as `macos`.
TargetPlatform targetPlatform(String os) =>
    TargetPlatform.values.firstWhere((p) => p.name.toLowerCase() == os);

/// Returns the desktop environment named [name], or null.
Oito2DesktopEnvironment? desktop(Object? name) =>
    name == null ? null : Oito2DesktopEnvironment.values.byName(name as String);

/// Returns [layout] as the vectors write it.
Map<String, Object> layout(Oito2WindowButtonLayout layout) => {
  'leading': [for (final b in layout.leading) b.name],
  'trailing': [for (final b in layout.trailing) b.name],
};

/// Returns [s] as the vectors write it.
Map<String, Object?> settings(Oito2SystemSettings s) => {
  'desktopEnvironment': s.desktopEnvironment?.name,
  'windowControlStyle': s.windowControlStyle.name,
  'windowButtonLayout': layout(s.windowButtonLayout),
  'accentColor': s.accentColor == null ? null : hex(s.accentColor!),
  'colorScheme': s.colorScheme?.name,
  'highContrast': s.highContrast,
  'reduceMotion': s.reduceMotion,
  'textScaleFactor': s.textScaleFactor,
  'cursorSize': s.cursorSize,
  'roundness': s.roundness?.name,
  'density': s.density?.name,
};

/// The parts of a source that never changes and holds nothing.
mixin _Still {
  /// Never emits.
  Stream<void> changes([String? target]) => const Stream.empty();

  /// Holds nothing to release.
  Future<void> close() async {}
}

/// The GSettings values of a case, by `schema/key`.
class _GSettings with _Still implements Oito2GSettingsSource {
  _GSettings(this.values);

  final Map<String, Object?> values;

  @override
  Future<Object?> read(String schema, String key) async =>
      values['$schema/$key'];
}

/// The configuration files of a case, by relative path.
class _Files with _Still implements Oito2ConfigFileSource {
  _Files(this.files);

  final Map<String, Object?> files;

  @override
  Future<String?> read(String relativePath) async =>
      files[relativePath] as String?;
}

/// The accent color of a case.
class _Accent with _Still implements Oito2AccentSource {
  _Accent(this.value);

  final Color? value;

  @override
  Future<Color?> read() async => value;
}

/// The portal's color scheme of a case.
class _ColorScheme with _Still implements Oito2ColorSchemeSource {
  _ColorScheme(this.value);

  final Brightness? value;

  @override
  Future<Brightness?> read() async => value;
}

/// The portal's reduced motion preference of a case.
class _ReducedMotion with _Still implements Oito2ReducedMotionSource {
  _ReducedMotion(this.value);

  final bool? value;

  @override
  Future<bool?> read() async => value;
}

/// Reads the settings of a `platform/system-settings` case.
Future<Oito2SystemSettings> readSettings(Map<String, Object?> i) {
  Map<String, Object?> map(String key) => i[key]! as Map<String, Object?>;
  final platform = platformOf(i);
  final portal = map('portal');
  final reported = map('platform');
  final accent = portal['accent-color'] as List?;
  final scheme = portal['color-scheme'] as int?;
  final motion = portal['reduced-motion'] as int?;
  final reportedAccent = reported['accentColor'] as String?;
  final reportedScheme = reported['colorScheme'] as String?;
  return Oito2SystemSettingsReader(
    platform: platform,
    environment: map('environment').cast<String, String>(),
    gsettings: _GSettings(map('gsettings')),
    configFiles: _Files(map('files')),
    accent: _Accent(reportedAccent == null ? null : color(reportedAccent)),
    portalAccent: _Accent(
      accent == null
          ? null
          : Oito2PortalAccentSource.colorOf(
              DBusStruct([for (final c in accent) DBusDouble(number(c))]),
            ),
    ),
    colorScheme: _ColorScheme(
      scheme == null
          ? null
          : Oito2PortalColorSchemeSource.brightnessOf(DBusUint32(scheme)),
    ),
    reducedMotion: _ReducedMotion(
      motion == null
          ? null
          : Oito2PortalReducedMotionSource.reducedMotionOf(DBusUint32(motion)),
    ),
    platformHighContrast: () => reported['highContrast'] as bool? ?? false,
    platformBrightness: () => reportedScheme == null
        ? null
        : Brightness.values.byName(reportedScheme),
    // The platform reader reports true, or false where the embedder knows
    // the preference and null where it doesn't.
    platformReduceMotion: () => reported['reduceMotion'] == true
        ? true
        : platform.isDesktopNative
        ? null
        : false,
    platformTextScaleFactor: () =>
        (reported['textScaleFactor'] as num?)?.toDouble(),
  ).read();
}

void main() {
  runSuite(
    'color/contrast-ratio',
    (i) =>
        Oito2Contrast.ratio(color(i['a']! as String), color(i['b']! as String)),
  );
  runSuite(
    'color/foreground-for',
    (i) => hex(Oito2Contrast.foregroundFor(color(i['background']! as String))),
  );
  runSuite(
    'color/contrast-ensure',
    (i) => hex(
      Oito2Contrast.ensure(color(i['color']! as String), [
        for (final b in i['backgrounds']! as List) color(b as String),
      ], (i['target']! as num).toDouble()),
    ),
  );

  runSuite(
    'platform/desktop-environment',
    (i) => Oito2DesktopEnvironment.detect(
      xdgCurrentDesktop: i['xdgCurrentDesktop'] as String?,
      desktopSession: i['desktopSession'] as String?,
    ).name,
  );
  runSuite('platform/platform-flags', (i) {
    final p = platformOf(i);
    return {
      'isDesktopNative': p.isDesktopNative,
      'isTouch': p.isTouch,
      'isWebTouch': p.isWebTouch,
      'usesTouchInput': p.usesTouchInput,
      'isLinux': p.isLinux,
      'isWindows': p.isWindows,
      'isMacOS': p.isMacOS,
      'isAndroid': p.isAndroid,
      'isIOS': p.isIOS,
    };
  });
  runSuite('platform/system-settings-fallback', (i) {
    final s = Oito2SystemSettings.fallback(
      platformOf(i),
      desktopEnvironment: desktop(i['desktopEnvironment']),
    );
    return settings(s);
  });

  runSuiteAsync(
    'platform/system-settings',
    (i) async => settings(await readSettings(i)),
  );

  runSuite('color/format-hex', (i) {
    double channel(String name) => (i[name]! as num).toDouble();
    return oito2ColorToHex(
      Color.from(
        alpha: channel('alpha'),
        red: channel('red'),
        green: channel('green'),
        blue: channel('blue'),
      ),
      withAlpha: i['withAlpha']! as bool,
    );
  });
  runSuite('color/parse-hex', (i) {
    final parsed = oito2ColorFromHex(i['text']! as String);
    return parsed == null ? null : hex(parsed);
  });

  runSuite(
    'window/button-layout-gnome',
    (i) => layout(Oito2WindowButtonLayout.parseGnome(i['value']! as String)),
  );
  runSuite(
    'window/button-layout-kde',
    (i) => layout(
      Oito2WindowButtonLayout.parseKde(
        buttonsOnLeft: i['buttonsOnLeft']! as String,
        buttonsOnRight: i['buttonsOnRight']! as String,
      ),
    ),
  );
  runSuite(
    'window/button-layout-xfwm',
    (i) => layout(Oito2WindowButtonLayout.parseXfwm(i['value']! as String)),
  );
  runSuite(
    'window/button-layout-default',
    (i) => layout(
      Oito2WindowButtonLayout.defaultFor(
        Oito2WindowControlStyle.values.byName(i['style']! as String),
      ),
    ),
  );
  runSuite(
    'window/control-style',
    (i) => Oito2WindowControlStyle.resolve(
      platformOf(i),
      desktopEnvironment: desktop(i['desktopEnvironment']),
    ).name,
  );
}
