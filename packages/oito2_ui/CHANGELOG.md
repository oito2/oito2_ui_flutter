# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.10.0] - 2026-12-30

### Added

- `Oito2SidebarScaffold`: a page with an `Oito2Sidebar` beside its body, which becomes a drawer below 620 pixels and on touch. Choosing an entry, Escape and a click outside close the drawer and return the focus to the button that opened it, and a wider window brings the sidebar back as it was. `Oito2SidebarScaffoldState` opens, closes and toggles it.
- `Oito2Layout` has the limits and widths of the new layout tokens, such as `compactBreakpoint`, `drawerBreakpoint`, `drawerWidth`, `sheetWidth` and `commandPaletteMaxWidth`, and `Oito2Motion` has `longPressDelay`. The widgets use them, with the same values as before.
- `Oito2Tour.placeCard`, `Oito2Tour.cardGap` and `Oito2Tour.cardMargin`: where the card of a tour step goes.
- A label cut with an ellipsis shows whole in a tooltip in the sidebar, the navigation rail, the breadcrumb, the account switcher, the table headers, and the default labels of the data table and the tree.

### Changed

- **Breaking:** `Oito2Localizations` gains the text `paste` of the catalog 0.10.0. A subclass that implements every text itself needs it too; one with `Oito2StringsForwarder` needs no change.
- Depends on `oito2_ui_tokens` 0.10.0, and passes every conformance vector of the OITO2 UI specification 0.10.0.
- The card of `Oito2Tour` opens on the first side where it fits, tried from the side the step asks for, and goes to the center of the window, without the arrow, when it fits on none. It no longer shrinks to fit on a side; a long description scrolls and the buttons stay in view.
- `Oito2Pagination` shows "Page 3 of 10" also when its page buttons don't fit on one row, as with large page numbers, large text or touch targets.
- `Oito2ChoiceChipBar` scrolls a newly selected choice into view.
- `Oito2SidebarToggleButton` takes `collapsed` and `onPressed` from the closest `Oito2SidebarScaffold` when they are left out.
- The command palette takes the width of a window narrower than 600 pixels, less 12 pixels on each side.

### Fixed

- A double click on a row of `Oito2ListBox`, `Oito2VirtualList`, `Oito2DataTable` or `Oito2TreeView` always leaves it selected, also with Control, and a key pressed between two clicks keeps them from being a double click.
- `Oito2ScrollViewUndershoot` leaves the mouse wheel to the page when its strip is at the end or fits.
- The dividers of `Oito2Splitter` and the edges of table columns wait for the pointer after it goes past a limit, instead of moving away from it.
- After a page button of `Oito2Pagination` is activated with the keyboard, the focus stays on that page, so a second Enter doesn't go to another one.
- `Oito2FloatingPanel` moves, and then shrinks to its smallest size, to stay inside a window that shrinks.
- `Oito2DateEntry` and `Oito2TimeEntry` rewrite their text when the language changes.
- `Oito2ShortcutRecorder` looks disabled without `onChanged`.
- The paste item of the menu of `Oito2PinEntry` takes its text from `Oito2Localizations`.
- One back action asks the `Oito2UnsavedChangesGuard`s of a page one at a time, instead of opening a dialog for each, and `Oito2UnsavedChangesController.confirmLeave` refuses a second attempt while it is asking.

## [0.9.0] - 2026-12-28

### Added

- `Oito2Format` writes and reads dates, times and numbers by the rules of the OITO2 UI specification 0.9: `date`, `dateHint`, `parseDate`, `fullDate`, `monthYear`, `weekdayName`, `weekdayShort`, `weekdayNarrow`, `time`, `number`, `parseNumber` and `roundTo`.
- `Oito2Commands.search`: the commands a text finds, in the order the command palette lists them.
- `Oito2Motion.hoverCardOpenDelay` (500 ms), `hoverCardCloseDelay` (300 ms), `toastDelay` (4 s), `copiedDelay` (1.5 s) and `typeAheadDelay` (600 ms), from the new tokens; the hover card, the toasts, the copy buttons and the searches by typing use them, with the same values as before.
- `Oito2Month` and `Oito2Weekday`, the enums of the month and day names of the text catalog, are exported.

### Changed

- **Breaking:** `Oito2DateEntry.parseDate` takes the `Locale` of the text instead of `MaterialLocalizations`.
- **Breaking:** `Oito2Localizations` gains the texts of the catalog 0.9.0. A subclass that implements every text itself needs them too; one with `Oito2StringsForwarder` needs no change.
- Depends on `oito2_ui_tokens` 0.9.0, and passes every conformance vector of the OITO2 UI specification 0.9.0.
- The labels of the search fields, the copy, back, close, page and month buttons, the date and time entries, the date picker, the time picker dialog and the barriers of sheets and dialogs come from `Oito2Localizations` instead of `MaterialLocalizations`. Some read differently, such as "Pesquisar" instead of "Pesquisa" and "Enter a valid date" instead of "Invalid format.".
- The names of months and days in the calendar and the week schedule, and the AM and PM of times, come from `Oito2Localizations` too, so they are in English in a language the app adds no texts for. The order of the parts of a date and the clock still follow the locale.
- English dates in fields have two digits for the month and the day, such as "03/09/2026", as their hint shows.

### Fixed

- `Oito2DateEntry` refuses the year 0 and years above 9999.
- `Oito2NumberEntry` rounds a value the app sets like a typed one (1.115 with two decimals reads "1.11"), and shows a value that rounds to zero without a sign.
- `Oito2NumberEntry` reads the minus sign U+2212, so a pasted "−5" is no longer 5, and ignores the narrow no-break space.
- `Oito2Commands.availableAt` and the command palette leave out an outer command that a disabled inner one with the same id replaces, as the shortcuts do.

## [0.8.1] - 2026-12-26

### Added

- `Oito2ColorTheme.defaultAccent`: the default accent, `Oito2AccentColor.blue`.
- `Oito2DatePicker.currentDate`: the day the calendar marks as today.
- `Oito2Motion`: the four animation durations of OITO2 UI (`fast` 100 ms, `normal` 160 ms, `slow` 240 ms, `emphasis` 360 ms) and the `standard` easing curve.
- `Oito2PasswordStrength.maxEstimatedLength`: the 128 characters the estimate rates.
- `Oito2WeekScheduleGrid.firstDayOfWeekIndexOf`: the first day of the week of a locale, from the `intl` week data, Monday for a locale without it, or null when the app hasn't loaded the data.
- `Oito2CopyButton.clearAfter` empties the clipboard that long after a copy; `Oito2CopyField(obscure: true)` uses it with 60 seconds.
- `Oito2Opacity`: the opacities of OITO2 UI, from `oito2_ui_tokens`: `disabled` 0.5 for a disabled control as a whole, `disabledContent` 0.38 for its text and icons, the `hover` (0.08), `focus`, `pressed` and `selected` (0.12) state layers, `scrim` 0.5 and `inactiveWindow` 0.7.
- `Oito2Layout`: the widths and breakpoints of the layouts, from `oito2_ui_tokens`: the rail widths (64, 88 and 240), the sidebar widths (220 and 56), the master-detail breakpoint (620), the pane sizes (280, 180 and 320) and the 16-pixel keyboard step of the pane dividers.
- `Oito2Sizes.iconSizeTouch` (24), `Oito2Typography.codeLineHeight` (18) and `Oito2Motion.tooltipDelay` (500 ms).
- `Oito2SemanticColors.of(context)` returns the semantic colors of the theme, or colors derived from its `ColorScheme` when the theme wasn't built by `Oito2Theme`.
- `Oito2SpacingTheme.controlHeight`, the height of buttons and single-line fields: 40, or 32 for the controls inside a title bar on pointer platforms.
- `oito2CodeLineHeight(style)` returns the height of one line of code, as code blocks and editors lay out their lines.
- `Oito2ChromeColors.selection`, `onSelection` and `islandOutline`: the background and the readable text color of the selected item of sidebars, navigation bars and navigation rails (the primary text color at `Oito2Opacity.selected` over the frame, with the text at 4.5:1, or 7:1 at the high contrast level), and the 1-pixel outline of islands, which only shows at the high contrast level. `Oito2ChromeColors.fromColorScheme` takes `primaryText` and `highContrast` for them, and `Oito2ChromeColors.selectionOver` returns the selection over any background.
- `Oito2Layout.sidebarItemHeight` (36), the height of a sidebar item on pointer platforms.
- `Oito2FocusVisibility`, the keyboard modality of the app: a navigation key (Tab, an arrow key, Home, End, Page Up or Page Down) turns it on, and a mouse, touch or pen press turns it off; moving the pointer, scrolling and other keys leave it unchanged. It drives `FocusManager.highlightStrategy`, so every focus ring and focus highlight shows only while it is on. `Oito2FocusVisibilityBuilder` rebuilds when it changes.
- `Oito2SelectionColors`: the colors of a selected or focused collection item over any background, from the OITO2 UI specification 0.8: `selection`, `focusedSelection` (the focus layer over the selection) and their readable text colors `onSelection` and `onFocusedSelection`. Over the frame they equal `Oito2ChromeColors.selection` and `onSelection`.
- `Oito2ChromeColors.highContrast`, whether the scheme is at the high contrast level.
- `Oito2StringsForwarder` is exported, so an app adds a language of its own by overriding only the texts it changes; the docs of `Oito2Localizations` show how.

### Changed

- The version follows the OITO2 UI specification: the packages of OITO2 UI for Flutter go from 0.3 to 0.8.1, the specification version they implement, and the README presents the package as part of the Flutter SDK of the [OITO2 UI](https://github.com/oito2/oito2_ui) design system.
- Depends on `oito2_ui_tokens` 0.8.1, and passes every conformance vector of the OITO2 UI specification 0.8.1.
- The design values come from the `oito2_ui_tokens` package of the OITO2 UI design system: the neutral, status and accent colors, the base syntax colors, spacing, sizes, the radii of each roundness, the spacing of each density and the type scale. The values and the public classes are unchanged.
- Every component transition uses `Oito2Motion`, with the standard easing: hover, press and small state changes take 100 ms; markers, sections and fades 160 ms; panels, sheets, the sidebar, toasts, the tour, scrolling to a position and the desktop page transition 240 ms; the carousel 360 ms. The animated icons and the skeleton's pulse are illustrations and keep their own timing.
- The widget texts come from the OITO2 UI text catalog: `Oito2Localizations` implements `Oito2Strings` of `oito2_ui_tokens`, and `Oito2LocalizationsEn` and `Oito2LocalizationsPtBr` return its English and Brazilian Portuguese texts. The texts, `localeName` (`en`, `pt_BR`) and the delegate are unchanged.
- `Oito2AccentColor` and `Oito2TimeUnit` are the enums of `oito2_ui_tokens`, exported by `oito2_ui`; the color of an accent is the `color` getter of the `Oito2AccentColorValue` extension.
- The password strength meter reads its lists of common passwords and words from `oito2_ui_tokens`; the lists are unchanged.
- The default widths of the navigation rail, the sidebar and the panes, the master-detail breakpoint, the keyboard step of `Oito2Splitter` and `Oito2PanedView`, the opacities of disabled controls, state layers, scrims and inactive title bars, and the tooltip delay come from `Oito2Layout`, `Oito2Opacity` and `Oito2Motion`; their values are unchanged.
- `Oito2Typography.textTheme` builds every style from the type scale of `oito2_ui_tokens`. The component themes that read it get the whole style, line height included, so the titles and actions of dialogs, buttons and other components sit on the line heights of the scale.
- A disabled `Oito2Switch` fades to `Oito2Opacity.disabled` (0.5), as the other disabled controls do, instead of 0.38.
- `Oito2TabBar`: the hover layer uses `Oito2Opacity.hover` (0.08) instead of 0.06.
- `Oito2InfoBadge`, `Oito2StatusPill` and the legend chips of `Oito2WeekScheduleGrid` take the `full` radius step of the roundness, as buttons do, instead of always a stadium.
- Focus rings follow the keyboard modality of `Oito2FocusVisibility`: a control focused by a click, by code or by hovering a menu shows no ring until a navigation key is pressed, and a click hides the ring again. Text fields keep their focus border after a click.
- The items of a collection (menu items, the options of an autocomplete field, the results of the command palette, and the rows of `Oito2ListBox`, `Oito2TreeView`, `Oito2VirtualList` and `Oito2DataTable`) show the keyboard focus with the focus layer instead of the focus ring; at the high contrast level they also draw the ring. Controls and navigation items, `Oito2ToggleGroup` included, keep the ring.
- The selected rows of `Oito2ListBox`, `Oito2TreeView`, `Oito2VirtualList` and `Oito2DataTable` use `Oito2SelectionColors` over the background behind the list instead of `secondaryContainer`, with the label in the emphasis weight; a selected row with the keyboard focus takes `focusedSelection`.
- The highlighted option of `Oito2Autocomplete` and the highlighted result of the command palette, the one Enter picks, show the selection color over the menu or the dialog with the label in the emphasis weight.
- The selected item of `Oito2Sidebar` and of `Oito2NavigationRail` takes `focusedSelection` and `onFocusedSelection` while it has the keyboard focus; `Oito2NavigationRail` uses the selection colors over its own background instead of `secondaryContainer`. Navigation bars show the focus layer over the indicator.
- A selected `Oito2ListTile` uses the selection color over the background behind it, with the title in the emphasis weight, and the navigation drawer marks its selected destination with the selection colors over the drawer, instead of `secondaryContainer`.
- Menu items have the `s` radius and show the focus layer under keyboard focus, with the focus ring only at the high contrast level. Menus and dropdown lists inset their items by `spacing.xs` (4 pixels), the autocomplete options by `spacing.xs` and the command palette results by `spacing.md` (12 pixels), with the `s` radius, so hover, focus and selection never touch the surface edge.
- A tappable `Oito2Tile`, the header of `Oito2Expandable` and the segments of `Oito2ChoiceChipBar` show the 2-pixel focus ring under keyboard focus, over the highlighted background.
- `Oito2NavigationRail` draws its icons at `Oito2Sizes.iconSizeTouch` (24) on touch platforms.
- **Breaking:** the `Oito2ChromeColors` constructor requires `selection`, `onSelection` and `islandOutline`.
- The selected item of `Oito2Sidebar` uses `Oito2ChromeColors.selection` and `onSelection`; at the high contrast level its label reaches 7:1 instead of 4.5:1. A sidebar with its own `backgroundColor` tints that background by the same rule.
- The Material navigation bars and rails mark the selected destination with `Oito2ChromeColors.selection` and `onSelection` instead of `secondaryContainer` and `onSecondaryContainer`.
- The fill of a selected `ListTile` is the primary text color at `Oito2Opacity.selected`, the base of the sidebar selection, instead of the primary color.
- `Oito2Island` draws a 1-pixel outline in `Oito2ChromeColors.islandOutline`: visible at the high contrast level, and in the island color otherwise.
- The base syntax colors are the brand colors of `oito2_ui_tokens` 0.7: keywords purple, strings green, numbers orange, functions blue, types cyan and constants pink, raised to the text contrast target as before.
- `Oito2JsonTreeView.rootLabel` is nullable and defaults to the localized root label (`root`, `raiz`).
- The page counter of `Oito2PageIndicator`, the overflow count of `Oito2AvatarGroup`, the entries of `Oito2FormErrorSummary`, the label of `Oito2CommandSearch` and the format and channel labels of `Oito2ColorPicker` come from the text catalog; the texts are unchanged.
- `ComponentThemeContext`, `BarControlsTheme` and `Oito2WindowResizeEdges`, public in their files but not exported, are marked `@internal`.
- `Oito2TreeView` lays out its rows again only when the collection, the open branches or the query change, and finds a row by value without scanning the list.
- `Oito2VirtualList` forgets a row's context as soon as the row leaves the tree.
- The skeletons inside an `Oito2SkeletonSwitcher` pulse with one shared animation.
- `Oito2SelectionController.selectedValues` sorts the selection once and returns the same list until the selection or the collection changes.
- `Oito2Format.bytes` and `Oito2Format.compactNumber` reuse their number formats.
- A bottom sheet moves during a drag and while it settles without rebuilding its content.
- `Oito2SegmentGroup` measures its marker only when the selection, the segments, the orientation or a segment's size change.
- `Oito2HeaderBar` rebuilds its bottom bar only when the end widgets, the search or the menu change.
- Popovers and other anchored panels repaint without a new layout when only their colors change.
- Password strength follows the OITO2 UI specification 0.6: only the first 128 characters are rated, so a long password gets the level of its first 128 and pasting one no longer slows down typing; the length and the kinds of characters behind the hints are those of the whole password; a total no more than 10^-9 below a level limit reaches it.
- Keyboard shortcuts: while a text field has focus, a shortcut whose first chord holds only Alt, or Control and Alt, with or without Shift, no longer runs unless its key is a function key, since Option types characters on Apple keyboards and AltGr reaches Windows as Control and Alt. With Shift held, a digit key is read as its digit on every layout, so `Shift+1` matches on Linux too. Meta is labelled `Win` on Windows.
- `Oito2Format`: without `strings`, a formatter takes the relative-time words of its own locale, so `Oito2Format(locale: 'pt-BR')` writes in Portuguese; the locale may be written `pt-BR` or `pt_BR`. `compactNumber` reads negative zero as `0`, and NaN, positive and negative infinity as `NaN`, `∞` and `-∞`.
- `Oito2WeekScheduleGrid` takes the first day of the week from the `intl` week data of the locale when the app has loaded it, as `GlobalMaterialLocalizations` does, and from `MaterialLocalizations` otherwise; a locale without week data starts on Monday.
- `Oito2SparklineStats.describe` and the sparkline summary read a value that rounds to zero, such as -0.0004, as `0`, without a sign.
- `showOito2UnsavedChangesDialog` lists "Discard", "Keep editing" and "Save" in that order, as the OITO2 UI guidelines ask; "Keep editing" keeps the focus.
- `Oito2PasswordField`: a shown password hides again when the app goes to the background.
- `Oito2DateTimeEntry(required: true)` requires the time too, not only the date.
- `Oito2EditableLabel` submits an empty text when the user clears it, instead of keeping the old one.
- `Oito2NumberEntry`: a new `value` from the app no longer replaces text the user is typing, and new `min` or `max` limits that leave the value outside report the value moved inside.
- `showOito2Sheet(dismissible: false)` no longer closes on Escape either; a non-modal sheet handles Escape once the focus is inside it.
- `Oito2Tour`: the right arrow on the last step no longer finishes the tour; its button does.
- `Oito2HoverCard`: Escape closes the card and still reaches the focused widget. A column drag of the data table consumes only Escape, which cancels it.
- `Oito2TagsField`: resetting the form clears the text typed but not yet added as a tag.
- `Oito2TreeView`: Enter and a double click on a branch open or close it, as its arrow does, also when `onActivate` is set; `onActivate` is called after it, for branches and leaves.

### Fixed

- The hover and press ink of a row of `Oito2DataTable`, `Oito2VirtualList` or an `Oito2TreeView` with columns no longer paints over the column header when the row is scrolled partly under it.
- Buttons focused without the keyboard no longer show the focus ring: the focused state alone turned it on.
- The header of an `Oito2ExpansionPanel` section, and of an `Oito2Expandable` with vertical `padding`, keeps its height when the section opens; it lost the bottom padding.
- Password strength: matches of the same length keep the order they were found in, so a long repeat such as `aaaaaaaaaaaaaaaa` rates level 0 instead of 2.
- Password strength: the user inputs are read without accents, so the name `José` matches `jose` in a password.
- The title bar dims its content at once when the window turns inactive and animations are disabled.
- `Oito2Format.bytes` no longer overflows for the smallest 64-bit integer: -2^63 bytes reads `-9,223.4 PB`.
- Page transitions change the page at once when the app or the system asks to disable animations, on every platform: the desktop transition of Linux and Windows, and the platform transitions that `oito2PageTransitionsTheme` keeps on Android, iOS and macOS; this also covers the pages of a narrow `Oito2MasterDetailPage`.
- `Oito2Carousel`: with animations disabled, the arrow buttons, the arrow keys and the page dots jump to the page instead of sliding.
- `Oito2TreeView`: gaining the focus makes the first enabled row active instead of a disabled one, and Enter, Space and the open arrow no longer act on a disabled node.
- `Oito2TreeView`: `Oito2TreeController.reloadChildren` reloads the branch in every tree view of the controller, not only the first one notified.
- `Oito2TreeView`: a rename that ends because the user clicked elsewhere leaves the focus where the user clicked.
- `Oito2UnsavedChangesGuard`: an error thrown by `onSave` is reported through `FlutterError.reportError` and keeps the user on the page, as a failed save does, instead of escaping as an unhandled error.
- `Oito2Toaster`: a toast whose exit animation was cut short, such as when `maxVisible` dropped meanwhile, no longer holds its place forever once it shows again.
- `Oito2WindowScope`: turning the resize edges on or off, such as when the window controller arrives after the first frame, keeps the state of the app below; a failure to set the decoration mode is reported through `FlutterError.reportError`.
- `Oito2PinEntry`: Ctrl+V (Cmd+V on macOS) pastes the code on the clipboard, as the docs say; before, the shortcut did nothing because the field offers no text selection.
- `Oito2NumberEntry` and `Oito2Rating` build in a locale `intl` has no number data for, with English number formats, instead of throwing.
- Numbers shown by the kit follow the locale: page numbers of `Oito2Pagination`, the sidebar counts, the hue and opacity of `Oito2ColorPicker`, and the accessibility values of `Oito2Splitter`, `Oito2PanedView`, the table column resize handles and the bottom sheet snap points (such as `1.000` and `50 %`).
- `Oito2PasswordField` and `Oito2PinEntry` ask the keyboard not to learn what is typed.
- `Oito2TimeEntry.parseTime` returns null for text longer than 32 characters, which no time is, without running the pattern over it.
- `Oito2ContextMenuRegion` and `Oito2SegmentedEntry` dispose the focus nodes and controllers of removed items or segments after the frame, since the widgets of that frame may still hold them.
- `Oito2ColorDisk`: the selection ring of a transparent color shows.
- `Oito2AngleSlider` calls `onChangeEnd` when a tap is cancelled.
- `Oito2DatePicker` shows the click cursor only while enabled.
- `Oito2Calendar` drops a range half picked when the mode or the selected range changes.
- `Oito2ExpansionPanel` with `collapseOnExpand` opens the lowest of `initiallyExpanded` at start, as it keeps on updates.
- `oito2JsonTree` and `Oito2JsonTreeView` show a map or list that contains itself, or one nested more than 256 levels, as a leaf instead of overflowing the stack.
- Holding Enter or Space on a pane or sheet handle toggles once instead of repeatedly.
- `Oito2Popover`: content rebuilds when the theme, locale or size it reads change while open.
- `Oito2Sidebar`: collapsible sections with the same title open and close on their own.
- `showOito2Sheet` completes with null, asserting in debug mode, when closed with a value of another type, instead of throwing.
- `Oito2WeekScheduleGrid`: the hour header follows the text scale; `minCellWidth` must be more than zero.
- `Oito2TreeView`: a drop into a branch that loads its children checks again, after the load, that the branch and the nodes are still in the tree and that `canDrop` allows it.
- `Oito2Tour`: switching its controller reports the result of the tour that showed.
- `Oito2Splitter` rebalances the panes when their limits change.
- `Oito2HeaderBar` on narrow touch windows never builds its end widgets in the header and the bottom bar in the same frame.
- `Oito2ShortcutsHelpView` gives commands that share an id their own rows' focus, and disposes the focus of rows no longer shown.
- `Oito2Contrast.ratio` converts colors of other color spaces, such as Display P3, to sRGB first.
- `Oito2ScrollViewUndershoot` ignores the mouse wheel for a scroll view replaced since its last notification.
- `Oito2Format.bytes` asserts that `fractionDigits` isn't negative.
- `Oito2Banner` is no longer announced as an unselected item.
- `Oito2Toaster` measures the time a paused toast already showed with a monotonic clock, so a change of the system clock doesn't shorten or lengthen it.
- `Oito2WeekScheduleGrid` falls back to English day names only when `intl` has no date data for the locale; other errors surface.
- `Oito2Sidebar`: a collapsible `footer` opens and closes on its own, instead of taking the state of the first section or throwing when that section has no title.
- `Oito2FloatingPanel`: resizing stops at the bottom edge of its bounds, so the panel and its resize handles stay reachable.
- `showOito2CommandPalette`: the results never take the keyboard focus, so Tab can't leave a second highlighted command and Enter always runs the highlighted one.
- `Oito2TreeView`: the start arrow no longer selects a disabled parent.
- `Oito2TagsField`: the tag that Backspace focuses shows the accent fill in the `filled` style too, before a second Backspace removes it.
- `Oito2ToggleGroup`: a group without `onChanged` is dimmed like a disabled item.
- `Oito2CopyButton` and `Oito2CopyField`: the clipboard is emptied after `clearAfter` even when the button leaves the tree during the copy; only exceptions count as a failed copy.
- The focus ring follows the keyboard modality on `Oito2SelectableContainer`, `Oito2Banner`, the snap handle of `Oito2Sheet` and the pane handle of `Oito2PanedView`, which showed it after a click too; and `Oito2Slider`, `Oito2RangeSlider`, `Oito2TabBar`, the sortable headers of `Oito2DataTable`, `Oito2TableOfContents` and the legend of `Oito2WeekScheduleGrid` draw it, instead of a faint focus fill only.
- `Oito2SegmentGroup`: the marker follows the selected segment when the segments are reordered.
- Progress indicators show and announce a value that is not finite, such as `0 / 0`, as 0% instead of 100%.
- `Oito2PasswordStrength`: lower case follows the simple one-character mapping on the web too, so `İ` and a final `Σ` give the same result on every platform.
- `showOito2Sheet` keeps the themes around the context that opens it, such as a local `Theme`.
- `Oito2PinEntry`: a long press or a secondary click offers Paste, which fills the cells.
- `Oito2AngleSlider`: a press that turns into a drag calls `onChangeEnd` once, after the drag.
- `Oito2Calendar`: holding Enter or Space picks the focused day once.
- `Oito2AlertStack` collapses again once every alert fits.
- `Oito2TimerController`: a countdown completes when it reaches zero, not up to one interval later.
- `Oito2TreeView`: a click on the arrow of a disabled branch no longer opens or closes it.
- `Oito2VerticalTabBar` disposes the focus of removed tabs after the frame.
- `showOito2CommandPalette` and the autocomplete options hide the high contrast ring of the highlighted item as soon as the keyboard modality turns off.
- Window buttons, the title bar gestures and the resize edges report a failing native window action as a Flutter error instead of an unhandled one.
- `Oito2Format`: a locale in any case keeps its region, so `PT-PT` formats as `pt_PT`.
- The selected label of a `NavigationBar` takes the emphasis weight.
- `Oito2Carousel` shows the focus ring only while it has the focus itself, not a button inside it.
- `Oito2Tile` and `Oito2ListTile` show the focus ring only while the row itself has the focus, not a control in `trailing`; the switch rows of `Oito2AppearancePanel` are one Tab stop.
- `Oito2Steps`: the step headers show the keyboard focus as the ring only, and the current step keeps its current state when it also has an error.
- `Oito2WeekScheduleGrid`: the selected legend chip, the brush, takes the selection fill and a check instead of a border like the focus ring.
- `Oito2TimeEntry.parseTime` accepts a day period with spaces or dots, such as `9:30 p.m.`.
- `Oito2SegmentedEntry`: a text segment is wide enough for wide letters.
- `Oito2DataTable` shows the item label in the first column that isn't hidden, instead of nowhere when the first column is hidden.
- `oito2JsonTree`: map keys that read the same as text, such as `1` and `'1'`, get their own paths.
- `Oito2Splitter` announces the sizes the neighboring pane allows; the docs of `onSizesChanged` say it reports changes the user makes.
- `Oito2Toaster`: the description of a toast keeps the text contrast.
- `Oito2StatusBar`: long end items shrink, up to half of the bar, instead of overflowing it.
- The labels of `Oito2Slider` marks take the room the text scale needs.
- `Oito2TagsField`: the clear button matches that of the other fields.
- A font weight token outside 100 to 900 asserts in debug builds and takes the nearest weight otherwise.
- `Oito2AsyncListController.setSort` does nothing when the sort is the current one.
- **Breaking:** `Oito2WindowControl.widthFor` takes only the style; the height it ignored is gone.
- The hover layer of the theme uses `Oito2Opacity.hover` (0.08) instead of 0.04, so hovered rows and buttons that take the theme hover are easier to see.
- `showOito2Sheet` dims the page with `Oito2Opacity.scrim` (0.5) instead of 0.32, as dialogs do.
- `Oito2Checkbox`, `Oito2Radio` and `Oito2Switch` use `Oito2Opacity.pressed` (0.12) for the press overlay instead of 0.16.
- `Oito2OptionButton` is as tall as the other controls around it, such as 32 pixels in a title bar, instead of always 40.
- Numbers on the days and week numbers of `Oito2Calendar`, the steps of `Oito2Steps`, the badges of `Oito2AccountSwitcher`, the percentages of `Oito2ColorPicker` and the value of progress indicators are written as the locale writes them, such as `50 %` in German.
- The password strength level and the values of `Oito2PropertyList` are read with the `labelledValue` text of the catalog, and the value text of `Oito2RangeSlider` joins its two ends with the `valueRange` text, instead of hand-built texts.
- `Oito2PasswordField`: an error shown with the Caps Lock warning keeps the error color when the theme has no error style.
- `Oito2ShortcutRecorder` draws its recording border in the accent text color and the focus ring width.
- `Oito2FocusVisibility.navigationKeys` is unmodifiable, and `dispose` on the shared modality does nothing.
- `Oito2Autocomplete` scrolls the highlighted option into view only when the highlight moves, so a list the user scrolled stays where it is when the field rebuilds.
- `Oito2PropertyList` hides the copy buttons until a hover when a mouse connects after the list is shown, and shows them when the last mouse leaves.
- A change of the keyboard modality rebuilds less of the app: it stops at the closest list, overlay or page, and the rows of lists and trees follow the modality on their own.
- `Oito2PasswordField`: the docs of `strengthEstimator` ask for a stable function, since a new one rates the same text again.

### Removed

- `Oito2AccentColor.fallback`: use `Oito2ColorTheme.defaultAccent`.

## [0.3.1] - 2026-12-16

### Changed

- The repository moved to [oito2/oito2_ui_flutter](https://github.com/oito2/oito2_ui_flutter) and the showcase to <https://oito2.github.io/oito2_ui_flutter/>; the package links and the README screenshot point there.

## [0.3.0] - 2026-12-08

First published version.

### Added

- **Themes and tokens:** `Oito2Theme` (`light`, `dark`, `fromColors`, `fromSystem` and `fromPreferences`), Material 3 themes built on WCAG-checked oito2 color schemes (`Oito2ColorTheme`, `Oito2ColorRoles`), with high-contrast variants, the system or brand accent color, three corner roundness levels (`Oito2Roundness`), three densities (`Oito2Density`, `Oito2SpacingTheme`), control sizes and tap targets per platform and the bundled Inter font. The design tokens (`Oito2Radius`, `Oito2Spacing`, `Oito2Sizes`, `Oito2Typography` and the palettes), the semantic, chrome and syntax color extensions and the `Oito2Contrast` WCAG helpers.
- **Platform and system settings:** `Oito2Platform`, `Oito2DesktopEnvironment`, window button layouts with the GNOME, KDE and Xfce parsers, and `Oito2SystemSettings` with `Oito2SystemScope` (color scheme, high contrast, accent, reduced motion, text scale, cursor size, roundness and density).
- **Appearance:** `Oito2AppearancePreferences` and `Oito2AppearancePanel`, a settings panel for the style, high contrast, accent color, corners, spacing and window decorations.
- **Window chrome:** `Oito2TitleBar`, `Oito2WindowTitleBar`, `Oito2HeaderBar` and `Oito2DialogTitleBar`, with window buttons drawn in the style of GNOME, KDE, Xfce, COSMIC, Windows and macOS; the `Oito2WindowController` contract, with optional window menu, resizing, close guard and decoration switching; `Oito2DecorationMode`, client-side or server-side decorations by desktop; and `Oito2StatusBar`.
- **Layout and navigation:** the frame and islands layout (`Oito2Sidebar`, `Oito2MenuBar`, `Oito2Island` and `Oito2PageHeader`), `Oito2NavigationPage` with `Oito2NavigationRail`, `Oito2MasterDetailPage`, `Oito2PanedView` with a collapsible pane, `Oito2Splitter`, `Oito2FloatingPanel`, tabs (`Oito2TabBar`, `Oito2VerticalTabs`), `Oito2Breadcrumb`, `Oito2Steps`, `Oito2Pagination`, `Oito2TableOfContents`, `Oito2Carousel`, and containers such as `Oito2Section`, `Oito2Tile`, `Oito2Banner` and `Oito2ExpansionPanel`.
- **Controls:** painted check boxes, radio buttons, switches and progress indicators; check, radio, switch, split, toggle, icon and busy buttons; segment and toggle groups; sliders, `Oito2AngleSlider`, `Oito2Rating`, `Oito2ColorPicker`, `Oito2Calendar` and `Oito2DatePicker`; and copy buttons.
- **Inputs and forms:** search, number, password (with a strength meter), PIN, date, time, tags, autocomplete and dropdown fields, `Oito2EditableLabel` and `Oito2FieldLabel`; `Oito2Form` with validation and an error summary, and `Oito2UnsavedChangesGuard`.
- **Collections:** pure-Dart list, tree, selection and paged list models; `Oito2ListBox`, `Oito2VirtualList`, `Oito2TreeView` (branches loaded on demand, check states and tree grid columns) and `Oito2DataTable` (sorting, and resizing, hiding, moving and pinning columns), with keyboard navigation, type-ahead and drag reordering; `Oito2JsonTreeView`, `Oito2PropertyList` and `Oito2WeekScheduleGrid`.
- **Overlays and feedback:** `Oito2Popover`, `Oito2HoverCard`, sheets, `Oito2Toaster`, context menus, `Oito2Tour`, `Oito2Alert` and `Oito2AlertStack`, `Oito2StatusPill`, `Oito2Skeleton`, `Oito2StatusPage`, `Oito2UsageBar` and `Oito2Sparkline`.
- **Keyboard:** `Oito2Shortcut`, `Oito2Command` and `Oito2Commands`, with key sequences; `showOito2CommandPalette` and `Oito2CommandSearchButton`; a shortcuts help; and `Oito2ShortcutRecorder`.
- **Text, icons and motion:** `Oito2Format` (byte sizes, compact numbers and relative times), `Oito2HighlightedText`, `Oito2Marquee` and timers; the Lucide icons as `LucideIcons`, freedesktop icon names and MIME type icons in `Oito2FreedesktopIcons`, and painted animated icons; desktop page transitions and `Oito2Swap`.
- **Accessibility:** keyboard focus rings, semantics and accessibility actions on lists, trees and movable widgets, 48-pixel touch targets (`Oito2TouchTarget`) and reduced motion.
- **Localization:** `Oito2Localizations` in English and Brazilian Portuguese.
