import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'palette.dart';
import 'tokens.dart';

/// The app's theme from one accent [hue]. Stock Material widgets come out in
/// the same look: no shadows, no outlines, pills for lone buttons.
ThemeData buildTheme({
  required double hue,
  required Brightness brightness,
  bool pitchBlack = false,
}) {
  var scheme = schemeFromHue(hue, brightness);
  if (pitchBlack && brightness == Brightness.dark) {
    scheme = scheme.copyWith(
      surface: Colors.black,
      surfaceDim: Colors.black,
      // On pure black a card is the first step up, not the page itself.
      surfaceContainerLowest: const Color(0xFF0C0C0E),
      surfaceContainerLow: const Color(0xFF0C0C0E),
      surfaceContainer: const Color(0xFF131315),
      surfaceContainerHigh: const Color(0xFF1A1A1D),
      surfaceContainerHighest: const Color(0xFF222225),
    );
  }
  final type = AppType.textTheme(scheme.onSurface);
  RoundedRectangleBorder corners(double r) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: WidgetStatePropertyAll(AppType.cardTitle),
  );
  InputBorder field([BorderSide side = BorderSide.none]) =>
      UnderlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.outer),
        borderSide: side,
      );

  return ThemeData(
    useMaterial3: true,
    fontFamily: AppType.family,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: type,
    primaryTextTheme: type,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppType.title.copyWith(color: scheme.onSurface),
      systemOverlayStyle: overlayStyle(brightness),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: corners(Dimens.outer),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: corners(Dimens.sheetCorner),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimens.sheetCorner),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: corners(16),
    ),
    // The fill is the field's shape; no line, focused or not.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: field(),
      enabledBorder: field(),
      focusedBorder: field(),
      errorBorder: field(BorderSide(color: scheme.error, width: 1.5)),
      focusedErrorBorder: field(BorderSide(color: scheme.error, width: 2)),
      hintStyle: AppType.body.copyWith(color: scheme.onSurfaceVariant),
      labelStyle: AppType.body.copyWith(color: scheme.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    elevatedButtonTheme: ElevatedButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(style: button),
    sliderTheme: SliderThemeData(
      inactiveTrackColor: scheme.surfaceContainerHigh,
      trackHeight: 8,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    ),
    dividerTheme: const DividerThemeData(color: Colors.transparent, space: 0),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(Dimens.small),
      ),
      textStyle: AppType.caption.copyWith(color: scheme.onInverseSurface),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _SlideFade(),
        TargetPlatform.iOS: _SlideFade(),
        TargetPlatform.windows: _SlideFade(),
        TargetPlatform.macOS: _SlideFade(),
        TargetPlatform.linux: _SlideFade(),
      },
    ),
  );
}

/// Clear system bars, so the page's own colour reaches every edge.
SystemUiOverlayStyle overlayStyle(Brightness brightness) {
  final icons = brightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: brightness,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}

/// A page opened from a page slides in an eighth of the width as it fades.
class _SlideFade extends PageTransitionsBuilder {
  const _SlideFade();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.fastOutSlowIn.flipped,
    );
    final leave = CurvedAnimation(
      parent: secondary,
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.fastOutSlowIn.flipped,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(-.125, 0),
      ).animate(leave),
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.0).animate(
          CurvedAnimation(parent: secondary, curve: const Interval(0, .5)),
        ),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(.125, 0),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
      ),
    );
  }
}
