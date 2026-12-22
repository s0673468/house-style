import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadHouseFonts);
  setUp(HouseOpening.resetForTest);

  testWidgets('plays once, on a cold start', (tester) async {
    setView(tester, 390, height: 844, top: 47, bottom: 28);
    await tester.pumpWidget(_app());
    expect(_drawing, findsOneWidget);
    expect(_nameShown(tester), 1, reason: 'the ground still covers it');
    await tester.pump();
    expect(_nameShown(tester), 0, reason: 'the opening draws the name');
    await tester.pump(HsMotion.opening ~/ 2);
    expect(_drawing, findsOneWidget);
    await tester.pump(HsMotion.opening ~/ 2);
    await tester.pump(const Duration(milliseconds: 1));
    expect(_drawing, findsNothing);
    expect(_nameShown(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);

    // Coming back later in the same run is not a cold start.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app());
    expect(_drawing, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('never holds back a touch, and a touch ends it', (tester) async {
    setView(tester, 390, height: 844, bottom: 28);
    var touched = 0;
    await tester.pumpWidget(_app(onAction: () => touched++));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(_drawing, findsOneWidget);
    await tester.tap(find.text('Show answer'));
    await tester.pump();
    expect(touched, 1);
    expect(_drawing, findsNothing);
    expect(_nameShown(tester), 1);
  });

  testWidgets('reads as the page to a screen reader from the first frame', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.bySemanticsLabel('Journal, all well'), findsOneWidget);
    expect(find.bySemanticsLabel('Show answer'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('stays away under reduced motion', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    expect(_drawing, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('stays away when something else opened the app', (tester) async {
    await tester.pumpWidget(_app(enabled: false));
    expect(_drawing, findsNothing);
  });

  testWidgets('leaves with the ground when a page has no name', (tester) async {
    await tester.pumpWidget(
      houseApp(
        builder: (_, child) => HouseOpening(name: 'Journal', child: child!),
        home: const Scaffold(body: Text('No name here')),
      ),
    );
    await tester.pump();
    await tester.pump(HsMotion.opening ~/ 2);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(_drawing, findsNothing);
  });

  for (final (width, scale) in [(390.0, 1.0), (360.0, 2.0), (720.0, 1.0)]) {
    testWidgets('lands exactly on the name, $width wide at ${scale}x text', (
      tester,
    ) async {
      setView(tester, width, height: 780, top: 30, bottom: 28);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: _app(scale: scale),
        ),
      );
      await tester.pump();
      // Half a millisecond before the end: still the drawing.
      await tester.pump(HsMotion.opening - const Duration(microseconds: 500));
      expect(_drawing, findsOneWidget);
      final drawn = await _picture(tester, boundary);
      await tester.pumpAndSettle();
      expect(_drawing, findsNothing);
      final real = await _picture(tester, boundary);
      var worst = 0;
      for (var i = 0; i < real.length; i++) {
        final difference = (real[i] - drawn[i]).abs();
        if (difference > worst) worst = difference;
      }
      expect(worst, lessThanOrEqualTo(8), reason: 'the hand-over shows');
    });
  }

  testWidgets('starts as the launcher icon does: a letter and a dot', (
    tester,
  ) async {
    setView(tester, 390, height: 844, top: 47, bottom: 28);
    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: _app()));
    await tester.pump();
    final first = await _picture(tester, boundary);
    var left = 390, right = 0, top = 844, bottom = 0;
    for (var y = 0; y < 844; y++) {
      for (var x = 0; x < 390; x++) {
        final i = (y * 390 + x) * 4;
        if (first[i] < 100) continue;
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }
    }
    // Only the letter and its dot are lit, and they stand in the middle.
    expect((left + right) / 2, moreOrLessEquals(195, epsilon: 6));
    expect((top + bottom) / 2, moreOrLessEquals(422, epsilon: 12));
    expect(right - left, lessThan(110));
    await tester.pumpAndSettle();
  });

  testWidgets('leaves no strip above the page while it rises', (tester) async {
    setView(tester, 390, height: 844);
    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: _app()));
    await tester.pump();
    for (var step = 0; step < 8; step++) {
      await tester.pump(HsMotion.opening ~/ 9);
      final picture = await _picture(tester, boundary);
      for (final (channel, value) in [
        HsColors.ground.r,
        HsColors.ground.g,
        HsColors.ground.b,
        1.0,
      ].indexed) {
        expect(picture[channel], (value * 255).round(), reason: 'step $step');
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets('pictures of the way in', (tester) async {
    setView(tester, 390, height: 844, top: 47, bottom: 28);
    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: _app()));
    await tester.pump();
    await savePicture(tester, boundary, 'flutter-opening-0', pixelRatio: .75);
    for (var i = 1; i <= 4; i++) {
      await tester.pump(HsMotion.opening ~/ 5);
      await savePicture(
        tester,
        boundary,
        'flutter-opening-$i',
        pixelRatio: .75,
      );
    }
    await tester.pumpAndSettle();
    await savePicture(tester, boundary, 'flutter-opening-5', pixelRatio: .75);
  });
}

final _drawing = find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      '${widget.painter.runtimeType}' == '_OpeningPainter',
);

double _nameShown(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .descendant(
            of: find.byType(HouseName),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

Widget _app({
  double scale = 1,
  bool reduceMotion = false,
  bool enabled = true,
  VoidCallback? onAction,
}) => houseApp(
  scale: scale,
  reduceMotion: reduceMotion,
  builder: (_, child) =>
      HouseOpening(name: 'Journal', enabled: enabled, child: child!),
  home: HouseFrame(
    name: const HouseName('Journal'),
    places: const ['Today', 'Log', 'Trends'],
    current: 0,
    onPlace: (_) {},
    action: HouseMainButton(label: 'Show answer', onPressed: onAction ?? () {}),
    body: ListView(
      padding: const EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
      children: const [HouseTopRow(), Text('A good day to push hard.')],
    ),
  ),
);

Future<List<int>> _picture(WidgetTester tester, GlobalKey boundary) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await render.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}
