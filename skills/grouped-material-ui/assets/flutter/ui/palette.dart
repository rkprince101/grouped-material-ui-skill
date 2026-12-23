import 'package:flutter/material.dart';

/// `hsl(hue s% l%)`, the notation the whole palette is written in.
Color tone(double hue, num saturation, num lightness) => HSLColor.fromAHSL(
  1,
  hue % 360,
  saturation / 100,
  lightness / 100,
).toColor();

double hueOf(Color color) => HSLColor.fromColor(color).hue;

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (la > lb ? la + .05 : lb + .05) / (la > lb ? lb + .05 : la + .05);
}

/// The lightness, 40 or darker, at which white reads on the colour and the
/// colour reads on the page (4.5:1). Teal and yellow need it; most hues don't.
double _readable(double hue, num saturation) {
  final page = tone(hue, 30, 96);
  for (var l = 40.0; l > 18; l--) {
    final c = tone(hue, saturation, l);
    if (contrast(Colors.white, c) >= 4.5 && contrast(c, page) >= 4.5) return l;
  }
  return 18;
}

/// The whole palette from one [hue]: surfaces are a tint of it, so the accent
/// never sits on a differently tinted page. `scripts/palette.py` in the skill
/// checks the same formula for every hue; change the two together.
ColorScheme schemeFromHue(double hue, Brightness brightness) {
  // A green at full strength reads as heavy mint, and its pale container as
  // the page itself: it gets a quieter primary and a deeper container.
  final green = hue >= 130 && hue <= 175;
  final ps = green ? 40 : 55;
  Color t(num s, num l) => tone(hue, s, l);
  Color red(num s, num l) => tone(356, s, l);

  if (brightness == Brightness.dark) {
    final primary = t(green ? 45 : 86, green ? 70 : 82);
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: t(60, 13),
      primaryContainer: t(green ? 28 : 40, 27),
      onPrimaryContainer: t(green ? 50 : 90, 92),
      secondary: primary,
      onSecondary: t(60, 13),
      secondaryContainer: t(14, 25),
      onSecondaryContainer: t(40, 90),
      tertiary: tone(35, 90, 76),
      onTertiary: tone(35, 80, 12),
      tertiaryContainer: tone(35, 45, 24),
      onTertiaryContainer: tone(35, 90, 90),
      error: red(90, 78),
      onError: red(80, 14),
      errorContainer: red(42, 27),
      onErrorContainer: red(90, 92),
      surface: t(14, 7),
      onSurface: t(10, 93),
      onSurfaceVariant: t(8, 68),
      surfaceDim: t(14, 7),
      surfaceBright: t(12, 22),
      // Cards. In dark they are the darkest tone: wells in a lighter page.
      surfaceContainerLowest: t(14, 5),
      surfaceContainerLow: t(12, 12),
      surfaceContainer: t(14, 15),
      surfaceContainerHigh: t(12, 18),
      surfaceContainerHighest: t(12, 22),
      outline: t(8, 45),
      outlineVariant: t(8, 28),
      shadow: Colors.black,
      scrim: const Color(0x99000000),
      inverseSurface: t(10, 90),
      onInverseSurface: t(14, 14),
      inversePrimary: t(ps, _readable(hue, ps)),
      surfaceTint: primary,
    );
  }

  final primary = t(ps, green ? 30 : _readable(hue, ps));
  return ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: green ? t(38, 86) : t(88, 91),
    onPrimaryContainer: t(62, 17),
    secondary: primary,
    onSecondary: Colors.white,
    secondaryContainer: t(34, 87),
    onSecondaryContainer: t(30, 17),
    tertiary: tone(35, 80, 30),
    onTertiary: Colors.white,
    tertiaryContainer: tone(35, 90, 88),
    onTertiaryContainer: tone(35, 80, 16),
    error: red(64, 44),
    onError: Colors.white,
    errorContainer: red(86, 92),
    onErrorContainer: red(60, 22),
    surface: t(30, 96),
    onSurface: t(15, 11),
    onSurfaceVariant: t(8, 36),
    surfaceDim: t(28, 91),
    surfaceBright: t(30, 96),
    surfaceContainerLowest: t(40, 99),
    surfaceContainerLow: t(40, 99),
    surfaceContainer: t(32, 93),
    surfaceContainerHigh: t(28, 91),
    surfaceContainerHighest: t(24, 88),
    outline: t(8, 60),
    outlineVariant: t(14, 84),
    shadow: Colors.black,
    scrim: const Color(0x6B120C0E),
    inverseSurface: t(12, 20),
    onInverseSurface: t(20, 95),
    inversePrimary: t(86, 82),
    surfaceTint: primary,
  );
}

/// The tones of one coloured thing (a habit, a category, a project), from its
/// own hue. They do not follow the accent: a thing keeps its colour on every
/// theme.
@immutable
class ItemColors {
  const ItemColors({
    required this.solid,
    required this.on,
    required this.mid,
    required this.soft,
    required this.ink,
  });

  /// The tile and tick of a done item; a ring; a bar.
  final Color solid;

  /// What is drawn on [solid].
  final Color on;

  /// The whole row once done.
  final Color mid;

  /// The tile while open; the part of the row filled while partly done.
  final Color soft;

  /// Icons and text on [soft] and [mid].
  final Color ink;

  static ItemColors of(BuildContext context, double hue) =>
      resolve(hue, Theme.of(context).brightness);

  static ItemColors resolve(double hue, Brightness brightness) =>
      brightness == Brightness.dark
      ? ItemColors(
          solid: tone(hue, 50, 66),
          on: tone(hue, 40, 12),
          mid: tone(hue, 30, 30),
          soft: tone(hue, 22, 19),
          ink: tone(hue, 60, 84),
        )
      : ItemColors(
          solid: tone(hue, 48, 40),
          on: Colors.white,
          mid: tone(hue, 48, 82),
          soft: tone(hue, 55, 92),
          ink: tone(hue, 50, 24),
        );
}

/// Hues to offer for coloured things, in an order where neighbours differ.
const kItemHues = <double>[275, 215, 192, 150, 95, 38, 12, 330];

/// Colour [index] of a chart: a fixed order of hues, each readable on a card.
Color chartColor(BuildContext context, int index) {
  const hues = <double>[258, 162, 30, 328, 205, 95, 285, 0];
  final hue = hues[index % hues.length];
  return Theme.of(context).brightness == Brightness.dark
      ? tone(hue, 65, 76)
      : tone(hue, 58, _readable(hue, 58));
}
