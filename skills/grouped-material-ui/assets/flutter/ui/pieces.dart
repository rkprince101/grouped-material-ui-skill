import 'package:flutter/material.dart';

import 'motion.dart';
import 'tokens.dart';

/// Rows of one list as separate cards 2dp apart, round on the outside of the
/// group and tight between. Never a divider line.
class Group extends StatelessWidget {
  const Group({required this.children, this.color, super.key});

  final List<Widget> children;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) const SizedBox(height: Dimens.groupGap),
        // A row that draws its own surface is told its shape instead.
        child is GroupPiece
            ? child.shaped(context, stackedShape(i, children.length))
            : Material(
                color:
                    color ??
                    Theme.of(context).colorScheme.surfaceContainerLowest,
                shape: stackedShape(i, children.length),
                clipBehavior: Clip.antiAlias,
                child: child,
              ),
      ],
    ],
  );
}

/// A child of [Group] that draws its own surface: a row that fills with colour
/// when done, or takes the chosen shape.
abstract interface class GroupPiece implements Widget {
  Widget shaped(BuildContext context, RoundedRectangleBorder shape);
}

/// A title, an optional line under it, and something on the right. The whole
/// row is the target.
class GroupRow extends StatelessWidget implements GroupPiece {
  const GroupRow({
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.value,
    this.trailing,
    this.chevron = false,
    this.selected = false,
    this.titleColor,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;

  /// Quiet text on the right ("Monday").
  final String? value;
  final Widget? trailing;
  final bool chevron;

  /// The row whose detail is open beside the list.
  final bool selected;
  final Color? titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => shaped(context, stackedShape(0, 1));

  @override
  Widget shaped(BuildContext context, RoundedRectangleBorder shape) {
    final scheme = Theme.of(context).colorScheme;
    final ink = selected
        ? scheme.onPrimaryContainer
        : titleColor ?? scheme.onSurface;
    final quiet = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected ? true : null,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerLowest,
        shape: chosenShape(shape, chosen: selected),
        animationDuration: Motion.of(context, Motion.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Dimens.pieceHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimens.space16,
                vertical: Dimens.space12,
              ),
              child: Row(
                children: [
                  if (leading != null || icon != null) ...[
                    leading ?? Icon(icon, size: Dimens.icon, color: ink),
                    const SizedBox(width: Dimens.space12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppType.cardTitle.copyWith(color: ink)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: AppType.supporting.copyWith(color: quiet),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(width: Dimens.space12),
                    Text(value!, style: AppType.supporting.copyWith(color: quiet)),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(width: Dimens.space12),
                    trailing!,
                  ],
                  if (chevron) ...[
                    const SizedBox(width: Dimens.space4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: Dimens.iconSmall,
                      color: quiet,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A form field as a card of the group: its label inside, no outline.
class GroupField extends StatelessWidget {
  const GroupField({
    required this.label,
    this.controller,
    this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final int minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Dimens.space16,
      Dimens.space8,
      Dimens.space16,
      Dimens.space4,
    ),
    child: TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: AppType.body,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: Dimens.space8),
      ),
    ),
  );
}

class Choice<T> {
  const Choice(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// The one way to choose from a few: connected pieces, 2dp apart. The chosen
/// piece takes the primary container and changes shape.
///
/// [columns] pieces to a row (all in one row when null); a short last row
/// leaves empty cells, so every piece keeps the same width.
class ChoiceGrid<T> extends StatelessWidget {
  const ChoiceGrid({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.columns,
    this.iconAbove = false,
    super.key,
  });

  final List<Choice<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final int? columns;
  final bool iconAbove;

  @override
  Widget build(BuildContext context) {
    final perRow = (columns ?? options.length).clamp(1, options.length);
    final rows = (options.length / perRow).ceil();
    bool has(int r, int c) =>
        r >= 0 && c >= 0 && c < perRow && r * perRow + c < options.length;

    return Column(
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) const SizedBox(height: Dimens.groupGap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < perRow; c++) ...[
                  if (c > 0) const SizedBox(width: Dimens.groupGap),
                  Expanded(
                    child: has(r, c)
                        ? _piece(
                            context,
                            options[r * perRow + c],
                            pieceShape(
                              above: has(r - 1, c),
                              below: has(r + 1, c),
                              before: has(r, c - 1),
                              after: has(r, c + 1),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _piece(
    BuildContext context,
    Choice<T> option,
    RoundedRectangleBorder shape,
  ) {
    final chosen = option.value == selected;
    return PieceButton(
      shape: shape,
      selected: chosen,
      label: option.label,
      icon: option.icon,
      iconAbove: iconAbove,
      minHeight: Dimens.touchTarget,
      onTap: () => onSelected(option.value),
    );
  }
}

/// One piece of a group that can be pressed. With [selected] it is one of
/// several choices and changes shape; without, it only acts and keeps its
/// shape.
class PieceButton extends StatelessWidget {
  const PieceButton({
    required this.shape,
    required this.label,
    required this.onTap,
    this.icon,
    this.iconAbove = false,
    this.iconOnly = false,
    this.selected,
    this.color,
    this.ink,
    this.minHeight = Dimens.pieceHeight,
    super.key,
  });

  final RoundedRectangleBorder shape;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool iconAbove;
  final bool iconOnly;
  final bool? selected;
  final Color? color;
  final Color? ink;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chosen = selected ?? false;
    final enabled = onTap != null;
    final ink = !enabled
        ? scheme.onSurface.withValues(alpha: .38)
        : this.ink ?? (chosen ? scheme.onPrimaryContainer : scheme.onSurface);
    final mark = icon == null
        ? null
        : Icon(icon, size: iconOnly ? Dimens.icon : Dimens.iconChip, color: ink);
    final words = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppType.label.copyWith(color: ink),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: selected != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color:
            color ??
            (chosen ? scheme.primaryContainer : scheme.surfaceContainerHigh),
        shape: chosenShape(shape, chosen: chosen),
        animationDuration: Motion.of(context, Motion.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled
              ? () {
                  if (!chosen) Haptics.selection();
                  onTap!();
                }
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimens.space12,
                vertical: Dimens.space8,
              ),
              child: Center(
                child: iconOnly && mark != null
                    ? mark
                    : mark == null
                    ? words
                    : Flex(
                        direction: iconAbove ? Axis.vertical : Axis.horizontal,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          mark,
                          iconAbove
                              ? const SizedBox(height: Dimens.space4)
                              : const SizedBox(width: Dimens.space8),
                          Flexible(child: words),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pieces side by side: a page's tools, a pair of buttons, a dock.
class PieceRow extends StatelessWidget {
  const PieceRow({required this.children, this.flex, super.key});

  /// Each is built in the shape its place gives it.
  final List<Widget Function(RoundedRectangleBorder shape)> children;

  /// Shares of the width, one a piece; equal when null.
  final List<int>? flex;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, build) in children.indexed) ...[
          if (i > 0) const SizedBox(width: Dimens.groupGap),
          Expanded(
            flex: flex?[i] ?? 1,
            child: build(besideShape(i, children.length)),
          ),
        ],
      ],
    ),
  );
}

/// The way out on the left, the way on on the right, as one group.
class ButtonPair extends StatelessWidget {
  const ButtonPair({
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.destructive = false,
    super.key,
  });

  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PieceRow(
      children: [
        if (secondary != null)
          (shape) => PieceButton(
            shape: shape,
            label: secondary!,
            onTap: onSecondary,
          ),
        (shape) => PieceButton(
          shape: shape,
          label: primary,
          onTap: onPrimary,
          color: onPrimary == null
              ? scheme.onSurface.withValues(alpha: .12)
              : destructive
              ? scheme.error
              : scheme.primary,
          ink: destructive ? scheme.onError : scheme.onPrimary,
        ),
      ],
    );
  }
}
