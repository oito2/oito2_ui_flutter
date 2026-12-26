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

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:oito2_ui_tokens/oito2_ui_tokens.dart' show Oito2PasswordLists;

import '../l10n/oito2_localizations.dart';

/// A suggestion that makes a password stronger, given by
/// [Oito2PasswordStrength.hints].
enum Oito2PasswordHint {
  /// The password is one of the most common passwords or contains one.
  avoidCommon,

  /// The password contains the user's name, email or another given input.
  avoidPersonalInfo,

  /// The password is a common English or Portuguese word or contains one.
  avoidWords,

  /// The password contains a year or a date.
  avoidDates,

  /// The password contains a run such as "abcd", "4321" or "qwerty".
  avoidSequences,

  /// The password repeats a character or a group, such as "aaaa" or
  /// "abab".
  avoidRepeats,

  /// The password is short.
  addLength,

  /// The password uses only one or two kinds of characters.
  mixCharacters;

  /// Returns the localized suggestion from [strings], such as "Add more
  /// characters".
  String labelIn(Oito2Localizations strings) => switch (this) {
    avoidCommon => strings.passwordAvoidCommon,
    avoidPersonalInfo => strings.passwordAvoidPersonalInfo,
    avoidWords => strings.passwordAvoidWords,
    avoidDates => strings.passwordAvoidDates,
    avoidSequences => strings.passwordAvoidSequences,
    avoidRepeats => strings.passwordAvoidRepeats,
    addLength => strings.passwordAddLength,
    mixCharacters => strings.passwordMixCharacters,
  };
}

/// How hard a password is to guess: a [level] from 0 (very weak) to 4
/// (strong) and the [hints] that would make it stronger, most useful
/// first.
///
/// [estimate] rates a password on the device, without sending it
/// anywhere. A field can take another estimator, such as a port of
/// zxcvbn, that returns this value.
@immutable
class Oito2PasswordStrength {
  /// Creates a strength of [level], from 0 to 4, with [hints].
  const Oito2PasswordStrength(this.level, {this.hints = const []})
    : assert(level >= 0 && level <= 4);

  /// The rating: 0 very weak, 1 weak, 2 fair, 3 good and 4 strong.
  final int level;

  /// The suggestions that would make the password stronger, most useful
  /// first; empty for a strong password.
  final List<Oito2PasswordHint> hints;

  /// Returns the localized name of [level] from [strings], such as
  /// "Weak".
  String labelIn(Oito2Localizations strings) => switch (level) {
    0 => strings.passwordVeryWeak,
    1 => strings.passwordWeak,
    2 => strings.passwordFair,
    3 => strings.passwordGood,
    _ => strings.passwordStrong,
  };

  /// The number of characters [estimate] rates; the ones after them add
  /// nothing.
  static const int maxEstimatedLength = 128;

  /// Rates [password] on the device with a heuristic.
  ///
  /// The rating adds up the bits an attacker would need for each part of
  /// the password: characters drawn from the kinds the password uses
  /// (lowercase, uppercase, digits, symbols and others) cost the most,
  /// while parts an attacker tries first cost little: one of about five
  /// hundred very common passwords, one of about thirteen hundred common
  /// English and Portuguese words, a word of [userInputs] such as the
  /// user's name or the parts of an email, a year or a date, an
  /// alphabetical, numeric or keyboard run, and repeated characters or
  /// groups. Words are also found with accents removed and with
  /// look-alike digits and symbols read as letters ("0" as "o", "1" as
  /// "i" or "l", "3" as "e", "4" and "@" as "a", "5" and "$" as "s", "7"
  /// as "t", "8" as "b", "!" as "i" and "|" as "l"), whatever their case.
  ///
  /// A password that is a common password with at most six non-letter
  /// characters before and after it in total, such as "Senha@2024", is
  /// level 0, and a
  /// common word with such affixes, such as "Montanha@77", is at most
  /// level 1. A password with a year or a date anywhere, not next to
  /// another digit, such as "nascido em 1990", is at most level 2. Below
  /// 8 characters the level is at most 1. The hints of every part found
  /// add up, also for a common password, except the advice to mix kinds
  /// of characters, which doesn't help a common password.
  ///
  /// This is a quick estimate, not a guarantee: a field can take a
  /// stronger estimator, such as a port of zxcvbn, that returns this
  /// value.
  ///
  /// Each character counts once, also one outside the Basic Multilingual
  /// Plane, such as an emoji. Only the first [maxEstimatedLength]
  /// characters are rated, so a longer password gets the level of its
  /// first ones; the length and the kinds of characters behind the hints
  /// are those of the whole password.
  ///
  /// Returns level 0 without hints for an empty password.
  static Oito2PasswordStrength estimate(
    String password, {
    Iterable<String> userInputs = const [],
  }) {
    if (password.isEmpty) return const Oito2PasswordStrength(0);
    final all = password.runes.map(String.fromCharCode).toList();
    final chars = all.length > maxEstimatedLength
        ? all.sublist(0, maxEstimatedLength)
        : all;
    final lower = chars.map(_lowerChar).toList();
    final readings = _readings(lower);
    final hints = <Oito2PasswordHint>{};

    final core = _coreKind(readings);
    // One UTF-16 code unit for each character, so the offsets of the
    // regular expressions and of `plain` match the indexes of `chars`.
    final plain = [for (final c in lower) c.length == 1 ? c : '\u{FFFD}']
        .join();
    final alphabet = _alphabetSize(chars);
    final perChar = math.log(alphabet) / math.ln2;
    final matches = <_Match>[
      ..._words(chars, readings, userInputs),
      ..._dates(plain),
      ..._runs(lower),
      ..._keyboardRuns(plain),
      ..._repeats(lower, perChar),
    ];

    // Takes the longest matches first, without overlaps; matches of the
    // same length keep the order in which they were found.
    final order = List<int>.generate(matches.length, (i) => i)
      ..sort((i, j) {
        final a = matches[i];
        final b = matches[j];
        final byLength = (b.end - b.start).compareTo(a.end - a.start);
        return byLength != 0 ? byLength : i.compareTo(j);
      });
    final ranked = [for (final i in order) matches[i]];
    final covered = List<bool>.filled(chars.length, false);
    var bits = 0.0;
    for (final match in ranked) {
      if (Iterable<int>.generate(
        match.end - match.start,
        (i) => match.start + i,
      ).any((i) => covered[i])) {
        continue;
      }
      for (var i = match.start; i < match.end; i++) {
        covered[i] = true;
      }
      bits += match.bits;
      hints.add(match.hint);
    }
    bits += covered.where((c) => !c).length * perChar;

    if (core == Oito2PasswordHint.avoidCommon) {
      hints.add(Oito2PasswordHint.avoidCommon);
      if (all.length < 12) hints.add(Oito2PasswordHint.addLength);
      final ordered = Oito2PasswordHint.values.where(hints.contains).toList();
      return Oito2PasswordStrength(0, hints: List.unmodifiable(ordered));
    }

    // A total no more than 10^-9 below a limit reaches it, since log2 may
    // differ in its last bit from one platform to another.
    var level = switch (bits + 1e-9) {
      < 28 => 0,
      < 36 => 1,
      < 50 => 2,
      < 64 => 3,
      _ => 4,
    };
    if (all.length < 8) level = math.min(level, 1);
    if (hints.contains(Oito2PasswordHint.avoidDates)) {
      level = math.min(level, 2);
    }
    if (core == Oito2PasswordHint.avoidWords) {
      level = math.min(level, 1);
      hints.add(Oito2PasswordHint.avoidWords);
    }
    if (level == 4) return const Oito2PasswordStrength(4);
    if (all.length < 12) hints.add(Oito2PasswordHint.addLength);
    if (_kinds(all) < 3) hints.add(Oito2PasswordHint.mixCharacters);
    final ordered = Oito2PasswordHint.values.where(hints.contains).toList();
    return Oito2PasswordStrength(level, hints: List.unmodifiable(ordered));
  }

  @override
  bool operator ==(Object other) =>
      other is Oito2PasswordStrength &&
      other.level == level &&
      listEquals(other.hints, hints);

  @override
  int get hashCode => Object.hash(level, Object.hashAll(hints));

  @override
  String toString() => 'Oito2PasswordStrength($level, $hints)';
}

/// A part of a password that an attacker tries early, from [start] to
/// [end] in characters, worth [bits] and reported with [hint].
typedef _Match = ({int start, int end, double bits, Oito2PasswordHint hint});

/// Look-alike digits and symbols and the letters they stand for; "1"
/// reads as "i" here and as "l" in a second reading.
const _leet = {
  '0': 'o',
  '1': 'i',
  '3': 'e',
  '4': 'a',
  '5': 's',
  '7': 't',
  '8': 'b',
  '@': 'a',
  r'$': 's',
  '!': 'i',
  '|': 'l',
};

/// Accented lowercase letters and the plain letters they fold to.
const _accents = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// The most digits and symbols a common password or word may have
/// before and after it and still count as that password or word.
const _maxAffix = 6;

/// The longest part of a password looked up in the word lists.
const _maxWordLength = 24;

/// The very common passwords of the OITO2 UI password lists.
const Set<String> _common = Oito2PasswordLists.commonPasswords;

/// The common words of the OITO2 UI password lists.
const Set<String> _dictionary = Oito2PasswordLists.commonWords;

/// Returns the ways to read the lowercase characters of [lower]: with
/// accents folded, then also with look-alike digits and symbols read as
/// letters, once with "1" as "i" and once as "l". Every reading has one
/// entry for each character of [lower].
List<List<String>> _readings(List<String> lower) {
  final folded = [for (final c in lower) _accents[c] ?? c];
  final asI = [for (final c in folded) _leet[c] ?? c];
  final asL = [for (final c in folded) c == '1' ? 'l' : _leet[c] ?? c];
  return [
    folded,
    if (!listEquals(asI, folded)) asI,
    if (!listEquals(asL, asI)) asL,
  ];
}

/// Returns whether [c] is a letter from "a" to "z".
bool _isLetter(String c) {
  final code = c.codeUnitAt(0);
  return code >= 0x61 && code <= 0x7a;
}

/// Returns [Oito2PasswordHint.avoidCommon] when one of [readings] is a
/// common password, and [Oito2PasswordHint.avoidWords] when one is a
/// common word, either alone or between at most [_maxAffix] digits and
/// symbols; otherwise returns null.
///
/// The affixes are cut where the first and last letters of each reading
/// are, so "P@ssw0rd!" and "4dmin" read as "password" and "admin".
Oito2PasswordHint? _coreKind(List<List<String>> readings) {
  final length = readings.first.length;
  final starts = <int>{0};
  final ends = <int>{length};
  for (final reading in readings) {
    final first = reading.indexWhere(_isLetter);
    if (first < 0) continue;
    starts.add(first);
    ends.add(reading.lastIndexWhere(_isLetter) + 1);
  }
  Oito2PasswordHint? kind;
  for (final start in starts) {
    for (final end in ends) {
      if (end - start < 3 || start + length - end > _maxAffix) continue;
      for (final reading in readings) {
        final core = reading.sublist(start, end).join();
        if (_common.contains(core)) return Oito2PasswordHint.avoidCommon;
        if (end - start >= 4 && _dictionary.contains(core)) {
          kind = Oito2PasswordHint.avoidWords;
        }
      }
    }
  }
  return kind;
}

/// The keyboard rows a password run may follow, in both directions.
const _keyboardRows = [
  'qwertyuiop',
  'asdfghjkl',
  'zxcvbnm',
  '1234567890',
  'qazwsxedcrfvtgbyhnujmikolp',
];

/// Returns how many kinds of characters [chars] holds: lowercase,
/// uppercase, digits, ASCII symbols and others.
int _kinds(List<String> chars) {
  final kinds = <int>{};
  for (final c in chars) {
    kinds.add(_kindOf(c));
  }
  return kinds.length;
}

/// Returns the kind of [c]: 0 lowercase, 1 uppercase, 2 digit, 3 ASCII
/// symbol or space, 4 any other character.
int _kindOf(String c) {
  final code = c.codeUnitAt(0);
  if (code >= 0x61 && code <= 0x7a) return 0;
  if (code >= 0x41 && code <= 0x5a) return 1;
  if (code >= 0x30 && code <= 0x39) return 2;
  if (code >= 0x20 && code < 0x7f) return 3;
  return 4;
}

/// Returns the number of characters an attacker would try for each
/// position of a password made of [chars].
int _alphabetSize(List<String> chars) {
  const sizes = [26, 26, 10, 33, 100];
  final kinds = {for (final c in chars) _kindOf(c)};
  return kinds.fold(0, (sum, kind) => sum + sizes[kind]);
}

/// Returns [word] with each character mapped through [_accents], so
/// `josé` becomes `jose`.
String _fold(String word) => word.runes.map((r) {
  final c = String.fromCharCode(r);
  return _accents[c] ?? c;
}).join();

/// Finds the parts of [readings] that are words an attacker tries
/// early: the words of [userInputs], split at spaces, dots, at signs and
/// other separators, without accents and three characters or longer,
/// the common passwords and the common words, both four characters or
/// longer.
///
/// A match costs a few bits more when its [chars] use uppercase letters
/// or when it was found only with look-alike characters read as letters.
List<_Match> _words(
  List<String> chars,
  List<List<String>> readings,
  Iterable<String> userInputs,
) {
  final user = {
    for (final input in userInputs)
      for (final word
          in input.runes
              .map((rune) => _lowerChar(String.fromCharCode(rune)))
              .join()
              .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
        if (_fold(word) case final folded when folded.length >= 3) folded,
  };
  final matches = <_Match>[];
  for (var r = 0; r < readings.length; r++) {
    final reading = readings[r];
    for (var start = 0; start < reading.length; start++) {
      final last = math.min(reading.length, start + _maxWordLength);
      for (var end = start + 3; end <= last; end++) {
        final part = reading.sublist(start, end).join();
        final (double, Oito2PasswordHint)? found = switch (part) {
          _ when user.contains(part) => (
            4,
            Oito2PasswordHint.avoidPersonalInfo,
          ),
          _ when end - start < 4 => null,
          _ when _common.contains(part) => (8, Oito2PasswordHint.avoidCommon),
          _ when _dictionary.contains(part) => (
            11,
            Oito2PasswordHint.avoidWords,
          ),
          _ => null,
        };
        if (found == null) continue;
        final span = chars.sublist(start, end);
        final upper = span.any((c) => c != c.toLowerCase()) ? 1 : 0;
        final leet = r > 0 ? 1 : 0;
        matches.add((
          start: start,
          end: end,
          bits: found.$1 + upper + leet,
          hint: found.$2,
        ));
      }
    }
  }
  return matches;
}

/// Finds dates, such as "14/03/1990", "1990-03-14", "14031990" or
/// "19900314", and years from 1900 to 2099 inside [plain], anywhere but
/// next to another digit.
List<_Match> _dates(String plain) => [
  for (final m in RegExp(
    r'(?<!\d)(?:\d{1,2}[-/.]\d{1,2}[-/.](?:\d{4}|\d{2})|(?:19|20)\d{2}[-/.]\d{1,2}[-/.]\d{1,2}|(?:19|20)\d{2}[01]\d[0-3]\d|[0-3]\d[01]\d(?:19|20)\d{2})(?!\d)',
  ).allMatches(plain))
    (start: m.start, end: m.end, bits: 15, hint: Oito2PasswordHint.avoidDates),
  for (final m in RegExp(r'(?<!\d)(?:19|20)\d{2}(?!\d)').allMatches(plain))
    (start: m.start, end: m.end, bits: 7, hint: Oito2PasswordHint.avoidDates),
];

/// Finds runs of three or more characters whose codes rise or fall by
/// one at each step, such as "abcd" or "4321".
List<_Match> _runs(List<String> lower) {
  final matches = <_Match>[];
  var start = 0;
  while (start < lower.length - 2) {
    final step = lower[start + 1].codeUnitAt(0) - lower[start].codeUnitAt(0);
    var end = start + 1;
    if (step == 1 || step == -1) {
      while (end < lower.length &&
          lower[end].codeUnitAt(0) - lower[end - 1].codeUnitAt(0) == step) {
        end++;
      }
    }
    if (end - start >= 3) {
      matches.add((
        start: start,
        end: end,
        bits: 5 + math.log(end - start) / math.ln2,
        hint: Oito2PasswordHint.avoidSequences,
      ));
      start = end;
    } else {
      start++;
    }
  }
  return matches;
}

/// Finds runs of three or more neighboring keys of a keyboard row, in
/// either direction, inside [plain].
List<_Match> _keyboardRuns(String plain) {
  final matches = <_Match>[];
  for (final row in _keyboardRows) {
    for (final line in [row, row.split('').reversed.join()]) {
      var i = 0;
      while (i < plain.length - 2) {
        var length = 0;
        final at = line.indexOf(plain[i]);
        if (at >= 0) {
          while (i + length < plain.length &&
              at + length < line.length &&
              plain[i + length] == line[at + length]) {
            length++;
          }
        }
        if (length >= 3) {
          matches.add((
            start: i,
            end: i + length,
            bits: 6 + math.log(length) / math.ln2,
            hint: Oito2PasswordHint.avoidSequences,
          ));
          i += length;
        } else {
          i++;
        }
      }
    }
  }
  return matches;
}

/// Finds a character repeated three or more times in a row, and a group
/// of characters repeated right after itself, such as "abcabc"; each
/// repetition costs little more than the first copy at [perChar] bits a
/// character.
List<_Match> _repeats(List<String> lower, double perChar) {
  final matches = <_Match>[];
  var i = 0;
  while (i < lower.length) {
    var end = i + 1;
    while (end < lower.length && lower[end] == lower[i]) {
      end++;
    }
    if (end - i >= 3) {
      matches.add((
        start: i,
        end: end,
        bits: perChar + math.log(end - i) / math.ln2,
        hint: Oito2PasswordHint.avoidRepeats,
      ));
    }
    i = end;
  }
  for (var size = 2; size <= lower.length ~/ 2; size++) {
    // same[i] counts the positions from i on whose character equals the
    // one size further, so each group comparison takes constant time.
    final same = List<int>.filled(lower.length - size + 1, 0);
    for (var i = lower.length - size - 1; i >= 0; i--) {
      same[i] = lower[i] == lower[i + size] ? same[i + 1] + 1 : 0;
    }
    for (var start = 0; start + size * 2 <= lower.length; start++) {
      var end = start + size;
      while (end + size <= lower.length && same[end - size] >= size) {
        end += size;
      }
      if (end - start >= size * 2) {
        matches.add((
          start: start,
          end: end,
          bits: size * perChar + math.log((end - start) ~/ size) / math.ln2,
          hint: Oito2PasswordHint.avoidRepeats,
        ));
      }
    }
  }
  return matches;
}

/// Returns the simple lowercase mapping of the character [c]: one
/// character for one, without context, the same on every platform, so
/// `İ` reads as `i` and a final `Σ` as `σ`; a character whose lowercase
/// is longer stays as it is.
String _lowerChar(String c) {
  if (c == '\u0130') return 'i';
  final lower = c.toLowerCase();
  return lower.runes.length == 1 ? lower : c;
}
