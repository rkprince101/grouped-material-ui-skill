import 'package:flutter/material.dart';

import 'motion.dart';
import 'pieces.dart';
import 'tokens.dart';

/// A tablet held sideways, or a desktop window as large: pages use both halves
/// of the screen and the navigation stands on the right edge.
bool isWide(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= 900 &&
      size.width > size.height &&
      size.shortestSide >= 600;
}

/// Something a page offers beside the navigation: in the dock above the bar on
/// a phone, at the top of the rail sideways.
class PageAction {
  const PageAction({
    required this.label,
    required this.onTap,
    this.icon,
    this.selected,
    this.primary = false,
    this.flex = 1,
  });

  /// One or two short words: sideways it has 68dp to stand in.
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  /// Set when it is one of a choice (which timer); null when it only acts.
  final bool? selected;

  /// The page's main action, on the primary container.
  final bool primary;

  /// Its share of the dock's width.
  final int flex;
}

class ShellPage {
  const ShellPage({
    required this.label,
    required this.icon,
    required this.builder,
    this.selectedIcon,
    this.actions = const [],
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final WidgetBuilder builder;

  /// At most three; they are the dock.
  final List<PageAction> actions;
}

/// Room a scrolling page leaves at its foot, so the last card clears the bar.
class ShellInset extends InheritedWidget {
  const ShellInset({required this.bottom, required super.child, super.key});

  final double bottom;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellInset>()?.bottom ??
      Dimens.space24;

  @override
  bool updateShouldNotify(ShellInset old) => old.bottom != bottom;
}

/// The app's frame: pages that stay alive, and a bar that floats over them.
///
/// Up to four pages sit in the bar. With more, the first three do and More
/// opens the rest as a second row of the same group. The bar slides away when
/// a list is dragged down, returns when it is dragged up, and hides while the
/// keyboard is open. Sideways on a tablet it is a rail on the right.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.pages,
    required this.index,
    required this.onSelect,
    super.key,
  });

  final List<ShellPage> pages;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _more = false;
  bool _shown = true;
  double _drag = 0;
  final _seen = <int>{};

  int get _inBar => widget.pages.length > 4 ? 3 : widget.pages.length;

  void _select(int index) {
    setState(() {
      _more = false;
      _shown = true;
    });
    if (index != widget.index) widget.onSelect(index);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final moved = switch (n) {
      ScrollUpdateNotification(:final dragDetails?, :final scrollDelta?)
          when dragDetails.delta != Offset.zero =>
        scrollDelta,
      OverscrollNotification(:final overscroll, dragDetails: _?) => overscroll,
      _ => 0.0,
    };
    if (moved == 0) return false;
    _drag = _drag.sign == moved.sign ? _drag + moved : moved;
    // A touch slop's worth, so a wobble does nothing.
    if (_drag.abs() > 18 && _shown == _drag > 0) {
      setState(() => _shown = _drag < 0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    _seen.add(widget.index);
    final page = widget.pages[widget.index];
    final wide = isWide(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final show = !keyboard && (_shown || _more);
    final system = MediaQuery.viewPaddingOf(context).bottom;
    final dock = page.actions.isEmpty
        ? 0.0
        : Dimens.pieceHeight + Dimens.groupGap;
    final bar = Dimens.barHeight + Dimens.space8 + dock;

    final pages = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ShellInset(
        bottom: system + Dimens.space24 + (wide ? 0 : bar),
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, p) in widget.pages.indexed)
              if (_seen.contains(i)) _Tab(active: i == widget.index, child: Builder(builder: p.builder)),
          ],
        ),
      ),
    );

    final theme = Theme.of(context);
    return PopScope(
      // Back closes More, then goes home, then leaves.
      canPop: !_more && widget.index == 0,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        _more ? setState(() => _more = false) : _select(0);
      },
      child: Theme(
        // Messages float above the bar, not over it.
        data: theme.copyWith(
          snackBarTheme: theme.snackBarTheme.copyWith(
            insetPadding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              Dimens.space8 +
                  (!wide && show
                      ? bar + (_more ? Dimens.barHeight + Dimens.groupGap : 0)
                      : 0),
            ),
          ),
        ),
        child: Scaffold(
          body: wide
              ? Row(
                  children: [
                    Expanded(
                      child: SafeArea(right: false, bottom: false, child: pages),
                    ),
                    _Rail(
                      pages: widget.pages,
                      inBar: _inBar,
                      index: widget.index,
                      more: _more,
                      onSelect: _select,
                      onMore: () => setState(() => _more = !_more),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: SafeArea(
                        bottom: false,
                        child: RepaintBoundary(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: pages,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_more)
                      Positioned.fill(
                        child: Semantics(
                          label: 'Close',
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _more = false),
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedSlide(
                        duration: Motion.of(context, Motion.bar),
                        curve: Curves.easeInOutCubic,
                        offset: show ? Offset.zero : const Offset(0, 1),
                        child: IgnorePointer(
                          ignoring: !show,
                          child: RepaintBoundary(
                            child: _Bar(
                              pages: widget.pages,
                              inBar: _inBar,
                              index: widget.index,
                              more: _more,
                              onSelect: _select,
                              onMore: () => setState(() => _more = !_more),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Changing page is a quick cross-fade, and each keeps its place.
class _Tab extends StatelessWidget {
  const _Tab({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !active,
    child: ExcludeSemantics(
      excluding: !active,
      child: ExcludeFocus(
        excluding: !active,
        // The fade is outside the TickerMode: inside, a page that is left
        // would stop its own fade and stay on top of the next one.
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: Motion.of(context, const Duration(milliseconds: 220)),
          child: TickerMode(enabled: active, child: child),
        ),
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.pages,
    required this.inBar,
    required this.index,
    required this.more,
    required this.onSelect,
    required this.onMore,
  });

  final List<ShellPage> pages;
  final int inBar;
  final int index;
  final bool more;
  final ValueChanged<int> onSelect;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final actions = pages[index].actions;
    final docked = actions.isNotEmpty;
    final duration = Motion.of(context, Motion.bar);

    Widget row(List<Widget> tabs, RoundedRectangleBorder shape) => Material(
      color: scheme.surfaceContainer,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: Dimens.barHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [for (final t in tabs) Expanded(child: t)]),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewPaddingOf(context).bottom + 8,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Dimens.barMaxWidth),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: duration,
                child: !docked
                    ? const SizedBox.shrink()
                    : Padding(
                        key: ValueKey(index),
                        padding: const EdgeInsets.only(bottom: Dimens.groupGap),
                        child: PieceRow(
                          flex: [for (final a in actions) a.flex],
                          children: [
                            for (final (i, a) in actions.indexed)
                              (_) => PieceButton(
                                shape: pieceShape(
                                  before: i > 0,
                                  after: i < actions.length - 1,
                                  below: true,
                                ),
                                label: a.label,
                                icon: a.icon,
                                selected: a.selected,
                                color: a.primary || (a.selected ?? false)
                                    ? scheme.primaryContainer
                                    : scheme.surfaceContainer,
                                ink: a.primary
                                    ? scheme.onPrimaryContainer
                                    : null,
                                onTap: a.onTap,
                              ),
                          ],
                        ),
                      ),
              ),
              AnimatedSize(
                duration: duration,
                curve: Curves.fastOutSlowIn,
                alignment: Alignment.bottomCenter,
                child: !more
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Dimens.groupGap),
                        child: row([
                          for (var i = inBar; i < pages.length; i++)
                            NavTab(
                              label: pages[i].label,
                              icon: pages[i].icon,
                              selectedIcon: pages[i].selectedIcon,
                              selected: i == index,
                              onTap: () => onSelect(i),
                            ),
                        ], pieceShape(above: docked, below: true)),
                      ),
              ),
              row([
                for (var i = 0; i < inBar; i++)
                  NavTab(
                    label: pages[i].label,
                    icon: pages[i].icon,
                    selectedIcon: pages[i].selectedIcon,
                    selected: i == index && !more,
                    onTap: () => onSelect(i),
                  ),
                if (pages.length > inBar)
                  NavTab(
                    label: 'More',
                    icon: Icons.tune_rounded,
                    selected: more || index >= inBar,
                    expanded: more,
                    onTap: onMore,
                  ),
              ], pieceShape(above: docked || more)),
            ],
          ),
        ),
      ),
    );
  }
}

/// One place in the navigation: a 64 x 32 pill behind the icon when selected,
/// the label always shown.
class NavTab extends StatelessWidget {
  const NavTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.selectedIcon,
    this.expanded,
    super.key,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final bool selected;
  final bool? expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      expanded: expanded,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          Haptics.selection();
          onTap();
        },
        borderRadius: BorderRadius.circular(Dimens.outer),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: Motion.of(context, Motion.quick),
              width: 64,
              height: 32,
              decoration: ShapeDecoration(
                color: selected
                    ? scheme.primaryContainer
                    : scheme.primaryContainer.withValues(alpha: 0),
                shape: const StadiumBorder(),
              ),
              child: Icon(
                selected ? selectedIcon ?? icon : icon,
                size: Dimens.icon,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Dimens.space4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: selected ? AppType.captionStrong : AppType.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar turned upright: the page's actions at the top right, the pages at
/// the bottom right, under the thumb.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.pages,
    required this.inBar,
    required this.index,
    required this.more,
    required this.onSelect,
    required this.onMore,
  });

  final List<ShellPage> pages;
  final int inBar;
  final int index;
  final bool more;
  final ValueChanged<int> onSelect;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final actions = pages[index].actions;
    final shown = [
      if (more)
        for (var i = inBar; i < pages.length; i++) i,
      for (var i = 0; i < inBar; i++) i,
    ];
    return SafeArea(
      left: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
        child: SizedBox(
          width: Dimens.railPiece,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: LayoutBuilder(
              builder: (context, box) {
                final tabs = shown.length + (pages.length > inBar ? 1 : 0);
                final tab = ((box.maxHeight) / tabs).clamp(48.0, 68.0);
                // On a short window the actions step aside for More.
                final room = box.maxHeight - tabs * tab;
                final showActions =
                    room >
                    actions.fold(24.0, (h, a) => h + (a.icon == null ? 114 : 70));
                return Column(
                  children: [
                    if (showActions)
                      for (final (i, a) in actions.indexed) ...[
                        if (i > 0) const SizedBox(height: Dimens.groupGap),
                        _RailAction(
                          action: a,
                          shape: stackedShape(i, actions.length),
                        ),
                      ],
                    const Spacer(),
                    Material(
                      color: scheme.surfaceContainer,
                      shape: stackedShape(0, 1),
                      clipBehavior: Clip.antiAlias,
                      child: AnimatedSize(
                        duration: Motion.of(context, Motion.bar),
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final i in shown)
                              SizedBox(
                                height: tab,
                                width: Dimens.railPiece,
                                child: NavTab(
                                  label: pages[i].label,
                                  icon: pages[i].icon,
                                  selectedIcon: pages[i].selectedIcon,
                                  selected: i == index,
                                  onTap: () => onSelect(i),
                                ),
                              ),
                            if (pages.length > inBar)
                              SizedBox(
                                height: tab,
                                width: Dimens.railPiece,
                                child: NavTab(
                                  label: 'More',
                                  icon: Icons.tune_rounded,
                                  selected: !more && index >= inBar,
                                  expanded: more,
                                  onTap: onMore,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RailAction extends StatelessWidget {
  const _RailAction({required this.action, required this.shape});

  final PageAction action;
  final RoundedRectangleBorder shape;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lit = action.selected ?? action.primary;
    final color = lit ? scheme.primaryContainer : scheme.surfaceContainer;
    final ink = lit ? scheme.onPrimaryContainer : scheme.onSurface;
    if (action.icon == null) {
      // A word alone stands upright, reading from bottom to top.
      return Semantics(
        button: true,
        selected: action.selected,
        label: action.label,
        onTap: action.onTap,
        excludeSemantics: true,
        child: Material(
          color: color,
          shape: chosenShape(shape, chosen: action.selected ?? false),
          animationDuration: Motion.of(context, Motion.medium),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Haptics.selection();
              action.onTap();
            },
            child: SizedBox(
              width: 56,
              height: 112,
              child: RotatedBox(
                quarterTurns: 3,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      action.label,
                      style: AppType.label.copyWith(color: ink),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 68,
      child: PieceButton(
        shape: shape,
        label: action.label,
        icon: action.icon,
        iconAbove: true,
        minHeight: 68,
        selected: action.selected,
        color: color,
        ink: ink,
        onTap: action.onTap,
      ),
    );
  }
}

/// A page's content in one column on a phone, two panes sideways: the first
/// leads, the second supports it.
class TwoPane extends StatelessWidget {
  const TwoPane({
    required this.lead,
    required this.support,
    this.leadFlex = 5,
    this.supportFlex = 4,
    super.key,
  });

  final List<Widget> lead;
  final List<Widget> support;
  final int leadFlex;
  final int supportFlex;

  @override
  Widget build(BuildContext context) {
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    if (!isWide(context)) return column([...lead, ...support]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: leadFlex, child: column(lead)),
        const SizedBox(width: Dimens.space32),
        Expanded(flex: supportFlex, child: column(support)),
      ],
    );
  }
}
