import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

import 'support/harness.dart';

/// The family's drawings, made again from the kit's own parts. Set
/// HOUSE_STYLE_BOARDS to a directory to get the pictures and compare them.
void main() {
  setUpAll(loadHouseFonts);

  testWidgets('the shared parts board', (tester) async {
    setView(tester, 1326, height: 952);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: houseApp(home: const _PartsBoard()),
      ),
    );
    // The working dot breathes for ever, so do not wait for it to settle.
    await tester.pump();
    await tester.pump(HsMotion.breath ~/ 2);
    expect(tester.takeException(), isNull);
    await savePicture(tester, boundary, 'flutter-parts');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('two first pages on a phone at ${scale}x text', (tester) async {
      final size = scale == 1 ? const Size(390, 844) : const Size(360, 780);
      setView(tester, size.width, height: size.height, top: 47, bottom: 28);
      for (final (name, page) in [
        ('study', const _StudyPage()),
        ('today', const _TodayPage()),
      ]) {
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: houseApp(scale: scale, home: page),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await savePicture(
          tester,
          boundary,
          'flutter-$name-${(scale * 100).round()}',
        );
      }
    });
  }

  testWidgets('a first page on an unfolded phone', (tester) async {
    setView(tester, 790, height: 884, top: 36, bottom: 24);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: houseApp(home: const _StudyPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await savePicture(tester, boundary, 'flutter-study-unfolded');
  });

  testWidgets('two pages on a laptop, and a menu under its button', (
    tester,
  ) async {
    setView(tester, 1040, height: 780, top: 36, bottom: 24);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: houseApp(home: const _TwoPages()),
      ),
    );
    await tester.pumpAndSettle();
    await savePicture(tester, boundary, 'flutter-wide');
    await tester.tap(find.byType(HouseMoreButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await savePicture(tester, boundary, 'flutter-wide-menu');
  });
}

class _TwoPages extends StatelessWidget {
  const _TwoPages();

  static Widget _page(String text, TextStyle style) => Padding(
    padding: const EdgeInsets.all(HsLayout.pageMargin),
    child: Text(text, style: style),
  );

  @override
  Widget build(BuildContext context) => HouseFrame(
    name: const HouseName('Recall'),
    places: const ['Study', 'Read', 'Stats'],
    current: 0,
    onPlace: (_) {},
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
          child: HouseTopRow(
            trailing: Builder(
              builder: (button) => HouseMoreButton(
                onPressed: () => showHouseSheet<void>(
                  context,
                  under: button,
                  builder: (_) => const Column(
                    children: [
                      HouseRuledRow(title: 'Settings'),
                      HouseRuledRow(title: 'Help'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: HouseTwoPages(
            first: _page(
              'Temperature: you raise it from 1 to 2. What happens to the '
              'words a model picks?',
              HsType.readingTitle,
            ),
            second: _page(
              'They spread out, so unlikely words get picked more often.',
              HsType.readingStrong,
            ),
            action: HouseMainButton(label: 'Show answer', onPressed: () {}),
          ),
        ),
      ],
    ),
  );
}

class _PartsBoard extends StatelessWidget {
  const _PartsBoard();

  Widget _part(String title, String text, double zoom, Widget child) =>
      SizedBox(
        width: 567,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: HsType.label.copyWith(fontSize: 26, height: 34 / 26),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 88,
              child: Text(
                text,
                style: HsType.lead.copyWith(
                  color: HsColors.soft,
                  fontSize: 20,
                  height: 29 / 20,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              height: 236,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: HsColors.ground,
                borderRadius: BorderRadius.all(Radius.circular(32)),
              ),
              child: FittedBox(
                child: SizedBox(
                  width: 567 / zoom,
                  height: 236 / zoom,
                  child: child,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _name(String name, HouseDot dot, String words) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HouseName(name, dot: dot),
      Text(words, style: HsType.caption.copyWith(fontSize: 10)),
    ],
  );

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF0A0B0C),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(60, 56, 60, 0),
      child: Wrap(
        spacing: 72,
        runSpacing: 60,
        children: [
          _part(
            'The name and its dot',
            'Every app opens on its name, in the same corner. The dot is the '
                'only status light: still when all is well, breathing when it’s '
                'working, peach when it needs you.',
            38 / 21,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40 * 21 / 38),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _name('Recall', HouseDot.still, 'All well'),
                  _name('Track', HouseDot.working, 'Working'),
                  _name('Pause', HouseDot.needsYou, 'Needs you'),
                ],
              ),
            ),
          ),
          _part(
            'Sand is what you touch',
            'One sand button, always at the same height, so your thumb finds it '
                'without looking. Chosen words sit on a quiet sand wash.',
            1.235,
            Padding(
              padding: const EdgeInsets.all(34 / 1.235),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HouseMainButton(label: 'Show answer', onPressed: () {}),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final (word, chosen) in const [
                        ('Meditate', true),
                        ('Code', false),
                        ('Walk', true),
                        ('Surf', false),
                      ])
                        HouseChoiceChip(
                          label: word,
                          selected: chosen,
                          onTap: () {},
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _part(
            'Sea is what’s real',
            'Anything measured is drawn in pale sea light, over the band of '
                'what’s usual for you. The only thing that glows is now.',
            1.2,
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 34 / 1.2, vertical: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HouseBigNumber(value: '58', unit: 'ms, steady', size: 58),
                  SizedBox(height: 6),
                  HouseSeaLine(
                    summary: 'HRV, 58 ms, steady',
                    values: _line,
                    usual: HouseUsual(26, 78),
                    low: 0,
                    high: 104,
                  ),
                ],
              ),
            ),
          ),
          _part(
            'Words, not icons',
            'The places in an app are plain words along the bottom. The line '
                'above them lights up over where you are.',
            22 / 15,
            Column(
              children: [
                const SizedBox(height: 84 * 15 / 22),
                HouseWordsBar(
                  places: const ['Today', 'Sleep', 'Log', 'Trends'],
                  current: 1,
                  onPlace: (_) {},
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// The drawing's curve, read off at even steps and turned the right way up.
const _line = <double?>[
  56, 62, 63, 54, 41, 34, 38, 52, 62, 61, 55, 49, 46, 45, 48, 55, 64, //
];

class _StudyPage extends StatelessWidget {
  const _StudyPage();

  @override
  Widget build(BuildContext context) => HouseFrame(
    name: const HouseName('Recall'),
    places: const ['Study', 'Read', 'Stats'],
    current: 0,
    onPlace: (_) {},
    action: HouseSplitStrip(
      main: 2,
      parts: [
        for (final word in const ['Again', 'Hard', 'Good', 'Easy'])
          HouseSplitPart(word, onPressed: () {}),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
      children: [
        HouseTopRow(trailing: HouseMoreButton(onPressed: () {})),
        const SizedBox(height: 42),
        const Text(
          'Temperature: you raise it from 1 to 2. What happens to the words a '
          'model picks?',
          style: HsType.readingTitle,
        ),
        const Divider(height: 28 + 26 + 1),
        const Text(
          'They spread out, so unlikely words get picked more often.',
          style: HsType.readingStrong,
        ),
        const SizedBox(height: 14),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(
                text: 'Picture:',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              TextSpan(
                text:
                    ' a sharp peak worn down into a low hill. The order stays '
                    'the same, the gaps shrink.',
              ),
            ],
          ),
          style: HsType.reading.copyWith(color: HsColors.soft),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () {},
            child: const Text('Read about temperature'),
          ),
        ),
      ],
    ),
  );
}

class _TodayPage extends StatelessWidget {
  const _TodayPage();

  Widget _score(String name, int value, Color color, [String? note]) => Padding(
    padding: const EdgeInsets.only(top: 15),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: name,
                  style: HsType.supporting.copyWith(color: HsColors.text),
                  children: [
                    if (note != null)
                      TextSpan(
                        text: '  $note',
                        style: const TextStyle(color: HsColors.quiet),
                      ),
                  ],
                ),
              ),
            ),
            Text('$value', style: HsType.word.copyWith(color: HsColors.text)),
          ],
        ),
        const SizedBox(height: 7),
        LinearProgressIndicator(value: value / 100, color: color),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => HouseFrame(
    name: const HouseName('Track'),
    places: const ['Today', 'Sleep', 'Log', 'Trends'],
    current: 0,
    onPlace: (_) {},
    body: ListView(
      padding: const EdgeInsets.symmetric(horizontal: HsLayout.pageMargin),
      children: [
        HouseTopRow(trailing: HouseMoreButton(onPressed: () {})),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                'Readiness',
                style: HsType.body.copyWith(color: HsColors.soft),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                color: HsColors.good,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: 7),
            ),
            const SizedBox(width: 7),
            Text('Green', style: HsType.body.copyWith(color: HsColors.soft)),
          ],
        ),
        const HouseBigNumber(value: '88', unit: '/100'),
        const Text('A good day to push hard.', style: HsType.lead),
        _score('Sleep', 99, HsColors.good),
        _score('Recovery (HRV)', 62, HsColors.care),
        _score('Resting HR', 100, HsColors.good),
        _score('Prior-day strain', 100, HsColors.good, '35 min'),
        _score('Skin temp', 97, HsColors.good, '+0.1 °C'),
        const SizedBox(height: 22),
        const HouseStatStrip(
          stats: [
            HouseStat(value: '6h 57m', caption: 'Sleep'),
            HouseStat(value: '55 ms', caption: 'HRV'),
            HouseStat(value: '52', caption: 'Resting HR'),
            HouseStat(value: '2.4k', caption: 'Steps'),
          ],
        ),
        const HouseRuledRow(title: 'Food', trailing: Text('3 green, 2 yellow')),
        const Divider(),
        const HouseRuledRow(title: 'Head', trailing: Text('Not logged yet')),
      ],
    ),
  );
}
