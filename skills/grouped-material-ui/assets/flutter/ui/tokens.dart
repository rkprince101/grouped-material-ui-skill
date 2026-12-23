import 'package:flutter/material.dart';

/// Spacing, sizes and shapes: one name per job, all on a 4dp grid.
/// Screens use these names, never a raw number.
abstract final class Dimens {
  // Gaps.
  static const groupGap = 2.0; // between the pieces of one group
  static const space4 = 4.0;
  static const space8 = 8.0; // between separate cards; an icon to its text
  static const space12 = 12.0; // a tile to its text; a header to its content
  static const space16 = 16.0; // page sides, inside cards
  static const space20 = 20.0; // above a section header; sheet sides
  static const space24 = 24.0;
  static const space32 = 32.0; // between two panes
  static const space48 = 48.0;

  // Corners.
  static const outer = 24.0; // cards, and the outside of a group
  static const inner = 6.0; // where two pieces of a group meet
  static const tileCorner = 14.0; // a 44dp icon tile
  static const sheetCorner = 28.0; // sheets and dialogs
  static const small = 8.0; // filter chips, tooltips

  // Sizes.
  static const touchTarget = 48.0;
  static const pieceHeight = 56.0; // dock pieces, button pairs, rows
  static const itemRowHeight = 68.0; // a row with a tile and a tick
  static const tile = 44.0;
  static const tick = 40.0; // inside a 48dp target
  static const icon = 22.0;
  static const iconSmall = 20.0;
  static const iconChip = 18.0;
  static const scoreBar = 8.0;

  // Floating navigation.
  static const barHeight = 80.0;
  static const barMaxWidth = 480.0;
  static const railPiece = 76.0;
}

/// Type: one family, two weights, seven sizes. Hierarchy comes from size and
/// weight, never from faded text.
abstract final class AppType {
  static const family = 'Lexend';

  static TextStyle _s(double size, FontWeight w, [double height = 1.3]) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: w,
        height: height,
        letterSpacing: 0,
      );

  static final display = _s(40, FontWeight.w600);
  static final screenTitle = _s(28, FontWeight.w600);
  static final title = _s(22, FontWeight.w600);
  static final cardTitle = _s(16, FontWeight.w600);
  static final body = _s(16, FontWeight.w400, 1.5);
  static final supporting = _s(14, FontWeight.w400);
  static final label = _s(14, FontWeight.w600);
  static final caption = _s(12, FontWeight.w400);
  static final captionStrong = _s(12, FontWeight.w600);
  static final tiny = _s(11, FontWeight.w600);

  /// The styles in Material's slots, so stock widgets pick up the same scale.
  static TextTheme textTheme(Color ink) => TextTheme(
    displayLarge: display,
    displayMedium: display,
    displaySmall: display,
    headlineLarge: screenTitle,
    headlineMedium: screenTitle,
    headlineSmall: title,
    titleLarge: title,
    titleMedium: cardTitle,
    titleSmall: label,
    bodyLarge: body,
    bodyMedium: supporting,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: captionStrong,
    labelSmall: tiny,
  ).apply(bodyColor: ink, displayColor: ink);
}

/// The resting shape of piece ([row], [column]) in a grid of pieces. A corner
/// is round only where no other piece touches it on either side.
///
/// [has] says whether a neighbour exists; the helpers below cover a plain
/// column and a plain row.
RoundedRectangleBorder pieceShape({
  bool above = false,
  bool below = false,
  bool before = false,
  bool after = false,
}) {
  Radius r(bool touched) =>
      Radius.circular(touched ? Dimens.inner : Dimens.outer);
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: r(above || before),
      topRight: r(above || after),
      bottomLeft: r(below || before),
      bottomRight: r(below || after),
    ),
  );
}

/// Row [index] of [count] stacked in a column.
RoundedRectangleBorder stackedShape(int index, int count) =>
    pieceShape(above: index > 0, below: index < count - 1);

/// Piece [index] of [count] side by side.
RoundedRectangleBorder besideShape(int index, int count) =>
    pieceShape(before: index > 0, after: index < count - 1);

/// The shape a piece takes once it is chosen, so the group answers the touch:
/// one at an end or corner squares up (6 all round), one between others rounds
/// out (24 all round), and one on its own stays as it is.
///
/// A [Material] given the result morphs between the two by itself.
RoundedRectangleBorder chosenShape(
  RoundedRectangleBorder resting, {
  required bool chosen,
}) {
  if (!chosen) return resting;
  final b = resting.borderRadius.resolve(TextDirection.ltr);
  final round = [
    b.topLeft,
    b.topRight,
    b.bottomLeft,
    b.bottomRight,
  ].where((c) => c.x >= Dimens.outer).length;
  if (round == 4) return resting;
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(
      round > 0 ? Dimens.inner : Dimens.outer,
    ),
  );
}
