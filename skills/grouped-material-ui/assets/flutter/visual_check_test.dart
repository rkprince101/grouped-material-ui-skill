// Draws screens to PNG without a device: flutter test --update-goldens
//   test/visual_check_test.dart     then look at test/shots/*.png
//
// Change `app` and `steps`. A layout overflow fails the test by itself.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: avoid_relative_lib_imports
import '../lib/main.dart';

Widget app(ThemeMode mode) => ExampleApp(mode: mode);

const phone = Size(412, 915);
const small = Size(360, 740);
const tablet = Size(1280, 800);

/// name, size, theme, text scale, what to tap before the picture.
final steps = <(String, Size, ThemeMode, double, List<Finder Function()>)>[
  ('today_light', phone, ThemeMode.light, 1, []),
  ('today_dark', phone, ThemeMode.dark, 1, []),
  ('today_large_text', small, ThemeMode.light, 1.3, []),
  ('today_wide', tablet, ThemeMode.light, 1, []),
  ('light_page', phone, ThemeMode.light, 1, [() => find.text('Light')]),
  ('light_wide', tablet, ThemeMode.dark, 1, [() => find.text('Light')]),
  ('plants_wide', tablet, ThemeMode.light, 1, [() => find.text('Plants')]),
  ('more', phone, ThemeMode.light, 1, [() => find.text('More')]),
  ('settings', phone, ThemeMode.dark, 1, [() => find.text('More'), () => find.text('Settings')]),
  ('sheet', phone, ThemeMode.light, 1, [() => find.text('Add')]),
  ('snack', phone, ThemeMode.light, 1, [() => find.bySemanticsLabel('Mark Orchid done')]),
  ('notes', phone, ThemeMode.light, 1, [() => find.text('More'), () => find.text('Notes')]),
];

void main() {
  setUpAll(() async {
    Future<ByteData> read(String path) async =>
        ByteData.sublistView(await File(path).readAsBytes());
    final lexend = FontLoader('Lexend')
      ..addFont(read('fonts/Lexend-Regular.ttf'))
      ..addFont(read('fonts/Lexend-SemiBold.ttf'));
    await lexend.load();
    // Icons come from the Flutter SDK that is running this test.
    final sdk = Platform.environment['FLUTTER_ROOT']!;
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        read(
          '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      );
    await icons.load();
  });

  for (final (name, size, mode, text, taps) in steps) {
    testWidgets(name, (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(mode));
      await tester.pump(const Duration(seconds: 1));
      for (final target in taps) {
        await tester.tap(target().last);
        // Not pumpAndSettle: a travelling wave never settles.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/$name.png'),
      );
      // Contrast is not checked here: the guideline reads pixels, and text that
      // has scrolled under the floating bar fails it. scripts/palette.py proves
      // it from the colours instead.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Let a message leave, so no timer outlives the test.
      await tester.pump(const Duration(seconds: 8));
      await tester.pump(const Duration(seconds: 1));
      semantics.dispose();
    });
  }
}
