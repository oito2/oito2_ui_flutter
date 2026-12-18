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

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:oito2_ui/oito2_ui.dart';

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
    return {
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
