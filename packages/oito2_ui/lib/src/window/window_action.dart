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

import 'package:flutter/foundation.dart';

/// Runs the native window [action] without waiting for it and reports an
/// error it throws, such as a window that is no longer available, as a
/// Flutter error that happened while doing [activity], instead of an
/// unhandled one.
void runWindowAction(Future<void> Function() action, String activity) {
  unawaited(
    action().catchError((Object error, StackTrace stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'oito2_ui',
          context: ErrorDescription('while $activity'),
        ),
      );
    }),
  );
}
