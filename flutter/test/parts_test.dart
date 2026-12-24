import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadHouseFonts);

  group('the name', () {
    for (final (top, safeArea) in [
      (0.0, false),
      (24.0, false),
      (47.0, false),
      (47.0, true),
    ]) {
      testWidgets(
        'stands at the same spot under a $top status bar, safe area $safeArea',
        (tester) async {
          setView(tester, 390, height: 844, top: top);
          final page = ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: HsLayout.pageMargin,
            ),
            children: const [HouseTopRow(name: HouseName('Journal'))],
          );
          await tester.pumpWidget(
            houseApp(
              home: Scaffold(body: safeArea ? SafeArea(child: page) : page),
            ),
          );
          expect(tester.getTopLeft(find.text('Journal')), const Offset(22, 59));
        },
      );
    }

    testWidgets('moves down only when the status bar needs the room', (
      tester,
    ) async {
      setView(tester, 390, height: 844, top: 70);
      await tester.pumpWidget(houseApp(home: _frame()));
      expect(tester.getTopLeft(find.text('Journal')).dy, 70 + 11);
    });

    testWidgets('keeps its spot in the side column', (tester) async {
      setView(tester, 1040, height: 780, top: 36);
      await tester.pumpWidget(houseApp(home: _frame()));
      expect(tester.getTopLeft(find.text('Journal')), const Offset(22, 59));
      expect(find.text('Journal'), findsOneWidget);
    });

    testWidgets('has its dot on the baseline, where the full stop goes', (
      tester,
    ) async {
      await tester.pumpWidget(
        houseApp(home: const Scaffold(body: HouseName('Journal'))),
      );
      final text = tester.renderObject<RenderParagraph>(find.text('Journal'));
      final line = text.localToGlobal(
        Offset(
          0,
          text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!,
        ),
      );
      final dot = tester.getRect(_dot);
      expect(dot.size, const Size.square(6));
      expect(dot.bottom, moreOrLessEquals(line.dy, epsilon: .01));
      expect(dot.left - tester.getRect(find.text('Journal')).right, 2.5);
    });

    testWidgets('says its state in words and shows it in the dot', (
      tester,
    ) async {
      for (final (dot, words, color) in [
        (HouseDot.still, 'all well', HsColors.sand),
        (HouseDot.working, 'working', HsColors.sand),
        (HouseDot.needsYou, 'needs you', HsColors.care),
      ]) {
        await tester.pumpWidget(
          houseApp(
            home: Scaffold(
              body: Center(child: HouseName('Journal', dot: dot)),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.byType(HouseName)),
          isSemantics(
            label: 'Journal, $words',
            isHeader: true,
            hasTapAction: false,
          ),
        );
        final painter =
            tester.widget<CustomPaint>(_dot).painter! as HouseDotPainter;
        expect(painter.color, color);
        expect(painter.glowing, dot == HouseDot.working);
      }
    });

    testWidgets('breathes only while working, and never moves when asked not', (
      tester,
    ) async {
      Widget at(HouseDot dot, {bool still = false}) => houseApp(
        reduceMotion: still,
        home: Scaffold(body: HouseName('Journal', dot: dot)),
      );
      double glow() =>
          (tester.widget<CustomPaint>(_dot).painter! as HouseDotPainter)
              .glow
              .value;
      await tester.pumpWidget(at(HouseDot.working));
      await tester.pump(HsMotion.breath ~/ 4);
      expect(glow(), inExclusiveRange(0, 1));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(at(HouseDot.still));
      await tester.pumpAndSettle();
      expect(glow(), 0);

      await tester.pumpWidget(at(HouseDot.working, still: true));
      await tester.pumpAndSettle();
      expect(glow(), 1, reason: 'the light stays on');
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('a tap says what it needs, at ${scale}x text', (
        tester,
      ) async {
        setView(tester, 360, height: 780, bottom: 24);
        var fixed = 0;
        await tester.pumpWidget(
          houseApp(
            scale: scale,
            home: _frame(
              name: HouseName(
                'Journal',
                dot: HouseDot.needsYou,
                says: 'The watch has not been read since Monday.',
                fixLabel: 'Connect the watch',
                onFix: () => fixed++,
              ),
            ),
          ),
        );
        expectTarget(tester, find.byType(HouseName));
        expect(
          tester.getSemantics(find.byType(HouseName)),
          isSemantics(
            label:
                'Journal, needs you. '
                'The watch has not been read since Monday.',
            isButton: true,
            hasTapAction: true,
            isLiveRegion: true,
          ),
        );
        await tester.tap(find.byType(HouseName));
        await tester.pumpAndSettle();
        expect(
          find.text('The watch has not been read since Monday.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Connect the watch'));
        await tester.pumpAndSettle();
        expect(fixed, 1);
        expect(find.text('Connect the watch'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a pushed page has an arrow and a title, no dot', (
      tester,
    ) async {
      setView(tester, 390, height: 844, top: 47);
      await tester.pumpWidget(
        houseApp(
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
              child: Column(children: [HousePushedHeader(title: 'Last night')]),
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.text('Last night')).dy, 59);
      expectTarget(tester, find.byType(BackButton));
      expect(find.byType(HouseName), findsNothing);
    });
  });

  group('the words', () {
    testWidgets('fill the bar, and the sand piece slides to the next one', (
      tester,
    ) async {
      setView(tester, 390, height: 844, bottom: 28);
      var current = 0;
      await tester.pumpWidget(
        houseApp(
          home: StatefulBuilder(
            builder: (context, setState) => _frame(
              current: current,
              onPlace: (index) => setState(() => current = index),
            ),
          ),
        ),
      );
      final bar = tester.getRect(find.byType(HouseWordsBar));
      expect(bar.height, 84);
      expect(bar.bottom, 844);
      expect(
        find.descendant(
          of: find.byType(HouseWordsBar),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
      for (final word in _places) {
        final target = tester.getSize(find.bySemanticsLabel(word));
        expect(target.height, HsBar.wordHeight);
        expect(target.width, moreOrLessEquals((390 - 44) / 4, epsilon: .01));
      }
      final before = tester.getCenter(_mark).dx;
      await tester.tap(find.text('Trends'));
      await tester.pump();
      await tester.pump(HsMotion.base ~/ 4);
      final during = tester.getCenter(_mark).dx;
      await tester.pumpAndSettle();
      final after = tester.getCenter(_mark).dx;
      expect(current, 3);
      expect(during, inExclusiveRange(before, after));
      expect(
        after,
        moreOrLessEquals(tester.getCenter(find.text('Trends')).dx, epsilon: 1),
      );
      expect(tester.getSize(_mark), const Size(28, 2));
    });

    testWidgets('jump instead of sliding under reduced motion', (tester) async {
      setView(tester, 390);
      for (final current in [0, 3]) {
        await tester.pumpWidget(
          houseApp(reduceMotion: true, home: _frame(current: current)),
        );
        await tester.pump();
        expect(
          tester.getCenter(_mark).dx,
          moreOrLessEquals(
            tester.getCenter(find.text(_places[current])).dx,
            epsilon: 1,
          ),
        );
      }
    });

    testWidgets('take two rows rather than break at 200% on a small phone', (
      tester,
    ) async {
      setView(tester, 360, height: 780, bottom: 28);
      await tester.pumpWidget(houseApp(scale: 2, home: _frame(current: 2)));
      await tester.pumpAndSettle();
      expect({
        for (final word in _places) tester.getTopLeft(find.text(word)).dy,
      }, hasLength(2));
      for (final word in _places) {
        expectTarget(tester, find.bySemanticsLabel(word));
        _expectOneLine(tester, word);
      }
      final mark = tester.getRect(_mark);
      final word = tester.getRect(find.text('Log'));
      expect(mark.center.dx, moreOrLessEquals(word.center.dx, epsilon: 1));
      expect(mark.bottom, lessThan(word.top));
      expect(tester.takeException(), isNull);
    });

    testWidgets('stand at the left on a wide window, and the page lives on', (
      tester,
    ) async {
      setView(tester, 390, height: 780);
      await tester.pumpWidget(houseApp(home: _frame()));
      await tester.enterText(find.byType(TextField), 'half a sentence');
      expect(find.byType(HouseWordsSide), findsNothing);

      tester.view.physicalSize = const Size(1040, 780);
      await tester.pumpAndSettle();
      expect(find.byType(HouseWordsBar), findsNothing);
      expect(tester.getSize(_mark), const Size(2, 28));
      final side = tester.getRect(find.byType(HouseWordsSide));
      expect(tester.getRect(_mark).right, side.right);
      expect(
        tester.getCenter(_mark).dy,
        tester.getCenter(find.text('Today')).dy,
      );
      expect(find.text('half a sentence'), findsOneWidget);
    });

    for (final window in const [Size(790, 884), Size(884, 790)]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('stay along the bottom when a phone unfolds: $window at '
            '${scale}x text', (tester) async {
          setView(tester, 411, height: 960);
          final frame = houseApp(
            scale: scale,
            home: _frame(
              action: HouseMainButton(label: 'Show answer', onPressed: () {}),
            ),
          );
          await tester.pumpWidget(frame);
          await tester.enterText(find.byType(TextField), 'half a sentence');
          final name = tester.getTopLeft(find.byType(HouseName));

          tester.view.physicalSize = window;
          await tester.pumpAndSettle();
          expect(find.byType(HouseWordsSide), findsNothing);
          expect(tester.getTopLeft(find.byType(HouseName)), name);
          expect(find.text('half a sentence'), findsOneWidget);
          // The words stand under the button, no wider than it is.
          final button = tester.getRect(find.byType(HouseMainButton));
          expect(button.width, HsMainButton.maxWidth);
          expect(button.center.dx, window.width / 2);
          for (final place in _places) {
            final word = tester.getRect(find.text(place));
            expect(word.left, greaterThanOrEqualTo(button.left));
            expect(word.right, lessThanOrEqualTo(button.right));
            expect(word.top, greaterThan(button.bottom));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('stand at the left on a phone lying down', (tester) async {
      setView(tester, 960, height: 411);
      await tester.pumpWidget(houseApp(home: _frame()));
      expect(find.byType(HouseWordsSide), findsOneWidget);
      expect(find.byType(HouseWordsBar), findsNothing);
    });

    testWidgets('leave the underline of a missing text style behind', (
      tester,
    ) async {
      setView(tester, 1040);
      await tester.pumpWidget(houseApp(home: _frame()));
      for (final word in ['Journal', ..._places]) {
        final style = tester
            .renderObject<RenderParagraph>(find.text(word))
            .text
            .style!;
        expect(style.decoration, isNot(TextDecoration.underline), reason: word);
      }
    });
  });

  group('the main button', () {
    final button = HouseMainButton(label: 'Show answer', onPressed: () {});
    final bar = HouseWordsBar(places: _places, current: 0, onPlace: (_) {});

    for (final system in [0.0, 24.0, 28.0]) {
      for (final (words, foot) in [
        ('over the bar', HouseFoot(action: button, bar: bar)),
        (
          'over a quiet action',
          HouseFoot(
            action: button,
            under: HouseUnderAction(label: 'Not now', onPressed: () {}),
          ),
        ),
        ('alone', HouseFoot(action: button)),
      ]) {
        testWidgets('is 100 from the bottom $words, system area $system', (
          tester,
        ) async {
          setView(tester, 390, height: 844, bottom: system);
          await tester.pumpWidget(
            houseApp(home: Scaffold(bottomNavigationBar: foot)),
          );
          expect(
            tester.getRect(find.byType(HouseMainButton)),
            const Rect.fromLTRB(22, 844 - 162, 390 - 22, 844 - 100),
          );
        });
      }
    }

    testWidgets('makes room for three system buttons and for big text', (
      tester,
    ) async {
      setView(tester, 360, height: 780, bottom: 48);
      await tester.pumpWidget(
        houseApp(
          scale: 2,
          home: Scaffold(
            bottomNavigationBar: HouseFoot(
              action: HouseMainButton(
                label: 'Start the evening round',
                onPressed: () {},
              ),
              under: HouseUnderAction(label: 'Not now', onPressed: () {}),
            ),
          ),
        ),
      );
      expectTarget(tester, find.byType(HouseUnderAction));
      expect(
        tester.getRect(find.byType(HouseUnderAction)).bottom,
        lessThanOrEqualTo(780 - 48),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('is sand, or plainly off', (tester) async {
      for (final enabled in [true, false]) {
        await tester.pumpWidget(
          houseApp(
            home: Scaffold(
              body: HouseMainButton(
                label: 'Show answer',
                onPressed: enabled ? () {} : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(HouseMainButton),
            matching: find.byType(Material),
          ),
        );
        expect(
          material.color,
          enabled ? HsMainButton.fill : HsMainButton.disabledFill,
        );
        expect(
          (material.shape! as RoundedRectangleBorder).borderRadius,
          const BorderRadius.all(Radius.circular(22)),
        );
      }
    });

    testWidgets('splits into one strip with the sand part under the thumb', (
      tester,
    ) async {
      setView(tester, 390, height: 844, bottom: 28);
      final given = <String>[];
      await tester.pumpWidget(houseApp(home: _ratings(given)));
      final strip = tester.getRect(find.byType(HouseSplitStrip));
      expect(strip, const Rect.fromLTRB(22, 844 - 162, 390 - 22, 844 - 100));
      final widths = [
        for (final (label, _) in _grades)
          tester.getSize(find.bySemanticsLabel(label)).width,
      ];
      expect(widths[2] / widths[0], moreOrLessEquals(1.7, epsilon: .001));
      expect(widths[0], widths[3]);
      for (final (label, _) in _grades) {
        expectTarget(tester, find.bySemanticsLabel(label));
        await tester.tap(find.text(label));
      }
      expect(given, ['Again', 'Hard', 'Good', 'Easy']);
    });

    testWidgets('keeps whole words in the split strip at 200%', (tester) async {
      setView(tester, 360, height: 780, bottom: 28);
      await tester.pumpWidget(
        houseApp(scale: 2, home: _ratings([], notes: true)),
      );
      final tops = [
        for (final (label, _) in _grades)
          tester.getTopLeft(find.text(label)).dy,
      ];
      expect(tops[0], tops[1]);
      expect(tops[2], greaterThan(tops[1]));
      for (final (label, note) in _grades) {
        _expectOneLine(tester, label);
        _expectOneLine(tester, note);
        expectTarget(tester, find.bySemanticsLabel('$label, $note'));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('objects', () {
    testWidgets('a sheet and a panel lift by colour alone', (tester) async {
      setView(tester, 390, height: 844, bottom: 28);
      await tester.pumpWidget(
        houseApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showHouseSheet<void>(
                  context,
                  title: 'Sleep',
                  builder: (_) => const Column(
                    children: [
                      Text('Seven hours'),
                      HouseTextField(label: 'Note'),
                    ],
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final sheet = tester.widget<Material>(
        find
            .ancestor(
              of: find.text('Seven hours'),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(sheet.color, HsColors.lift);
      expect(sheet.elevation, 0);
      final shape = sheet.shape! as RoundedRectangleBorder;
      expect(shape.side, BorderSide.none);
      expect(
        shape.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(22)),
      );
      // Inside something lifted, a field takes the next lift to stay visible.
      final field = tester.widget<InputDecorator>(find.byType(InputDecorator));
      expect(field.decoration.fillColor, HsColors.lift2);
      expect(tester.takeException(), isNull);
    });
  });

  group('on a wide window', () {
    Widget page({Alignment at = Alignment.topRight, double scale = 1}) =>
        houseApp(
          scale: scale,
          home: Scaffold(
            body: Align(
              alignment: at,
              child: Builder(
                builder: (button) => TextButton(
                  onPressed: () => showHouseSheet<void>(
                    button,
                    under: button,
                    title: 'This card',
                    builder: (_) => Column(
                      children: [
                        for (final word in const ['Like it', 'Hide it', 'Undo'])
                          HouseRuledRow(title: word, onTap: () {}),
                      ],
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
    Rect sheet(WidgetTester tester) => tester.getRect(
      find.ancestor(
        of: find.text('Like it'),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == HsColors.lift,
        ),
      ),
    );

    testWidgets('a sheet opens under its button', (tester) async {
      setView(tester, 840, height: 780, top: 30, bottom: 24);
      for (final (at, down, right) in const [
        (Alignment.topRight, true, true),
        (Alignment.topLeft, true, false),
        (Alignment.bottomRight, false, true),
      ]) {
        await tester.pumpWidget(page(at: at));
        final button = tester.getRect(find.byType(TextButton));
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final box = sheet(tester);
        expect(box.width, HsLayout.menuWidth);
        expect(down ? box.top : box.bottom, down ? button.bottom : button.top);
        // In line with the button, and a little away from the window's edge.
        expect(right ? 840 - box.right : box.left, HsSpace.titleToContent);
        await tester.tapAt(const Offset(420, 400));
        await tester.pumpAndSettle();
        expect(find.text('Like it'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('and stays at the foot of a phone', (tester) async {
      setView(tester, 390, height: 780, bottom: 24);
      await tester.pumpWidget(page());
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(sheet(tester).bottom, 780);
    });

    testWidgets('scrolls when the text is large', (tester) async {
      setView(tester, 700, height: 360);
      await tester.pumpWidget(page(scale: 2));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(sheet(tester).bottom, lessThanOrEqualTo(360));
      await tester.ensureVisible(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Undo')).bottom, lessThan(360));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the main action stands under the page it acts on', (
      tester,
    ) async {
      setView(tester, 1040, height: 780, bottom: 24);
      for (final first in [false, true]) {
        await tester.pumpWidget(
          houseApp(
            home: HouseFrame(
              name: const HouseName('Recall'),
              places: const ['Study', 'Read'],
              current: 0,
              onPlace: (_) {},
              body: HouseTwoPages(
                first: const Center(child: Text('Question')),
                second: const Center(child: Text('Answer')),
                actionUnderFirst: first,
                action: HouseMainButton(label: 'Show answer', onPressed: () {}),
              ),
            ),
          ),
        );
        final button = tester.getRect(find.byType(HouseMainButton));
        final page = tester.getCenter(find.text(first ? 'Question' : 'Answer'));
        expect(button.center.dx, page.dx);
        expect(780 - button.bottom, HsMainButton.fromBottom);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('two pages need room for both at the text size', (
      tester,
    ) async {
      for (final (width, scale, fits) in const [
        (884.0, 1.0, false),
        (999.0, 1.0, false),
        (1000.0, 1.0, true),
        (1000.0, 2.0, false),
        (1200.0, 2.0, true),
      ]) {
        setView(tester, width);
        late bool fit;
        await tester.pumpWidget(
          houseApp(
            scale: scale,
            home: Builder(
              builder: (context) {
                fit = HouseTwoPages.fit(context);
                return const SizedBox();
              },
            ),
          ),
        );
        expect(fit, fits, reason: '$width at $scale');
      }
    });
  });

  group('the room of an unfolded phone', () {
    test('goes to one measure in the middle and larger reading text', () {
      expect(HouseRoom.margin(411), HsLayout.pageMargin);
      expect(HouseRoom.margin(790), (790 - HsLayout.measure) / 2);
      for (final (window, roomy) in const [
        (Size(411, 960), false),
        (Size(790, 884), true),
        (Size(884, 790), true),
        (Size(960, 411), false),
        (Size(1440, 900), false),
      ]) {
        expect(HouseRoom.roomy(window), roomy, reason: '$window');
      }
    });

    testWidgets('makes reading text larger and nothing else', (tester) async {
      late TextStyle style;
      final page = houseApp(
        home: Builder(
          builder: (context) {
            style = HouseRoom.reading(context, HsType.reading);
            return const SizedBox();
          },
        ),
      );
      setView(tester, 411, height: 960);
      await tester.pumpWidget(page);
      expect(style, HsType.reading);
      tester.view.physicalSize = const Size(790, 884);
      await tester.pumpAndSettle();
      expect(style.fontSize, HsType.reading.fontSize! * HsLayout.readingGrowth);
      expect(style.height, HsType.reading.height);
    });
  });

  group('the big number', () {
    testWidgets('is thin, and grows with the text while it fits', (
      tester,
    ) async {
      setView(tester, 360);
      double shown() => tester.widget<Text>(find.text('88')).style!.fontSize!;
      Widget at(double scale, double width) => houseApp(
        scale: scale,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: const HouseBigNumber(value: '88', unit: '/100'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(at(1, 316));
      expect(shown(), 96);
      final style = tester.widget<Text>(find.text('88')).style!;
      expect(style.fontWeight, FontWeight.w300);
      expect(style.letterSpacing, moreOrLessEquals(-.045 * 96, epsilon: .01));
      await tester.pumpWidget(at(2, 316));
      expect(shown(), 192);
      await tester.pumpWidget(at(2, 160));
      expect(shown(), inExclusiveRange(96, 192));
      expect(tester.getSize(find.text('88')).width, lessThanOrEqualTo(160));
      expect(tester.takeException(), isNull);
    });
  });

  group('the sea line', () {
    const size = Size(300, 84);
    HouseSeaLinePainter painter(List<double?> values) => HouseSeaLinePainter(
      progress: const AlwaysStoppedAnimation(1),
      values: values,
      low: 0,
      high: 100,
    );

    test(
      'puts every value in its place and leaves a gap for a missing one',
      () {
        final points = painter([0, 50, null, 100]).points(size);
        expect(points[0], const Offset(0, 84));
        expect(points[1]!.dy, 42);
        expect(points[2], isNull);
        expect(points[3]!.dy, 0);
        expect(
          points[3]!.dx,
          lessThan(size.width),
          reason: 'room for the glow',
        );
      },
    );

    testWidgets('glows at the last value, and not when that one is missing', (
      tester,
    ) async {
      final light = await _brightest(tester, painter([20, 60, 50, 80]), size);
      expect(light, HsColors.seaLight);
      final dark = await _brightest(tester, painter([20, 60, 80, null]), size);
      expect(dark, isNot(HsColors.seaLight));
    });

    testWidgets('draws itself once', (tester) async {
      Widget line({bool still = false}) => houseApp(
        reduceMotion: still,
        home: const Scaffold(
          body: HouseSeaLine(
            values: [40, 60, 55],
            summary: 'HRV, 55 ms, steady',
            seenKey: 'hrv',
          ),
        ),
      );
      double drawn() =>
          (tester
                      .widget<CustomPaint>(
                        find.descendant(
                          of: find.byType(HouseSeaLine),
                          matching: find.byType(CustomPaint),
                        ),
                      )
                      .painter!
                  as HouseSeaLinePainter)
              .progress
              .value;
      await tester.pumpWidget(line());
      expect(drawn(), 0);
      expect(find.bySemanticsLabel('HRV, 55 ms, steady'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 60));
      expect(drawn(), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(drawn(), 1);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(line());
      expect(drawn(), 1, reason: 'he has seen this one');
    });

    testWidgets('is simply there under reduced motion', (tester) async {
      await tester.pumpWidget(
        houseApp(
          reduceMotion: true,
          home: const Scaffold(
            body: HouseSeaLine(values: [40, 60], summary: 'HRV'),
          ),
        ),
      );
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('type', () {
    test('nothing is set under 13, and big numbers are weight 300', () {
      for (final style in [
        HsType.name,
        HsType.display,
        HsType.displayLarge,
        HsType.section,
        HsType.lead,
        HsType.body,
        HsType.label,
        HsType.button,
        HsType.word,
        HsType.numeral,
        HsType.supporting,
        HsType.caption,
        HsType.reading,
        HsType.readingStrong,
        HsType.readingTitle,
      ]) {
        expect(style.fontSize, greaterThanOrEqualTo(HsA11y.smallestTextSize));
      }
      expect(HsType.display.fontWeight, FontWeight.w300);
      expect(HsType.displayLarge.fontWeight, FontWeight.w300);
    });

    testWidgets('the one font file really draws thin, regular and bold', (
      tester,
    ) async {
      final ink = <double>[];
      for (final weight in [
        FontWeight.w300,
        FontWeight.w400,
        FontWeight.w600,
      ]) {
        ink.add(
          await _ink(tester, HsType.display.copyWith(fontWeight: weight)),
        );
      }
      expect(ink[0], lessThan(ink[1] * .95));
      expect(ink[1], lessThan(ink[2] * .95));
    });
  });
}

const _places = ['Today', 'Sleep', 'Log', 'Trends'];
const _grades = [
  ('Again', '10 min'),
  ('Hard', '2 days'),
  ('Good', '5 days'),
  ('Easy', '9 days'),
];
final _mark = find.byKey(const ValueKey('mark'));
final _dot = find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is HouseDotPainter,
);

Widget _frame({
  HouseName name = const HouseName('Journal'),
  int current = 0,
  ValueChanged<int>? onPlace,
  Widget? action,
}) => HouseFrame(
  name: name,
  action: action,
  places: _places,
  current: current,
  onPlace: onPlace ?? (_) {},
  body: ListView(
    padding: const EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
    children: const [HouseTopRow(), TextField()],
  ),
);

Widget _ratings(List<String> given, {bool notes = false}) => HouseFrame(
  name: const HouseName('Journal'),
  places: _places,
  current: 0,
  onPlace: (_) {},
  action: HouseSplitStrip(
    main: 2,
    parts: [
      for (final (label, note) in _grades)
        HouseSplitPart(
          label,
          note: notes ? note : null,
          onPressed: () => given.add(label),
        ),
    ],
  ),
  body: const SizedBox(),
);

void _expectOneLine(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  expect(
    paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    ),
    hasLength(1),
    reason: '$text must stay whole',
  );
}

Future<List<int>> _pixels(
  WidgetTester tester,
  Size size,
  void Function(Canvas canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  final bytes = await tester.runAsync(() async {
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

Future<Color> _brightest(
  WidgetTester tester,
  CustomPainter painter,
  Size size,
) async {
  final bytes = await _pixels(tester, size, (canvas) {
    canvas.drawColor(HsColors.ground, BlendMode.src);
    painter.paint(canvas, size);
  });
  var best = HsColors.ground;
  for (var i = 0; i < bytes.length; i += 4) {
    final color = Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]);
    if (color.computeLuminance() > best.computeLuminance()) best = color;
  }
  return best;
}

/// How much of a picture of "88" in [style] is covered by ink.
Future<double> _ink(WidgetTester tester, TextStyle style) async {
  final text = TextPainter(
    text: TextSpan(text: '88', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final bytes = await _pixels(
    tester,
    text.size,
    (canvas) => text.paint(canvas, Offset.zero),
  );
  text.dispose();
  var ink = 0;
  for (var i = 3; i < bytes.length; i += 4) {
    ink += bytes[i];
  }
  return ink / 255;
}
