import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

import 'support/harness.dart';

const _destinations = [
  HouseDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'Today',
  ),
  HouseDestination(
    icon: Icons.list_alt_outlined,
    selectedIcon: Icons.list_alt,
    label: 'Entries',
  ),
  HouseDestination(
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    label: 'Trends',
  ),
];
const _settings = HouseDestination(
  icon: Icons.settings_outlined,
  selectedIcon: Icons.settings,
  label: 'Settings',
);
const _labels = ['Notifications', 'Cruciferous', 'Supplements'];

void main() {
  setUpAll(loadHouseFonts);

  for (final width in [320.0, 412.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('navigation and headers at $width dp with ${scale}x text', (
        tester,
      ) async {
        setView(tester, width);
        var selected = 0;
        var back = 0;
        var action = 0;
        await tester.pumpWidget(
          houseApp(
            scale: scale,
            home: StatefulBuilder(
              builder: (context, setState) => HouseScaffold(
                railLeading: const Text('Journal'),
                destinations: _destinations,
                selectedIndex: selected,
                onDestinationSelected: (index) =>
                    setState(() => selected = index),
                body: ListView(
                  children: [
                    HousePageHeader(
                      title: 'Daily summary',
                      contextLine: '811 entries · 23 new',
                      actions: [
                        HouseHeaderAction(
                          icon: Icons.settings_outlined,
                          label: 'Settings',
                          onPressed: () => action++,
                        ),
                      ],
                      overflowBuilder: (_) => const Padding(
                        padding: EdgeInsets.all(HsSpace.panelPadding),
                        child: Text('More options'),
                      ),
                    ),
                    HousePushedHeader(
                      title: 'Entry details',
                      onBack: () => back++,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(find.byType(HouseBottomBar), findsOneWidget);
        expect(find.byType(HouseRail), findsNothing);
        expect(
          tester.getTopLeft(find.text('Daily summary')).dx,
          HsLayout.pageMargin,
        );
        expect(
          tester.getSize(find.byType(HouseBottomBar)).height,
          scale == 1 ? HsBar.height : greaterThanOrEqualTo(HsBar.height),
        );
        expectTarget(tester, find.byTooltip('Settings'));
        expectTarget(tester, find.byType(BackButton));
        expectTarget(tester, find.bySemanticsLabel('Today'));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Today')),
          matchesSemantics(
            label: 'Today',
            isButton: true,
            isSelected: true,
            hasSelectedState: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        _place(tester, 'Today', current: true);
        _place(tester, 'Entries', current: false);
        expect(find.byIcon(Icons.home), findsNothing);
        expect(find.byIcon(Icons.home_outlined), findsNothing);

        await tester.tap(find.byTooltip('Settings'));
        await tester.tap(find.byType(BackButton));
        await tester.tap(find.text('Entries'));
        await tester.pumpAndSettle();
        expect([action, back, selected], [1, 1, 1]);
        _place(tester, 'Entries', current: true);
        _place(tester, 'Today', current: false);
        await tester.tap(find.byTooltip('More actions'));
        await tester.pumpAndSettle();
        expect(find.text('More options'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'panels, rows, numbers and states at $width dp with ${scale}x text',
        (tester) async {
          setView(tester, width, height: 1600);
          var retry = 0;
          var tap = 0;
          await tester.pumpWidget(
            houseApp(
              scale: scale,
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HsLayout.pageMargin,
                  ),
                  children: [
                    const HousePanel(
                      child: Column(
                        children: [
                          HouseDisplayNumber(value: '91', unit: 'points'),
                          HouseStatStrip(
                            stats: [
                              HouseStat(value: '42 ms', caption: 'Average'),
                              HouseStat(value: '84 m', caption: 'Distance'),
                              HouseStat(value: '11', caption: 'Entries'),
                              HouseStat(value: '2', caption: 'Today'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    HouseSection(
                      title: 'Details',
                      rows: [
                        HouseRuledRow(
                          title: 'Recent entries',
                          supporting: 'Updated yesterday',
                          trailing: const Text('11 total'),
                          chevron: true,
                          onTap: () => tap++,
                        ),
                        const HouseDisclosureRow(
                          title: 'What changed',
                          supporting: 'Read the full summary',
                          detail: Text('Additional details'),
                        ),
                      ],
                    ),
                    const HouseLoadingSkeleton(),
                    const HouseEmptyState(
                      message: 'No entries yet.',
                      nextStep: Text('Add one to begin.'),
                    ),
                    HouseErrorState(
                      message: 'Could not load entries.',
                      onRetry: () => retry++,
                    ),
                    const HouseStatusBanner(
                      message: 'Saved successfully.',
                      status: HouseStatus.success,
                    ),
                    const HousePendingLine(count: 3),
                    const HousePendingLine(count: 0),
                  ],
                ),
              ),
            ),
          );
          final panel = tester.widget<Material>(
            find
                .descendant(
                  of: find.byType(HousePanel),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(panel.color, HsColors.lift);
          expect(panel.elevation, hsElevation);
          expect(panel.shape, isNull, reason: 'an object has no outline');
          final number = tester.widget<Text>(find.text('91')).style!;
          expect(number.fontWeight, FontWeight.w300);
          expect(
            number.fontSize,
            greaterThanOrEqualTo(HsType.display.fontSize!),
          );
          expect(
            tester.widget<Text>(find.text('points')).style!.color,
            HsColors.quiet,
          );
          expect(find.bySemanticsLabel('Loading'), findsOneWidget);
          expect(find.text('Waiting to sync · 3'), findsOneWidget);
          expect(find.text('Waiting to sync · 0'), findsNothing);
          final row = find.byType(HouseRuledRow);
          expect(
            tester.getSize(row).height,
            greaterThanOrEqualTo(HsLayout.rowMinHeight),
          );
          expectTarget(tester, row);
          expectTarget(tester, find.widgetWithText(OutlinedButton, 'Retry'));
          await tester.tap(row);
          await tester.tap(find.text('Retry'));
          await tester.tap(find.text('What changed'));
          await tester.pumpAndSettle();
          expect([tap, retry], [1, 1]);
          expect(find.text('Additional details'), findsOneWidget);
          await tester.tap(find.text('What changed'));
          await tester.pumpAndSettle();
          expect(find.text('Additional details'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('choices at $width dp with ${scale}x text', (tester) async {
        setView(tester, width);
        var tile = 0;
        var chip = true;
        var segment = 0;
        var count = 3;
        await tester.pumpWidget(
          houseApp(
            scale: scale,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => ListView(
                  children: [
                    HouseChoiceChip(
                      label: 'Include archived',
                      selected: chip,
                      onTap: () => setState(() => chip = !chip),
                    ),
                    HouseChoiceTileGrid(
                      children: [
                        for (final (index, label) in _labels.indexed)
                          HouseChoiceTile(
                            label: label,
                            selected: index == tile,
                            onTap: () => setState(() => tile = index),
                          ),
                      ],
                    ),
                    HouseSegmented<int>(
                      options: const {0: 'Week', 1: 'Month', 2: 'Year'},
                      selected: segment,
                      onChanged: (value) => setState(() => segment = value),
                    ),
                    HouseCountTile(
                      label: 'Green',
                      count: '$count',
                      onTap: () => setState(() => count++),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        for (final label in [
          ..._labels,
          'Include archived',
          'Week',
          'Month',
          'Year',
        ]) {
          expectTarget(tester, find.bySemanticsLabel(label));
        }
        expectTarget(tester, find.byType(HouseCountTile));
        for (final label in _labels) {
          final finder = find.text(label);
          final paragraph = tester.renderObject<RenderParagraph>(finder);
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: label.length),
          );
          expect(boxes, hasLength(1), reason: '$label must stay on one line');
          expect(boxes.single.left, greaterThanOrEqualTo(0));
          expect(
            boxes.single.right,
            lessThanOrEqualTo(paragraph.size.width + 0.01),
          );
        }
        if (scale == 1 && width == 412) {
          expect(
            _labels
                .map((label) => tester.getTopLeft(find.text(label)).dy)
                .toSet(),
            hasLength(1),
          );
        }
        _choiceColor(tester, 'Notifications', selected: true);
        _choiceColor(tester, 'Cruciferous', selected: false);
        _choiceColor(tester, 'Include archived', selected: true);
        _choiceColor(tester, 'Week', selected: true);
        expect(find.byIcon(Icons.check), findsNothing);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Notifications')),
          matchesSemantics(
            label: 'Notifications',
            isButton: true,
            isToggled: true,
            hasToggledState: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        final countBox = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(HouseCountTile),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(countBox.color, HsColors.lift);

        await tester.tap(find.text('Cruciferous'));
        await tester.tap(find.text('Include archived'));
        await tester.tap(find.text('Month'));
        await tester.tap(find.text('Green'));
        await tester.pumpAndSettle();
        _choiceColor(tester, 'Cruciferous', selected: true);
        _choiceColor(tester, 'Include archived', selected: false);
        _choiceColor(tester, 'Month', selected: true);
        expect(find.text('4'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'auth and keyboard interaction at $width dp with ${scale}x text',
        (tester) async {
          setView(tester, width);
          var signOuts = 0;
          final signedIn = ValueNotifier(false);
          addTearDown(signedIn.dispose);
          await tester.pumpWidget(
            houseApp(
              scale: scale,
              home: KeyboardFocusOutline(
                child: Scaffold(
                  body: HouseAuthGate(
                    signedIn: signedIn,
                    signedOutBuilder: (_) => const Text('Sign in to continue'),
                    signedInBuilder: (_) => HouseSignOutButton(
                      onSignOut: () async {
                        signOuts++;
                        signedIn.value = false;
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(find.text('Sign in to continue'), findsOneWidget);
          signedIn.value = true;
          await tester.pump();
          final button = find.widgetWithText(OutlinedButton, 'Sign out');
          expectTarget(tester, button);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(_focusPainter(tester).rect, isNotNull);
          expect(KeyboardFocusPainter.width, HsStroke.focus);
          expect(KeyboardFocusPainter.offset, HsStroke.focusOffset);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text('Sign out?'), findsOneWidget);
          expect(_focusPainter(tester).rect, isNull);
          await tester.tap(find.text('Cancel'));
          await tester.pumpAndSettle();
          expect(signOuts, 0);
          await tester.tap(button);
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
          await tester.pumpAndSettle();
          expect(find.text('Sign in to continue'), findsOneWidget);
          expect(signOuts, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('a field being typed in gets one ring, its own', (tester) async {
    await tester.pumpWidget(
      houseApp(
        home: KeyboardFocusOutline(
          child: Scaffold(
            body: Column(
              children: [
                const TextField(),
                const TextField(readOnly: true),
                TextButton(onPressed: () {}, child: const Text('Next')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.hasAnyClients, isTrue);
    expect(_focusPainter(tester).rect, isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_focusPainter(tester).rect, isNotNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_focusPainter(tester).rect, tester.getRect(find.byType(TextButton)));
  });

  testWidgets('rail keeps labels on one line at 2x text with minimal growth', (
    tester,
  ) async {
    setView(tester, 600);
    await tester.pumpWidget(
      houseApp(
        scale: 2,
        home: HouseScaffold(
          destinations: _destinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          settings: _settings,
          onSettings: () {},
          body: const Text('Page'),
        ),
      ),
    );
    final railWidth = tester.getSize(find.byType(HouseRail)).width;
    expect(railWidth, greaterThanOrEqualTo(HsRail.width));
    // Grows only to fit the widest label plus the page margin each side.
    expect(railWidth, lessThanOrEqualTo(HsRail.width * 1.5));
    final oneLine = HsBar.wordStyle.height! * HsBar.wordStyle.fontSize! * 2;
    for (final label in ['Today', 'Entries', 'Trends', 'Settings']) {
      expect(
        tester.getSize(find.text(label)).height,
        lessThanOrEqualTo(oneLine + 0.5),
        reason: '$label wrapped',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('rail, Settings, and page margins switch at the token widths', (
    tester,
  ) async {
    setView(tester, 599);
    var selected = 0;
    var settings = 0;
    await tester.pumpWidget(
      houseApp(
        home: StatefulBuilder(
          builder: (context, setState) => HouseScaffold(
            railLeading: const Text('Journal'),
            destinations: _destinations,
            selectedIndex: selected,
            onDestinationSelected: (index) => setState(() => selected = index),
            settings: _settings,
            onSettings: () => settings++,
            body: const Align(
              alignment: Alignment.topLeft,
              child: Text('Page'),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(HouseBottomBar), findsOneWidget);
    for (final width in [600.0, 839.0, 840.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pump();
      expect(find.byType(HouseBottomBar), findsNothing);
      expect(tester.getSize(find.byType(HouseRail)).width, HsRail.width);
      final margin = width >= HsLayout.wideFrom
          ? HsLayout.pageMarginWide
          : HsLayout.pageMargin;
      expect(tester.getTopLeft(find.text('Page')).dx, HsRail.width + margin);
      expect(
        tester.getTopLeft(find.text('Journal')).dy,
        lessThan(tester.getTopLeft(find.text('Today')).dy),
      );
      expect(tester.getBottomLeft(find.text('Settings')).dy, greaterThan(750));
    }
    await tester.tap(find.text('Trends'));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect([selected, settings], [2, 1]);
    _place(tester, 'Trends', current: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stream gate shows the latest sign-in state and fails closed', (
    tester,
  ) async {
    final signedIn = StreamController<bool>(sync: true);
    addTearDown(signedIn.close);
    await tester.pumpWidget(
      houseApp(
        home: Scaffold(
          body: HouseAuthGate.stream(
            signedIn: signedIn.stream,
            signedInBuilder: (_) => const Text('Signed in'),
            signedOutBuilder: (_) => const Text('Signed out'),
          ),
        ),
      ),
    );
    expect(find.text('Signed out'), findsOneWidget);
    signedIn.add(true);
    await tester.pump();
    expect(find.text('Signed in'), findsOneWidget);
    signedIn.addError(StateError('Sign-in state unavailable'));
    await tester.pump();
    expect(find.text('Signed out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tab changes preserve state and skip fades under reduced motion',
    (tester) async {
      var index = 0;
      var reduce = false;
      late StateSetter setTab;
      final notifier = ValueNotifier((active: 1, other: 0));
      addTearDown(notifier.dispose);
      var builds = 0;
      final first = ListenableSelector<int>(
        listenable: notifier,
        select: () => notifier.value.active,
        builder: (context) {
          builds++;
          return Text('First: ${notifier.value.active}');
        },
      );
      await tester.pumpWidget(
        houseApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setTab = setState;
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduce),
                child: Scaffold(
                  body: SmoothIndexedStack(
                    index: index,
                    children: [first, const Text('Second')],
                  ),
                ),
              );
            },
          ),
        ),
      );
      final firstElement = tester.element(find.byType(ListenableSelector<int>));
      notifier.value = (active: 1, other: 2);
      await tester.pump();
      expect(builds, 1);
      notifier.value = (active: 2, other: 2);
      await tester.pump();
      expect(builds, 2);
      setTab(() => index = 1);
      await tester.pump();
      expect(find.text('First: 2'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      expect(_pageOpacity(tester, 'Second'), 0);
      await tester.pump(HsMotion.page);
      expect(_pageOpacity(tester, 'Second'), 1);

      setTab(() {
        index = 0;
        reduce = true;
      });
      await tester.pump();
      expect(_pageOpacity(tester, 'First: 2'), 1);
      expect(
        tester.element(find.byType(ListenableSelector<int>)),
        same(firstElement),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scroll behavior supports trackpad and preserves mouse gestures',
    (tester) async {
      const behavior = AppScrollBehavior();
      await tester.pumpWidget(
        houseApp(
          home: const Scaffold(
            body: ScrollConfiguration(
              behavior: behavior,
              child: SingleChildScrollView(
                child: SizedBox(height: 1000, width: double.infinity),
              ),
            ),
          ),
        ),
      );
      expect(behavior.dragDevices, contains(PointerDeviceKind.trackpad));
      expect(behavior.dragDevices, isNot(contains(PointerDeviceKind.mouse)));
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      await tester.drag(find.byType(Scrollable), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(scrollable.position.pixels, greaterThan(0));
    },
  );

  for (final width in [320.0, 412.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'text field label sits above the field at $width dp, ${scale}x text',
        (tester) async {
          setView(tester, width);
          await tester.pumpWidget(
            houseApp(
              scale: scale,
              home: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(HsLayout.pageMargin),
                  child: HouseTextField(
                    label: 'Entry name',
                    errorText: 'Name is required',
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final label = tester.getRect(find.text('Entry name'));
          final field = tester.getRect(find.byType(InputDecorator));
          expect(label.bottom, lessThanOrEqualTo(field.top));
          expect(field.height, greaterThanOrEqualTo(HsLayout.touchTarget));
          expect(field.width, greaterThanOrEqualTo(HsLayout.touchTarget));
          expect(
            tester.getSemantics(find.byType(TextField)),
            isSemantics(label: 'Entry name'),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('renders the 412 dp kit sheet', (tester) async {
    setView(tester, 412, height: 1700);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: houseApp(
          home: HouseScaffold(
            railLeading: const Text('Journal'),
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: ListView(
              children: [
                HousePageHeader(
                  title: 'Daily summary',
                  contextLine: 'Sat 24 Oct · 23 new',
                  actions: [
                    HouseHeaderAction(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onPressed: () {},
                    ),
                  ],
                  overflowBuilder: (_) => const Text('More options'),
                ),
                const SizedBox(height: HsSpace.titleToContent),
                const HousePanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HouseDisplayNumber(value: '91', unit: '/100'),
                      SizedBox(height: HsSpace.titleToContent),
                      HouseStatStrip(
                        stats: [
                          HouseStat(value: '7h 52m', caption: 'Time recorded'),
                          HouseStat(value: '23', caption: 'New entries'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HsSpace.betweenSections),
                HouseSection(
                  title: 'Entries',
                  rows: [
                    HouseRuledRow(
                      title: 'Recent entries',
                      supporting: 'Updated yesterday',
                      trailing: const Text('11 total'),
                      chevron: true,
                      onTap: () {},
                    ),
                    const HouseDisclosureRow(
                      title: 'What changed',
                      detail: Text('Additional details'),
                    ),
                  ],
                ),
                const SizedBox(height: HsSpace.betweenSections),
                const HouseSectionLabel('Date range'),
                const SizedBox(height: HsSpace.titleToContent),
                HouseSegmented<int>(
                  options: const {0: 'Week', 1: 'Month', 2: 'Year'},
                  selected: 0,
                  onChanged: (_) {},
                ),
                const SizedBox(height: HsSpace.titleToContent),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HouseChoiceChip(
                    label: 'Include archived',
                    selected: true,
                    onTap: () {},
                  ),
                ),
                const SizedBox(height: HsSpace.titleToContent),
                HouseChoiceTileGrid(
                  children: [
                    HouseChoiceTile(
                      label: 'Notifications',
                      selected: true,
                      onTap: () {},
                    ),
                    HouseChoiceTile(
                      label: 'Supplements',
                      selected: false,
                      onTap: () {},
                    ),
                    const HouseCountTile(label: 'Green', count: '3'),
                  ],
                ),
                const SizedBox(height: HsSpace.betweenSections),
                const HouseSectionLabel('Sync status'),
                const SizedBox(height: HsSpace.titleToContent),
                const HouseStatusBanner(
                  message: 'All entries saved.',
                  status: HouseStatus.success,
                ),
                const SizedBox(height: HsSpace.relatedLines),
                const HousePendingLine(count: 3),
                const SizedBox(height: HsSpace.betweenSections),
                const HouseSectionLabel('Loading'),
                const SizedBox(height: HsSpace.titleToContent),
                const HouseLoadingSkeleton(),
                const SizedBox(height: HsSpace.betweenSections),
                const HouseEmptyState(message: 'No entries yet today.'),
                const SizedBox(height: HsSpace.titleToContent),
                HouseErrorState(
                  message: 'Could not load entries.',
                  onRetry: () {},
                ),
                const SizedBox(height: HsSpace.betweenSections),
                HousePushedHeader(title: 'Entry details', onBack: () {}),
                const SizedBox(height: HsSpace.titleToContent),
                const HouseTextField(label: 'Entry name'),
                const SizedBox(height: HsSpace.titleToContent),
                Wrap(
                  spacing: HsSpace.relatedLines,
                  runSpacing: HsSpace.relatedLines,
                  children: [
                    FilledButton(
                      onPressed: () {},
                      child: const Text('Add entry'),
                    ),
                    const FilledButton(
                      onPressed: null,
                      child: Text('Unavailable'),
                    ),
                    HouseSignOutButton(onSignOut: () async {}),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final output = Platform.environment['HOUSE_STYLE_SHEET'];
    if (output == null) return;
    final renderer =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await renderer.toImage(pixelRatio: 2);
      try {
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        final file = File(output);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(
          png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        );
      } finally {
        image.dispose();
      }
    });
  });

  test(
    'Material theme uses the source fonts, flat controls and one accent',
    () {
      final theme = buildHouseTheme();
      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, HsColors.accent);
      expect(
        buildHouseTheme(accent: HsStatus.info).colorScheme.primary,
        HsStatus.info,
      );
      expect(theme.scaffoldBackgroundColor, HsColors.canvas);
      final body = theme.textTheme.bodyMedium!;
      expect(body.fontFamily, HsType.body.fontFamily);
      expect(body.fontSize, HsType.body.fontSize);
      expect(body.fontWeight, HsType.body.fontWeight);
      expect(body.color, HsType.body.color);
      expect(HsType.body.fontFamily, 'packages/house_style/DM Sans');
      expect(HsType.body.fontFeatures, [const ui.FontFeature.tabularFigures()]);
      expect(theme.cardTheme.elevation, hsElevation);
      expect(theme.dialogTheme.elevation, hsElevation);
      expect(theme.bottomSheetTheme.modalBarrierColor, HsColors.scrim);
      expect(theme.sliderTheme.trackHeight, HsSlider.activeWidth);
      expect(theme.chipTheme.showCheckmark, isFalse);
      expect(
        theme.filledButtonTheme.style!.backgroundColor!.resolve({
          WidgetState.disabled,
        }),
        HsColors.raised,
      );
    },
  );
}

/// The current word is in full text colour under the sand piece of the line;
/// the others are quiet.
void _place(WidgetTester tester, String word, {required bool current}) {
  final finder = find.text(word);
  final style = tester.renderObject<RenderParagraph>(finder).text.style!;
  expect(style.color, current ? HsBar.current : HsBar.other);
  expect(style.fontWeight, FontWeight.w500);
  final mark = tester.getRect(find.byKey(const ValueKey('mark')));
  final center = tester.getCenter(finder);
  final beside = mark.height > mark.width;
  expect(
    beside
        ? (mark.center.dy - center.dy).abs() < 1
        : (mark.center.dx - center.dx).abs() < 1 && mark.top < center.dy,
    current,
    reason: '$word and the mark',
  );
  expect(
    mark.size,
    beside
        ? const Size(HsBar.markThickness, HsBar.markLength)
        : const Size(HsBar.markLength, HsBar.markThickness),
  );
}

void _choiceColor(WidgetTester tester, String label, {required bool selected}) {
  final finder = find.text(label);
  final text = tester.widget<Text>(finder);
  expect(text.style!.color, selected ? HsSelected.label : HsUnselected.label);
  expect(text.style!.fontWeight, HsType.body.fontWeight);
  final container = tester.widget<AnimatedContainer>(
    find.ancestor(of: finder, matching: find.byType(AnimatedContainer)).first,
  );
  final decoration = container.decoration as BoxDecoration;
  expect(decoration.color, selected ? HsSelected.fill : HsUnselected.fill);
  final outline = container.foregroundDecoration as BoxDecoration;
  final border = (outline.border as Border).top;
  expect(border.color, selected ? HsSelected.outline : HsUnselected.outline);
  expect(
    border.width,
    selected ? HsSelected.outlineWidth : HsUnselected.outlineWidth,
  );
}

KeyboardFocusPainter _focusPainter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.foregroundPainter)
    .whereType<KeyboardFocusPainter>()
    .single;

double _pageOpacity(WidgetTester tester, String label) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(label), matching: find.byType(Opacity)).first,
    )
    .opacity;
