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
import 'package:flutter/widgets.dart';
import 'package:oito2_ui_tokens/oito2_ui_tokens.dart';

export 'package:oito2_ui_tokens/oito2_ui_tokens.dart'
    show Oito2Strings, Oito2StringsEn, Oito2StringsPtBr, Oito2TimeUnit;

/// Strings of the oito2_ui widgets that `MaterialLocalizations` doesn't
/// cover, such as window controls, pane and sheet handles, relative
/// times, the command palette, form fields, pickers and file uploads.
///
/// The texts come from the OITO2 UI text catalog, [Oito2Strings] of the
/// `oito2_ui_tokens` package; this class adds the Flutter delegate and
/// lookup. Register [delegate] in the app's `localizationsDelegates`.
/// Without it, [of] falls back to English. A label passed explicitly to a
/// widget always wins over these strings.
abstract class Oito2Localizations implements Oito2Strings {
  /// Creates localizations for [localeName].
  const Oito2Localizations(this.localeName);

  /// The locale these strings are written for, such as `en` or `pt_BR`.
  @override
  final String localeName;

  /// The delegate that loads [Oito2Localizations] for the app's locale.
  static const LocalizationsDelegate<Oito2Localizations> delegate =
      _Oito2LocalizationsDelegate();

  /// The locales with translated strings: English and Brazilian
  /// Portuguese.
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('pt', 'BR'),
  ];

  /// Returns the strings of the closest [Localizations], or null when
  /// [delegate] isn't registered.
  static Oito2Localizations? maybeOf(BuildContext context) =>
      Localizations.of<Oito2Localizations>(context, Oito2Localizations);

  /// Returns the strings of the closest [Localizations], or the English
  /// strings when [delegate] isn't registered.
  static Oito2Localizations of(BuildContext context) =>
      maybeOf(context) ?? const Oito2LocalizationsEn();

  /// Returns the strings for [locale]: Portuguese for any `pt` locale,
  /// English otherwise.
  static Oito2Localizations forLocale(Locale locale) =>
      switch (locale.languageCode) {
        'pt' => const Oito2LocalizationsPtBr(),
        _ => const Oito2LocalizationsEn(),
      };
}

/// [Oito2Localizations] that return the texts of an [Oito2Strings] of the
/// text catalog.
abstract class _Oito2CatalogLocalizations extends Oito2Localizations {
  /// Creates localizations for [localeName] with the texts of [_strings].
  const _Oito2CatalogLocalizations(super.localeName, this._strings);

  /// The catalog texts these localizations return.
  final Oito2Strings _strings;

  @override
  String get minimizeWindow => _strings.minimizeWindow;

  @override
  String get maximizeWindow => _strings.maximizeWindow;

  @override
  String get restoreWindow => _strings.restoreWindow;

  @override
  String get closeWindow => _strings.closeWindow;

  @override
  String get resizePane => _strings.resizePane;

  @override
  String get moreOptions => _strings.moreOptions;

  @override
  String get scrollBack => _strings.scrollBack;

  @override
  String get scrollForward => _strings.scrollForward;

  @override
  String pageOf(int page, int count) => _strings.pageOf(page, count);

  @override
  String partOf(int part, int count) => _strings.partOf(part, count);

  @override
  String get justNow => _strings.justNow;

  @override
  String timeAgo(int count, Oito2TimeUnit unit) =>
      _strings.timeAgo(count, unit);

  @override
  String timeFromNow(int count, Oito2TimeUnit unit) =>
      _strings.timeFromNow(count, unit);

  @override
  String get commandPaletteHint => _strings.commandPaletteHint;

  @override
  String get noCommandsFound => _strings.noCommandsFound;

  @override
  String get pressShortcut => _strings.pressShortcut;

  @override
  String get noShortcut => _strings.noShortcut;

  @override
  String get clearShortcut => _strings.clearShortcut;

  @override
  String get keyboardShortcuts => _strings.keyboardShortcuts;

  @override
  String get searchShortcutsHint => _strings.searchShortcutsHint;

  @override
  String get noShortcutsFound => _strings.noShortcutsFound;

  @override
  String get generalShortcuts => _strings.generalShortcuts;

  @override
  String shortcutEntry(String label, List<String> shortcuts) =>
      _strings.shortcutEntry(label, shortcuts);

  @override
  String get shortcutListSeparator => _strings.shortcutListSeparator;

  @override
  String get noResults => _strings.noResults;

  @override
  String resultCount(int count) => _strings.resultCount(count);

  @override
  String get close => _strings.close;

  @override
  String get dismiss => _strings.dismiss;

  @override
  String get notifications => _strings.notifications;

  @override
  String get resizeSheet => _strings.resizeSheet;

  @override
  String get tourBack => _strings.tourBack;

  @override
  String get tourNext => _strings.tourNext;

  @override
  String get tourDone => _strings.tourDone;

  @override
  String get tourSkip => _strings.tourSkip;

  @override
  String tourProgress(int step, int total) =>
      _strings.tourProgress(step, total);

  @override
  String get showPassword => _strings.showPassword;

  @override
  String get hidePassword => _strings.hidePassword;

  @override
  String get capsLockOn => _strings.capsLockOn;

  @override
  String get increase => _strings.increase;

  @override
  String get decrease => _strings.decrease;

  @override
  String codeEntry(int length) => _strings.codeEntry(length);

  @override
  String ratingValue(String value, int max) => _strings.ratingValue(value, max);

  @override
  String removeItem(String label) => _strings.removeItem(label);

  @override
  String get editText => _strings.editText;

  @override
  String get hue => _strings.hue;

  @override
  String get saturation => _strings.saturation;

  @override
  String get brightness => _strings.brightness;

  @override
  String get lightness => _strings.lightness;

  @override
  String get opacity => _strings.opacity;

  @override
  String get red => _strings.red;

  @override
  String get green => _strings.green;

  @override
  String get blue => _strings.blue;

  @override
  String get saturationAndBrightness => _strings.saturationAndBrightness;

  @override
  String get weekNumberHeading => _strings.weekNumberHeading;

  @override
  String weekNumber(int week) => _strings.weekNumber(week);

  @override
  String get copied => _strings.copied;

  @override
  String get copyFailed => _strings.copyFailed;

  @override
  String get moveWithArrowKeys => _strings.moveWithArrowKeys;

  @override
  String get mainMenu => _strings.mainMenu;

  @override
  String get searchOrRunCommand => _strings.searchOrRunCommand;

  @override
  String get showSidebar => _strings.showSidebar;

  @override
  String get hideSidebar => _strings.hideSidebar;

  @override
  String addTo(String section) => _strings.addTo(section);

  @override
  String get appearanceStyle => _strings.appearanceStyle;

  @override
  String get appearanceMode => _strings.appearanceMode;

  @override
  String get appearanceSystem => _strings.appearanceSystem;

  @override
  String get appearanceLight => _strings.appearanceLight;

  @override
  String get appearanceDark => _strings.appearanceDark;

  @override
  String get appearanceHighContrast => _strings.appearanceHighContrast;

  @override
  String get appearanceAccentColor => _strings.appearanceAccentColor;

  @override
  String get appearanceSystemAccent => _strings.appearanceSystemAccent;

  @override
  String get appearanceShapes => _strings.appearanceShapes;

  @override
  String get appearanceCorners => _strings.appearanceCorners;

  @override
  String get appearanceRound => _strings.appearanceRound;

  @override
  String get appearanceSlightlyRound => _strings.appearanceSlightlyRound;

  @override
  String get appearanceSquare => _strings.appearanceSquare;

  @override
  String get appearanceSpacing => _strings.appearanceSpacing;

  @override
  String get appearanceCompact => _strings.appearanceCompact;

  @override
  String get appearanceStandard => _strings.appearanceStandard;

  @override
  String get appearanceSpacious => _strings.appearanceSpacious;

  @override
  String get appearanceWindow => _strings.appearanceWindow;

  @override
  String get appearanceDecoration => _strings.appearanceDecoration;

  @override
  String get appearanceAutomatic => _strings.appearanceAutomatic;

  @override
  String get appearanceDecorationApp => _strings.appearanceDecorationApp;

  @override
  String get appearanceDecorationSystem => _strings.appearanceDecorationSystem;

  @override
  String accentName(Oito2AccentColor accent) => _strings.accentName(accent);

  @override
  String get moveUp => _strings.moveUp;

  @override
  String get moveDown => _strings.moveDown;

  @override
  String get moveLeft => _strings.moveLeft;

  @override
  String get moveRight => _strings.moveRight;

  @override
  String get activateItem => _strings.activateItem;

  @override
  String pageNumber(int page) => _strings.pageNumber(page);

  @override
  String get itemsPerPage => _strings.itemsPerPage;

  @override
  String stepOf(int step, int count) => _strings.stepOf(step, count);

  @override
  String get stepCompleted => _strings.stepCompleted;

  @override
  String get stepCurrent => _strings.stepCurrent;

  @override
  String get stepError => _strings.stepError;

  @override
  String get removeTagHint => _strings.removeTagHint;

  @override
  String get hexColor => _strings.hexColor;

  @override
  String dateRange(String start, String end) => _strings.dateRange(start, end);

  @override
  String get infoInformation => _strings.infoInformation;

  @override
  String get infoSuccess => _strings.infoSuccess;

  @override
  String get infoWarning => _strings.infoWarning;

  @override
  String get infoDanger => _strings.infoDanger;

  @override
  String get infoImportant => _strings.infoImportant;

  @override
  String get loading => _strings.loading;

  @override
  String get pendingChange => _strings.pendingChange;

  @override
  String resizeColumn(String column) => _strings.resizeColumn(column);

  @override
  String get notSorted => _strings.notSorted;

  @override
  String get sortedAscending => _strings.sortedAscending;

  @override
  String get sortedDescending => _strings.sortedDescending;

  @override
  String get loadingMore => _strings.loadingMore;

  @override
  String get loadFailed => _strings.loadFailed;

  @override
  String get retry => _strings.retry;

  @override
  String get noItems => _strings.noItems;

  @override
  String showMore(int count) => _strings.showMore(count);

  @override
  String get showFewer => _strings.showFewer;

  @override
  String get statusOnline => _strings.statusOnline;

  @override
  String get statusAway => _strings.statusAway;

  @override
  String get statusBusy => _strings.statusBusy;

  @override
  String get statusOffline => _strings.statusOffline;

  @override
  String moreCount(int count) => _strings.moreCount(count);

  @override
  String get qrCode => _strings.qrCode;

  @override
  String get qrTooLong => _strings.qrTooLong;

  @override
  String get signature => _strings.signature;

  @override
  String get signHere => _strings.signHere;

  @override
  String get signed => _strings.signed;

  @override
  String get empty => _strings.empty;

  @override
  String get undo => _strings.undo;

  @override
  String get clear => _strings.clear;

  @override
  String get imageCropper => _strings.imageCropper;

  @override
  String get rotateLeft => _strings.rotateLeft;

  @override
  String get rotateRight => _strings.rotateRight;

  @override
  String get flipHorizontally => _strings.flipHorizontally;

  @override
  String get zoomIn => _strings.zoomIn;

  @override
  String get zoomOut => _strings.zoomOut;

  @override
  String get reset => _strings.reset;

  @override
  String get dropFilesHere => _strings.dropFilesHere;

  @override
  String get chooseFiles => _strings.chooseFiles;

  @override
  String get chooseFile => _strings.chooseFile;

  @override
  String acceptedFileTypes(String types) => _strings.acceptedFileTypes(types);

  @override
  String maxFileSizeHint(String size) => _strings.maxFileSizeHint(size);

  @override
  String fileTypeNotAccepted(String name) => _strings.fileTypeNotAccepted(name);

  @override
  String fileTooLarge(String name, String size) =>
      _strings.fileTooLarge(name, size);

  @override
  String tooManyFiles(String name, int max) => _strings.tooManyFiles(name, max);

  @override
  String folderNotAccepted(String name) => _strings.folderNotAccepted(name);

  @override
  String fileUnreadable(String name) => _strings.fileUnreadable(name);

  @override
  String get download => _strings.download;

  @override
  String get downloadUnavailable => _strings.downloadUnavailable;

  @override
  String get passwordStrength => _strings.passwordStrength;

  @override
  String get passwordVeryWeak => _strings.passwordVeryWeak;

  @override
  String get passwordWeak => _strings.passwordWeak;

  @override
  String get passwordFair => _strings.passwordFair;

  @override
  String get passwordGood => _strings.passwordGood;

  @override
  String get passwordStrong => _strings.passwordStrong;

  @override
  String get passwordAvoidCommon => _strings.passwordAvoidCommon;

  @override
  String get passwordAvoidPersonalInfo => _strings.passwordAvoidPersonalInfo;

  @override
  String get passwordAvoidWords => _strings.passwordAvoidWords;

  @override
  String get passwordAvoidDates => _strings.passwordAvoidDates;

  @override
  String get passwordAvoidSequences => _strings.passwordAvoidSequences;

  @override
  String get passwordAvoidRepeats => _strings.passwordAvoidRepeats;

  @override
  String get passwordAddLength => _strings.passwordAddLength;

  @override
  String get passwordMixCharacters => _strings.passwordMixCharacters;

  @override
  String get weekSchedule => _strings.weekSchedule;

  @override
  String scheduleSlot(String day, String start, String end, String value) =>
      _strings.scheduleSlot(day, start, end, value);

  @override
  String usageOf(String used, String total) => _strings.usageOf(used, total);

  @override
  String get noData => _strings.noData;

  @override
  String get trendRising => _strings.trendRising;

  @override
  String get trendSteady => _strings.trendSteady;

  @override
  String get trendFalling => _strings.trendFalling;

  @override
  String sparklineValue(String value) => _strings.sparklineValue(value);

  @override
  String sparklineSummary(String min, String max, String last, String trend) =>
      _strings.sparklineSummary(min, max, last, trend);

  @override
  String get codeEditor => _strings.codeEditor;

  @override
  String get applyingSyntaxHighlighting => _strings.applyingSyntaxHighlighting;

  @override
  String lineMessage(int line, String kind, String message) =>
      _strings.lineMessage(line, kind, message);

  @override
  String get dropFilesOrFoldersHere => _strings.dropFilesOrFoldersHere;

  @override
  String get folderItem => _strings.folderItem;

  @override
  String get accounts => _strings.accounts;

  @override
  String get addAccount => _strings.addAccount;

  @override
  String switchAccount(String current) => _strings.switchAccount(current);

  @override
  String pendingCount(int count) => _strings.pendingCount(count);

  @override
  String get pathBar => _strings.pathBar;

  @override
  String get showPathSegments => _strings.showPathSegments;

  @override
  String get editPath => _strings.editPath;

  @override
  String get currentLocation => _strings.currentLocation;

  @override
  String get dragToReorder => _strings.dragToReorder;

  @override
  String get cantDropHere => _strings.cantDropHere;

  @override
  String dragItemCount(int count) => _strings.dragItemCount(count);

  @override
  String movedToPosition(String item, int position, int count) =>
      _strings.movedToPosition(item, position, count);

  @override
  String movedInto(String item, String parent, int position) =>
      _strings.movedInto(item, parent, position);

  @override
  String movedToTopLevel(String item, int position) =>
      _strings.movedToTopLevel(item, position);

  @override
  String get indentItem => _strings.indentItem;

  @override
  String get outdentItem => _strings.outdentItem;

  @override
  String get moveColumnLeft => _strings.moveColumnLeft;

  @override
  String get moveColumnRight => _strings.moveColumnRight;

  @override
  String movedColumn(String column, int position, int count) =>
      _strings.movedColumn(column, position, count);

  @override
  String get resetColumns => _strings.resetColumns;

  @override
  String get fieldRequired => _strings.fieldRequired;

  @override
  String get invalidValue => _strings.invalidValue;

  @override
  String formErrorSummary(int count) => _strings.formErrorSummary(count);

  @override
  String formErrorCount(int count) => _strings.formErrorCount(count);

  @override
  String get goToField => _strings.goToField;

  @override
  String get unsavedChangesTitle => _strings.unsavedChangesTitle;

  @override
  String get unsavedChangesMessage => _strings.unsavedChangesMessage;

  @override
  String get keepEditing => _strings.keepEditing;

  @override
  String get discardChanges => _strings.discardChanges;

  @override
  String get saveChanges => _strings.saveChanges;
}

/// The English [Oito2Localizations], from [Oito2StringsEn].
class Oito2LocalizationsEn extends _Oito2CatalogLocalizations {
  /// Creates the English strings.
  const Oito2LocalizationsEn() : super('en', const Oito2StringsEn());
}

/// The Brazilian Portuguese [Oito2Localizations], from [Oito2StringsPtBr].
class Oito2LocalizationsPtBr extends _Oito2CatalogLocalizations {
  /// Creates the Brazilian Portuguese strings.
  const Oito2LocalizationsPtBr() : super('pt_BR', const Oito2StringsPtBr());
}

/// Loads [Oito2Localizations.forLocale] synchronously for English and
/// Portuguese locales.
class _Oito2LocalizationsDelegate
    extends LocalizationsDelegate<Oito2Localizations> {
  const _Oito2LocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'pt';

  @override
  Future<Oito2Localizations> load(Locale locale) =>
      SynchronousFuture(Oito2Localizations.forLocale(locale));

  @override
  bool shouldReload(_Oito2LocalizationsDelegate old) => false;
}
