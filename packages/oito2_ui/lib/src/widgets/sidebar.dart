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

import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/oito2_localizations.dart';
import '../theme/extensions/chrome_colors.dart';
import '../theme/extensions/shape_theme.dart';
import '../theme/extensions/spacing_theme.dart';
import '../theme/selection_colors.dart';
import '../tokens/geometry.dart';
import '../tokens/motion.dart';
import '../tokens/typography.dart';
import 'cut_text_tooltip.dart';
import 'utilities.dart';
import 'widget_helpers.dart';

/// An entry of an [Oito2Sidebar].
@immutable
class Oito2SidebarItem {
  /// Creates a sidebar entry identified by [id].
  const Oito2SidebarItem({
    required this.id,
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.count,
    this.trailing,
    this.tooltip,
  });

  /// The value that tells this entry from the others, reported by
  /// [Oito2Sidebar.onSelected] and matched against
  /// [Oito2Sidebar.selected].
  final Object id;

  /// The icon, usually an [Icon].
  final Widget icon;

  /// The icon shown while the entry is selected; [icon] when null.
  final Widget? selectedIcon;

  /// The text of the entry.
  final String label;

  /// A count shown at the end of the entry, such as unread items, or as a
  /// badge on the icon while the sidebar is collapsed; nothing when null
  /// or zero.
  final int? count;

  /// A widget shown at the end of the entry, after [count], such as a
  /// status dot; hidden while the sidebar is collapsed.
  final Widget? trailing;

  /// The tooltip of the entry while the sidebar is collapsed; [label] when
  /// null.
  final String? tooltip;
}

/// A group of entries of an [Oito2Sidebar], with an optional [title].
@immutable
class Oito2SidebarSection {
  /// Creates a section of [items].
  const Oito2SidebarSection({
    required this.items,
    this.title,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.onAdd,
    this.addTooltip,
  });

  /// The entries, in order.
  final List<Oito2SidebarItem> items;

  /// The small heading above the entries; a section without one is set
  /// apart from the section above by a divider.
  final String? title;

  /// Whether a click on [title] hides and shows the entries.
  final bool collapsible;

  /// Whether the entries of a [collapsible] section show at first.
  final bool initiallyExpanded;

  /// Called by the "+" button at the end of [title], such as to add a
  /// folder; no button when null.
  final VoidCallback? onAdd;

  /// The tooltip and accessibility label of the "+" button; "Add to"
  /// followed by [title] when null.
  final String? addTooltip;
}

/// The sidebar of an oito2 layout: entries grouped in sections, on the
/// frame color, with a fixed [header] and [footer].
///
/// Sections may have a small title, collapsible and with a "+" button,
/// and are otherwise set apart by dividers. Each entry has an icon, a
/// label and an optional count; the [selected] one is a tint of the
/// accent color with the `s` radius of the shape theme. A click, Enter or
/// Space on an entry calls [onSelected] with its [Oito2SidebarItem.id].
///
/// When [collapsed], the sidebar is [collapsedWidth] wide and shows only
/// the icons, with the label as a tooltip and the count as a badge; the
/// section titles become dividers, and [collapsedHeader] replaces
/// [header]. The width animates when [collapsed] changes. The entries
/// scroll when they don't fit the height; [header] and [footer] stay.
///
/// Place it with an [Oito2SidebarScaffold], which shows it beside the
/// content or, in narrow windows and on touch platforms, in a drawer.
class Oito2Sidebar extends StatefulWidget {
  /// Creates a sidebar.
  const Oito2Sidebar({
    super.key,
    required this.sections,
    required this.selected,
    required this.onSelected,
    this.header,
    this.collapsedHeader,
    this.footer,
    this.collapsed = false,
    this.width = Oito2Layout.sidebarWidth,
    this.collapsedWidth = Oito2Layout.sidebarWidthCollapsed,
    this.backgroundColor,
  });

  /// The sections, from top to bottom.
  final List<Oito2SidebarSection> sections;

  /// The [Oito2SidebarItem.id] of the selected entry, or null when none
  /// is.
  final Object? selected;

  /// Called with the [Oito2SidebarItem.id] of the entry the user picks.
  final ValueChanged<Object> onSelected;

  /// A widget at the top, such as the app brand or a workspace switcher.
  final Widget? header;

  /// The widget at the top while [collapsed], such as the brand icon;
  /// nothing when null.
  final Widget? collapsedHeader;

  /// A section fixed at the bottom, such as settings and trash, below the
  /// scrolling sections.
  final Oito2SidebarSection? footer;

  /// Whether the sidebar shows only the icons.
  final bool collapsed;

  /// The width of the full sidebar.
  final double width;

  /// The width of the collapsed sidebar.
  final double collapsedWidth;

  /// The sidebar color; the frame color of [Oito2ChromeColors] when null.
  final Color? backgroundColor;

  @override
  State<Oito2Sidebar> createState() => _Oito2SidebarState();
}

class _Oito2SidebarState extends State<Oito2Sidebar> {
  /// Whether each collapsible section shows its entries, by its title and
  /// how many sections before it share that title.
  ///
  /// In an [Oito2SidebarScaffold] the scaffold keeps it, so the sections
  /// stay as the user left them when the sidebar moves to the drawer.
  Map<(String, int), bool> get _expanded => _scope?.expanded ?? _ownExpanded;
  final Map<(String, int), bool> _ownExpanded = {};

  /// The scaffold the sidebar is in, or null.
  _SidebarScope? _scope;

  /// The key of the footer section in [_expanded].
  static const _footerKey = ('', -1);

  /// Returns the key in [_expanded] of the section at [index], or of the
  /// footer when [index] is null.
  (String, int) _keyOf(int? index) {
    if (index == null) return _footerKey;
    final title = widget.sections[index].title!;
    var same = 0;
    for (var i = 0; i < index; i++) {
      if (widget.sections[i].title == title) same++;
    }
    return (title, same);
  }

  bool _isExpanded(Oito2SidebarSection section, int? index) {
    if (!section.collapsible || section.title == null) return true;
    return _expanded[_keyOf(index)] ?? section.initiallyExpanded;
  }

  void _toggle(Oito2SidebarSection section, int? index) {
    setState(() => _expanded[_keyOf(index)] = !_isExpanded(section, index));
  }

  @override
  Widget build(BuildContext context) {
    final scope = _scope = _SidebarScope.maybeOf(context);
    final inDrawer = scope?.inDrawer ?? false;
    final chrome = Oito2ChromeColors.maybeOf(context);
    final background =
        widget.backgroundColor ??
        chrome?.frame ??
        Theme.of(context).colorScheme.surfaceContainer;
    final spacing = Oito2SpacingTheme.of(context);
    return AnimatedContainer(
      duration: motionDuration(context, Oito2Motion.slow),
      curve: Oito2Motion.standard,
      width: inDrawer
          ? Oito2Layout.drawerWidth
          : widget.collapsed
          ? widget.collapsedWidth
          : widget.width,
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // While the width animates, the entries switch to icons once the
          // labels no longer fit.
          final compact = constraints.maxWidth < 120;
          final header = compact ? widget.collapsedHeader : widget.header;
          final footer = widget.footer;
          return _SidebarColor(
            color: background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null)
                  Padding(padding: EdgeInsets.all(spacing.sm), child: header),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: spacing.xs),
                    children: [
                      for (final (index, section) in widget.sections.indexed)
                        ..._section(context, section, index, compact),
                    ],
                  ),
                ),
                if (footer != null) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: spacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _section(context, footer, null, compact),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the title or divider and the entries of [section], the
  /// [index]th, or the footer when [index] is null, with icons only when
  /// [compact].
  List<Widget> _section(
    BuildContext context,
    Oito2SidebarSection section,
    int? index,
    bool compact,
  ) {
    final spacing = Oito2SpacingTheme.of(context);
    final title = section.title;
    final expanded = _isExpanded(section, index);
    return [
      if (title != null && !compact)
        _SectionTitle(
          section: section,
          expanded: expanded,
          onToggle: section.collapsible ? () => _toggle(section, index) : null,
        )
      else if (index != null && index > 0)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.xs,
          ),
          child: const Divider(height: 1),
        ),
      if (expanded)
        for (final item in section.items)
          _SidebarEntry(
            item: item,
            selected: item.id == widget.selected,
            compact: compact,
            onTap: () {
              final scope = _scope;
              if (scope != null && scope.inDrawer) scope.closeDrawer();
              widget.onSelected(item.id);
            },
          ),
    ];
  }
}

/// Provides the color of the [Oito2Sidebar] to its entries, which keep
/// their text readable over the selection tint on it.
class _SidebarColor extends InheritedWidget {
  const _SidebarColor({required this.color, required super.child});

  final Color color;

  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SidebarColor>()?.color;

  @override
  bool updateShouldNotify(_SidebarColor oldWidget) => color != oldWidget.color;
}

/// The small title of a sidebar section, with its "+" button.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.section,
    required this.expanded,
    required this.onToggle,
  });

  final Oito2SidebarSection section;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = Oito2SpacingTheme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final title = section.title!;
    final style = theme.textTheme.labelSmall?.copyWith(color: color);
    Widget label = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Oito2Spacing.xxs,
      children: [
        Flexible(
          child: CutTextTooltip(
            message: title,
            child: Text(title, style: style, overflow: TextOverflow.ellipsis),
          ),
        ),
        if (onToggle != null)
          Icon(
            expanded ? LucideIcons.chevron_down : LucideIcons.chevron_right,
            size: Oito2Typography.captionSize,
            color: color,
          ),
      ],
    );
    final toggle = onToggle;
    if (toggle != null) {
      final radius = Oito2ShapeTheme.of(context).xsAll;
      label = Semantics(
        button: true,
        expanded: expanded,
        label: title,
        excludeSemantics: true,
        onTap: toggle,
        child: Oito2FocusBorder(
          borderRadius: radius,
          child: InkWell(
            mouseCursor: WidgetStateMouseCursor.clickable,
            borderRadius: radius,
            onTap: toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Oito2Spacing.xxs,
                vertical: Oito2Spacing.xxs,
              ),
              child: label,
            ),
          ),
        ),
      );
    } else {
      label = Semantics(header: true, child: label);
    }
    final onAdd = section.onAdd;
    final addLabel =
        section.addTooltip ?? Oito2Localizations.of(context).addTo(title);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: spacing.md - Oito2Spacing.xxs,
        end: spacing.sm,
        top: spacing.md,
        bottom: spacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: label,
            ),
          ),
          if (onAdd != null)
            IconButton(
              icon: const Icon(LucideIcons.plus),
              iconSize: Oito2Sizes.iconSize,
              tooltip: addLabel,
              visualDensity: padsTapTargets(context)
                  ? null
                  : VisualDensity.compact,
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}

/// An entry of an [Oito2Sidebar]: a row with the icon and the label, or
/// only the icon when [compact].
class _SidebarEntry extends StatelessWidget {
  const _SidebarEntry({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final Oito2SidebarItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = Oito2SpacingTheme.of(context);
    final shape = Oito2ShapeTheme.of(context);
    final height = padsTapTargets(context)
        ? Oito2Sizes.minTouchTarget
        : Oito2Layout.sidebarItemHeight;
    final count = item.count ?? 0;
    final countText = count > 0 ? formatInteger(context, count) : null;

    Widget content(Color? accent) {
      Widget icon = IconTheme.merge(
        data: IconThemeData(
          color: accent ?? scheme.onSurfaceVariant,
          size: Oito2Sizes.iconSizeLarge,
        ),
        child: selected ? item.selectedIcon ?? item.icon : item.icon,
      );
      if (compact && countText != null) {
        icon = Badge(label: Text(countText), child: icon);
      }
      if (compact) return Center(child: icon);
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.md),
        child: Row(
          spacing: spacing.md,
          children: [
            icon,
            Expanded(
              child: CutTextTooltip(
                message: item.label,
                child: Text(
                  item.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: accent ?? scheme.onSurface,
                    fontWeight: selected
                        ? Oito2Typography.emphasisWeight
                        : null,
                  ),
                ),
              ),
            ),
            if (countText != null)
              Text(
                countText,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent ?? scheme.onSurfaceVariant,
                  fontFeatures: Oito2Typography.tabularFigures,
                ),
              ),
            ?item.trailing,
          ],
        ),
      );
    }

    Widget entry = NavigationPill(
      selected: selected,
      colors: _selectionColors(context),
      borderRadius: shape.sAll,
      onTap: onTap,
      height: height,
      builder: (context, accent) => content(accent),
    );
    if (compact) {
      entry = Tooltip(message: item.tooltip ?? item.label, child: entry);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      value: countText,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: Oito2Spacing.xxs,
        ),
        child: entry,
      ),
    );
  }
}

/// The button that hides and shows an [Oito2Sidebar], for the start of the
/// frame bar; its tooltip says what a press does.
class Oito2SidebarToggleButton extends StatelessWidget {
  /// Creates the toggle of a sidebar that is [collapsed] or not.
  ///
  /// Inside an [Oito2SidebarScaffold], leave out both parameters: the
  /// button then follows and toggles the sidebar of the scaffold.
  const Oito2SidebarToggleButton({super.key, this.collapsed, this.onPressed});

  /// Whether the sidebar is collapsed or hidden; when null, the state of
  /// the closest [Oito2SidebarScaffold], or false without one.
  final bool? collapsed;

  /// Called on a press; when null, the button toggles the sidebar of the
  /// closest [Oito2SidebarScaffold], or is disabled without one.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = Oito2Localizations.of(context);
    final scaffold = Oito2SidebarScaffold.maybeOf(context);
    final collapsed =
        this.collapsed ?? (scaffold != null && !scaffold.isSidebarShown);
    final toggles = onPressed == null && scaffold != null;
    return IconButton(
      focusNode: toggles ? scaffold._toggleFocusNode : null,
      icon: Icon(
        collapsed ? LucideIcons.panel_left_open : LucideIcons.panel_left_close,
      ),
      tooltip: collapsed ? strings.showSidebar : strings.hideSidebar,
      onPressed: toggles ? scaffold._toggleAction : onPressed,
    );
  }
}

/// Returns the selection colors of the sidebar items over the sidebar's
/// own background, or over the frame of the theme's [Oito2ChromeColors]
/// when it has none, where they equal the chrome selection.
Oito2SelectionColors _selectionColors(BuildContext context) {
  final chrome = chromeColorsOf(context);
  return selectionColorsOf(context, _SidebarColor.of(context) ?? chrome.frame);
}

/// Tells an [Oito2Sidebar] how its [Oito2SidebarScaffold] shows it.
class _SidebarScope extends InheritedWidget {
  const _SidebarScope({
    required this.inDrawer,
    required this.expanded,
    required this.closeDrawer,
    required super.child,
  });

  /// Whether the sidebar is in the drawer.
  final bool inDrawer;

  /// Whether each collapsible section shows its entries.
  final Map<(String, int), bool> expanded;

  /// Closes the drawer.
  final VoidCallback closeDrawer;

  static _SidebarScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SidebarScope>();

  @override
  bool updateShouldNotify(_SidebarScope oldWidget) =>
      inDrawer != oldWidget.inDrawer;
}

/// Rebuilds the widgets that read an [Oito2SidebarScaffoldState] when the
/// form or the state of its sidebar changes.
class _SidebarScaffoldScope extends InheritedWidget {
  const _SidebarScaffoldScope({
    required this.state,
    required this.isDrawer,
    required this.shown,
    required this.canToggle,
    required super.child,
  });

  final Oito2SidebarScaffoldState state;
  final bool isDrawer;
  final bool shown;
  final bool canToggle;

  @override
  bool updateShouldNotify(_SidebarScaffoldScope oldWidget) =>
      isDrawer != oldWidget.isDrawer ||
      shown != oldWidget.shown ||
      canToggle != oldWidget.canToggle;
}

/// A [Scaffold] with an [Oito2Sidebar] beside its [body], which becomes a
/// drawer over the content in windows narrower than
/// [Oito2Layout.drawerBreakpoint] and on touch platforms.
///
/// Put an [Oito2SidebarToggleButton] without parameters in the [appBar]:
/// it collapses and expands the sidebar through [onCollapsedChanged], or
/// opens the drawer. The drawer is [Oito2Layout.drawerWidth] wide and
/// shows the whole sidebar. Choosing an entry closes it, as do Escape and
/// a click outside, and the focus then returns to the toggle button. When
/// the window gets wide enough, the drawer closes and the sidebar comes
/// back as the user left it, whole or collapsed, with the same sections
/// open.
class Oito2SidebarScaffold extends StatefulWidget {
  /// Creates a scaffold with a sidebar.
  const Oito2SidebarScaffold({
    super.key,
    required this.sidebar,
    required this.body,
    this.onCollapsedChanged,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.drawer,
  });

  /// The sidebar; its [Oito2Sidebar.collapsed] and [Oito2Sidebar.width]
  /// apply while it is beside the body.
  final Oito2Sidebar sidebar;

  /// The content beside the sidebar.
  final Widget body;

  /// Called with the requested state when the user collapses or expands
  /// the sidebar; the toggle button is disabled beside the body when null.
  final ValueChanged<bool>? onCollapsedChanged;

  /// The bar above the sidebar and the body, such as an
  /// `Oito2WindowTitleBar`.
  final PreferredSizeWidget? appBar;

  /// The bar below the sidebar and the body, such as an `Oito2StatusBar`.
  final Widget? bottomNavigationBar;

  /// The color behind the sidebar and the body; the frame color of
  /// [Oito2ChromeColors] when null.
  final Color? backgroundColor;

  /// Whether the sidebar is in a drawer; by the window width and the
  /// platform when null.
  final bool? drawer;

  /// Returns the state of the closest scaffold above [context], or null
  /// without one, and rebuilds [context] when the sidebar changes form or
  /// state.
  static Oito2SidebarScaffoldState? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SidebarScaffoldScope>()
      ?.state;

  /// Returns the state of the closest scaffold above [context], as
  /// [maybeOf] does.
  ///
  /// Throws an [AssertionError] in debug mode when there is none.
  static Oito2SidebarScaffoldState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No Oito2SidebarScaffold found in this context.');
    return state!;
  }

  @override
  State<Oito2SidebarScaffold> createState() => Oito2SidebarScaffoldState();
}

/// The state of an [Oito2SidebarScaffold], which opens and closes its
/// drawer.
class Oito2SidebarScaffoldState extends State<Oito2SidebarScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _toggleFocusNode = FocusNode(debugLabel: 'Sidebar toggle');
  final Map<(String, int), bool> _expanded = {};

  /// The node that had the focus when the drawer opened.
  FocusNode? _previousFocus;
  bool _isDrawer = false;
  bool _isDrawerOpen = false;

  /// Whether the sidebar is in a drawer.
  bool get isDrawer => _isDrawer;

  /// Whether the drawer is open.
  bool get isDrawerOpen => _isDrawerOpen;

  /// Whether the whole sidebar shows, beside the body or in the open
  /// drawer.
  bool get isSidebarShown =>
      _isDrawer ? _isDrawerOpen : !widget.sidebar.collapsed;

  /// What the toggle button does, or null when it can't do anything.
  VoidCallback? get _toggleAction =>
      _isDrawer || widget.onCollapsedChanged != null ? toggle : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateForm();
  }

  @override
  void didUpdateWidget(Oito2SidebarScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateForm();
  }

  @override
  void dispose() {
    _toggleFocusNode.dispose();
    super.dispose();
  }

  /// Picks the form of the sidebar, closing an open drawer after the frame
  /// when the sidebar goes back beside the body.
  void _updateForm() {
    _isDrawer =
        widget.drawer ??
        (padsTapTargets(context) ||
            MediaQuery.sizeOf(context).width < Oito2Layout.drawerBreakpoint);
    if (_isDrawer || !_isDrawerOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isDrawer) closeDrawer();
    });
  }

  /// Opens the drawer; does nothing while the sidebar is beside the body.
  void openDrawer() {
    if (_isDrawer) _scaffoldKey.currentState?.openDrawer();
  }

  /// Closes the drawer, when it is open.
  void closeDrawer() => _scaffoldKey.currentState?.closeDrawer();

  /// Opens or closes the drawer, or asks
  /// [Oito2SidebarScaffold.onCollapsedChanged] to collapse or expand the
  /// sidebar beside the body.
  void toggle() {
    if (!_isDrawer) {
      widget.onCollapsedChanged?.call(!widget.sidebar.collapsed);
    } else if (_isDrawerOpen) {
      closeDrawer();
    } else {
      openDrawer();
    }
  }

  /// Follows the drawer: once it closes, the focus goes back to the toggle
  /// button or, without one, to where it was.
  void _onDrawerChanged(bool open) {
    if (open == _isDrawerOpen) return;
    setState(() => _isDrawerOpen = open);
    if (open) {
      _previousFocus = FocusManager.instance.primaryFocus;
      return;
    }
    final previous = _previousFocus;
    _previousFocus = null;
    if (_toggleFocusNode.context != null) {
      _toggleFocusNode.requestFocus();
    } else if (previous?.context != null) {
      previous!.requestFocus();
    }
  }

  /// Returns the sidebar for the drawer or for its place beside the body.
  Widget _sidebar({required bool inDrawer}) => _SidebarScope(
    inDrawer: inDrawer,
    expanded: _expanded,
    closeDrawer: closeDrawer,
    child: widget.sidebar,
  );

  @override
  Widget build(BuildContext context) {
    final background =
        widget.backgroundColor ?? Oito2ChromeColors.maybeOf(context)?.frame;
    // The drawer stays until it is told to close, and only then does the
    // sidebar go back beside the body, so it is never built twice.
    final drawer = _isDrawer || _isDrawerOpen;
    return _SidebarScaffoldScope(
      state: this,
      isDrawer: _isDrawer,
      shown: isSidebarShown,
      canToggle: _toggleAction != null,
      child: CallbackShortcuts(
        bindings: {
          if (_isDrawerOpen)
            const SingleActivator(LogicalKeyboardKey.escape): closeDrawer,
        },
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: background,
          appBar: widget.appBar,
          bottomNavigationBar: widget.bottomNavigationBar,
          onDrawerChanged: _onDrawerChanged,
          drawer: drawer
              ? Drawer(
                  width: Oito2Layout.drawerWidth,
                  backgroundColor: widget.sidebar.backgroundColor ?? background,
                  child: SafeArea(child: _sidebar(inDrawer: true)),
                )
              : null,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!drawer) _sidebar(inDrawer: false),
              Expanded(key: const ValueKey('body'), child: widget.body),
            ],
          ),
        ),
      ),
    );
  }
}
