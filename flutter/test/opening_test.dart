import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

  for (final (width, scale) in [
    (390.0, 1.0),
    (360.0, 2.0),
    (790.0, 1.0),
    (1040.0, 1.0),
  ]) {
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

  for (final (name, scale) in [
    ('Recall', 1.0),
    ('Track', 1.0),
    ('Pause', 1.0),
    ('Recall', 2.0),
  ]) {
    testWidgets('starts exactly as the $name icon at ${scale}x text', (
      tester,
    ) async {
      setView(tester, 390, height: 844, top: 47, bottom: 28);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: _app(name: name, scale: scale),
        ),
      );
      await tester.pump();
      final ours = await _picture(tester, boundary, pixelRatio: 3);
      HouseOpening.resetForTest();
      // The launcher's own file, as large as Android 12 and later draw it:
      // the whole 108 over 288.
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: HsColors.ground,
            child: CustomPaint(
              painter: _IconPainter(name[0]),
              size: Size.infinite,
            ),
          ),
        ),
      );
      final icon = await _picture(tester, boundary, pixelRatio: 3);
      final dot = _box(icon, (r, g, b) => r > 150 && b < r * .8);
      final ourDot = _box(ours, (r, g, b) => r > 150 && b < r * .8);
      final letter = _box(icon, (r, g, b) => b > 150);
      final ourLetter = _box(ours, (r, g, b) => b > 150);
      // Both as large, and in the same place. Text and shapes soften their
      // edges differently, by up to half a point on each side.
      for (final (ours, icon) in [(ourLetter, letter), (ourDot, dot)]) {
        expect((ours.center - icon.center).distance, lessThan(.7));
        expect(ours.width, moreOrLessEquals(icon.width, epsilon: 1.1));
        expect(ours.height, moreOrLessEquals(icon.height, epsilon: 1.1));
      }
      expect(
        ourDot.left - ourLetter.right,
        moreOrLessEquals(dot.left - letter.right, epsilon: 1.1),
        reason: 'the gap between the letter and its dot',
      );
    });
  }

  group("waits for Android's launch screen", () {
    late Completer<bool> left;
    Future<void> prepare(WidgetTester tester, {bool fromIcon = true}) {
      left = Completer();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('house.style/launch'),
        (call) async => call.method == 'left' ? await left.future : fromIcon,
      );
      return HouseOpening.prepare();
    }

    testWidgets('and then plays its full length', (tester) async {
      await prepare(tester);
      final boundary = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: boundary, child: _app()));
      await tester.pump();
      final first = await _picture(tester, boundary);
      await tester.pump(const Duration(milliseconds: 700));
      expect(await _picture(tester, boundary), first, reason: 'it holds still');
      left.complete(true);
      await tester.pump();
      await tester.pump(HsMotion.opening - const Duration(milliseconds: 1));
      expect(_drawing, findsOneWidget);
      await tester.pumpAndSettle();
      expect(_drawing, findsNothing);
    });

    testWidgets('but never longer than its patience', (tester) async {
      await prepare(tester);
      await tester.pumpWidget(_app());
      await tester.pump();
      await tester.pump(HouseOpening.patience);
      await tester.pump(HsMotion.opening);
      await tester.pump(const Duration(milliseconds: 1));
      expect(_drawing, findsNothing);
      left.complete(true);
      await tester.pumpAndSettle();
      expect(_nameShown(tester), 1);
    });

    testWidgets('while a touch still goes through and ends it', (tester) async {
      await prepare(tester);
      var touched = 0;
      await tester.pumpWidget(_app(onAction: () => touched++));
      await tester.pump();
      await tester.tap(find.text('Show answer'));
      await tester.pump();
      expect(touched, 1);
      expect(_drawing, findsNothing);
      left.complete(true);
      await tester.pumpAndSettle();
    });

    testWidgets('and stays away when no letter was on it', (tester) async {
      await prepare(tester);
      await tester.pumpWidget(_app());
      await tester.pump();
      left.complete(false);
      await tester.pump();
      await tester.pump();
      expect(_drawing, findsNothing);
      expect(_nameShown(tester), 1);
    });

    testWidgets('and stays away when no icon was tapped', (tester) async {
      await prepare(tester, fromIcon: false);
      await tester.pumpWidget(_app());
      expect(_drawing, findsNothing);
    });

    testWidgets('and starts at once with nobody to ask', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('house.style/launch'),
        (_) => throw MissingPluginException(),
      );
      await HouseOpening.prepare();
      await tester.pumpWidget(_app());
      await tester.pump();
      await tester.pump(HsMotion.opening);
      await tester.pump(const Duration(milliseconds: 1));
      expect(_drawing, findsNothing);
    });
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
  String name = 'Journal',
  double scale = 1,
  bool reduceMotion = false,
  bool enabled = true,
  VoidCallback? onAction,
}) => houseApp(
  scale: scale,
  reduceMotion: reduceMotion,
  builder: (_, child) =>
      HouseOpening(name: name, enabled: enabled, child: child!),
  home: HouseFrame(
    name: HouseName(name),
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

Future<List<int>> _picture(
  WidgetTester tester,
  GlobalKey boundary, {
  double pixelRatio = 1,
}) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

/// The box around the pixels of one colour, in a picture 390 wide taken at 3x.
Rect _box(List<int> picture, bool Function(int r, int g, int b) lit) {
  const width = 390 * 3;
  var left = width, right = 0, top = 844 * 3, bottom = 0;
  for (var i = 0; i < picture.length; i += 4) {
    if (!lit(picture[i], picture[i + 1], picture[i + 2])) continue;
    final x = i ~/ 4 % width, y = i ~/ 4 ~/ width;
    if (x < left) left = x;
    if (x > right) right = x;
    if (y < top) top = y;
    if (y > bottom) bottom = y;
  }
  return Rect.fromLTRB(left / 3, top / 3, (right + 1) / 3, (bottom + 1) / 3);
}

/// Draws a launcher icon from its Android file.
class _IconPainter extends CustomPainter {
  const _IconPainter(this.letter);

  final String letter;

  @override
  void paint(Canvas canvas, Size size) {
    final xml = File(
      '../icons/$letter/android/drawable/ic_launcher_foreground.xml',
    ).readAsStringSync();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(288 / 108);
    canvas.translate(-54, -54);
    for (final shape in RegExp(
      r'fillColor="#(\w+)" android:pathData="([^"]+)"',
    ).allMatches(xml)) {
      final path = Path();
      var x = 0.0, y = 0.0;
      for (final step in RegExp(
        '([MLHVQZ])([^MLHVQZ]*)',
      ).allMatches(shape[2]!)) {
        final to = RegExp(
          r'-?[\d.]+',
        ).allMatches(step[2]!).map((n) => double.parse(n[0]!)).toList();
        switch (step[1]) {
          case 'M':
            path.moveTo(x = to[0], y = to[1]);
          case 'L':
            path.lineTo(x = to[0], y = to[1]);
          case 'H':
            path.lineTo(x = to[0], y);
          case 'V':
            path.lineTo(x, y = to[0]);
          case 'Q':
            path.quadraticBezierTo(to[0], to[1], x = to[2], y = to[3]);
          case 'Z':
            path.close();
        }
      }
      canvas.drawPath(
        path,
        Paint()..color = Color(int.parse('FF${shape[1]}', radix: 16)),
      );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.letter != letter;
}
