import 'package:flutter/material.dart';

import 'motion.dart';
import 'palette.dart';
import 'pieces.dart';
import 'tokens.dart';

/// The top of a page: its name at 28, its actions as 48dp round buttons beside
/// it and, only where there is one, a quiet line under it.
class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: Dimens.touchTarget,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      header: true,
                      // Scales down rather than breaking mid-word.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(title, maxLines: 1, style: AppType.screenTitle),
                      ),
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppType.label.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[
            const SizedBox(width: Dimens.space8),
            action,
          ],
        ],
      ),
    );
  }
}

/// A round action beside a title.
class HeaderAction extends StatelessWidget {
  const HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.primary = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: Dimens.icon),
      style: IconButton.styleFrom(
        backgroundColor: primary ? scheme.primary : scheme.surfaceContainerHigh,
        foregroundColor: primary ? scheme.onPrimary : scheme.onSurface,
        fixedSize: const Size.square(Dimens.touchTarget),
        shape: const CircleBorder(),
      ),
    );
  }
}

/// The header above a group: 20 above it (none for the [first]), 8 below.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {this.trailing, this.first = false, super.key});

  final String text;
  final Widget? trailing;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(4, first ? 0 : Dimens.space20, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: AppType.cardTitle),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A card that stands alone. [color] lifts the one highlight on a page.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(Dimens.space16),
    this.onTap,
    super.key,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
    borderRadius: BorderRadius.circular(Dimens.outer),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// A rounded square holding an icon.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    this.background,
    this.ink,
    this.size = Dimens.tile,
    super.key,
  });

  final IconData icon;
  final Color? background;
  final Color? ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: Motion.of(context, Motion.medium),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * .32),
      ),
      child: Icon(icon, size: size * .5, color: ink ?? scheme.onPrimaryContainer),
    );
  }
}

/// The round tick that blooms into a cookie when something is done: the
/// design's one flourish, kept for finishing things.
class CookieTick extends StatelessWidget {
  const CookieTick({
    required this.done,
    required this.label,
    required this.onTap,
    this.color,
    this.on,
    this.size = Dimens.tick,
    super.key,
  });

  final bool done;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color ?? scheme.primary;
    return Semantics(
      // A control of its own, not part of the row it sits in.
      container: true,
      checked: done,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap == null
            ? null
            : () {
                done ? Haptics.tap() : Haptics.success();
                onTap!();
              },
        radius: Dimens.touchTarget / 2,
        child: SizedBox.square(
          dimension: Dimens.touchTarget,
          child: Center(
            child: SpringPop(
              trigger: done,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: done ? 1 : 0),
                duration: Motion.of(context, Motion.standard),
                curve: Motion.enter,
                builder: (context, t, _) => Container(
                  width: size,
                  height: size,
                  decoration: ShapeDecoration(
                    color: fill.withValues(alpha: t),
                    shape: CookieBorder(
                      morph: t,
                      side: BorderSide(color: fill, width: 2 * (1 - t)),
                    ),
                  ),
                  child: Opacity(
                    opacity: t,
                    child: Icon(
                      Icons.check_rounded,
                      size: size * .56,
                      color: on ?? scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row for something with a colour of its own that can be done: its tile,
/// name and state, and a tick. It fills with its colour as it gets done.
class ItemRow extends StatelessWidget implements GroupPiece {
  const ItemRow({
    required this.hue,
    required this.icon,
    required this.title,
    required this.status,
    required this.progress,
    required this.onTick,
    this.onTap,
    super.key,
  });

  final double hue;
  final IconData icon;
  final String title;
  final String status;

  /// 0 open, 1 done, between partly done.
  final double progress;
  final VoidCallback? onTick;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => shaped(context, stackedShape(0, 1));

  @override
  Widget shaped(BuildContext context, RoundedRectangleBorder shape) {
    final scheme = Theme.of(context).colorScheme;
    final c = ItemColors.of(context, hue);
    final done = progress >= 1;
    final open = progress <= 0;
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedFractionallySizedBox(
                duration: Motion.of(context, Motion.standard),
                curve: Motion.move,
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress.clamp(0.0, 1.0),
                child: ColoredBox(color: done ? c.mid : c.soft),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Dimens.itemRowHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconTile(
                      icon: icon,
                      background: done
                          ? c.solid
                          : open
                          ? c.soft
                          : c.mid,
                      ink: done ? c.on : c.ink,
                    ),
                    const SizedBox(width: Dimens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.cardTitle.copyWith(
                              color: done ? c.ink : scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            status,
                            style: AppType.supporting.copyWith(
                              color: open ? scheme.onSurfaceVariant : c.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Dimens.space12),
                    CookieTick(
                      done: done,
                      label: done ? '$title, done' : 'Mark $title done',
                      onTap: onTick,
                      color: c.solid,
                      on: c.on,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Progress as one segment a thing, each in its own colour.
class ScoreBar extends StatelessWidget {
  const ScoreBar({required this.parts, super.key});

  /// Colour and share done (0 to 1), one a segment.
  final List<(Color, double)> parts;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Row(
      children: [
        for (final (i, (color, share)) in parts.indexed) ...[
          if (i > 0) const SizedBox(width: Dimens.space4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimens.scoreBar / 2),
              child: ColoredBox(
                color: track,
                child: SizedBox(
                  height: Dimens.scoreBar,
                  child: AnimatedFractionallySizedBox(
                    duration: Motion.of(context, Motion.slow),
                    curve: Motion.move,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: share.clamp(0.0, 1.0),
                    child: ColoredBox(color: color),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// An empty page: what belongs here and the one thing to do about it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.icon,
    this.art,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final IconData? icon;

  /// The app's own character or drawing, in place of [icon].
  final Widget? art;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    child: Column(
      children: [
        art ??
            IconTile(icon: icon ?? Icons.inbox_rounded, size: 72),
        const SizedBox(height: Dimens.space16),
        Text(title, textAlign: TextAlign.center, style: AppType.title),
        const SizedBox(height: Dimens.space8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppType.supporting.copyWith(
            height: 1.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 24), action!],
      ],
    ),
  );
}
