import 'package:flutter/material.dart';

import 'motion.dart';
import 'parts.dart';
import 'pieces.dart';
import 'tokens.dart';

/// Opens a bottom sheet: a small grabber, a title, then the content at once.
/// Flutter's own handle reserves 48dp of nothing, so this draws a compact one.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Dimens.space20,
      Dimens.space8,
      Dimens.space20,
      Dimens.space24 +
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.viewPaddingOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: Dimens.space16),
        Semantics(
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: AppType.title),
        ),
        const SizedBox(height: Dimens.space16),
        builder(context),
      ],
    ),
  ),
);

/// Asks before something that cannot be taken back. True on the way on.
Future<bool> confirm(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String action,
  String cancel = 'Cancel',
  bool destructive = false,
}) async {
  if (destructive) Haptics.warning();
  final scheme = Theme.of(context).colorScheme;
  return await showDialog<bool>(
        context: context,
        builder: (context) => Dialog(
          insetPadding: const EdgeInsets.all(Dimens.space16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Dimens.space20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(
                    icon: icon,
                    background: destructive
                        ? scheme.errorContainer
                        : scheme.secondaryContainer,
                    ink: destructive
                        ? scheme.onErrorContainer
                        : scheme.onSecondaryContainer,
                  ),
                  const SizedBox(height: Dimens.space16),
                  Text(title, style: AppType.title),
                  const SizedBox(height: Dimens.space8),
                  Text(
                    message,
                    style: AppType.supporting.copyWith(
                      height: 1.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Dimens.space24),
                  ButtonPair(
                    secondary: cancel,
                    onSecondary: () => Navigator.pop(context, false),
                    primary: action,
                    onPrimary: () => Navigator.pop(context, true),
                    destructive: destructive,
                  ),
                ],
              ),
            ),
          ),
        ),
      ) ??
      false;
}

/// What just happened and, where it can be taken back, Undo as a piece of the
/// same group, with a ring that empties as the time runs out.
///
/// It replaces the message before it and leaves by itself. Flutter keeps a
/// snackbar with an action up until it is tapped (`persist`); only someone
/// using a screen reader gets that here, since they need the time.
void showSnack(
  BuildContext context,
  String message, {
  IconData icon = Icons.info_rounded,
  bool error = false,
  String actionLabel = 'Undo',
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final waits =
      onAction != null && MediaQuery.accessibleNavigationOf(context);
  final stay = Duration(
    milliseconds:
        (onAction == null ? 2500 : 5000) + (message.length > 48 ? 1500 : 0),
  );
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        duration: stay,
        persist: waits,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        hitTestBehavior: HitTestBehavior.deferToChild,
        content: _Snack(
          message: message,
          icon: icon,
          error: error,
          stay: waits ? null : stay,
          actionLabel: actionLabel,
          onAction: onAction == null
              ? null
              : () {
                  messenger.hideCurrentSnackBar();
                  onAction();
                },
        ),
      ),
    );
}

class _Snack extends StatelessWidget {
  const _Snack({
    required this.message,
    required this.icon,
    required this.error,
    required this.stay,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final IconData icon;
  final bool error;
  final Duration? stay;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = error ? scheme.onErrorContainer : scheme.onInverseSurface;
    final pieces = onAction == null ? 1 : 2;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Dimens.barMaxWidth),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Material(
                  color: error ? scheme.errorContainer : scheme.inverseSurface,
                  shape: besideShape(0, pieces),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: Dimens.pieceHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            icon,
                            size: Dimens.icon,
                            color: error ? ink : scheme.inversePrimary,
                          ),
                          const SizedBox(width: Dimens.space12),
                          Expanded(
                            child: Text(
                              message,
                              style: AppType.label.copyWith(color: ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onAction != null) ...[
                const SizedBox(width: Dimens.groupGap),
                Material(
                  color: scheme.primary,
                  shape: besideShape(1, 2),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Haptics.tap();
                      onAction!();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _TimeLeft(stay: stay, color: scheme.onPrimary),
                          const SizedBox(width: Dimens.space8),
                          Text(
                            actionLabel,
                            style: AppType.label.copyWith(
                              color: scheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeLeft extends StatelessWidget {
  const _TimeLeft({required this.stay, required this.color});

  final Duration? stay;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final stay = this.stay;
    if (stay == null || MediaQuery.disableAnimationsOf(context)) {
      return Icon(Icons.undo_rounded, size: 18, color: color);
    }
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 18,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 0),
          duration: stay + Motion.medium,
          builder: (_, left, _) => CircularProgressIndicator(
            value: left,
            strokeWidth: 2.5,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: color.withValues(alpha: .28),
          ),
        ),
      ),
    );
  }
}
