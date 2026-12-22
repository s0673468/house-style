import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

/// An app around [home] in the house theme, at a text size.
Widget houseApp({
  required Widget home,
  double scale = 1,
  bool reduceMotion = false,
  TransitionBuilder? builder,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: buildHouseTheme(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(scale),
      disableAnimations: reduceMotion,
    ),
    child: Builder(
      builder: (context) => builder?.call(context, child) ?? child!,
    ),
  ),
  home: home,
);

void setView(
  WidgetTester tester,
  double width, {
  double height = 800,
  double top = 0,
  double bottom = 0,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
  tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
  addTearDown(tester.view.reset);
}

/// Loads the package's own fonts, so tests measure and draw the real letters.
Future<void> loadHouseFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    if (family != HsType.family &&
        family != HsType.body.fontFamily &&
        family != 'MaterialIcons') {
      continue;
    }
    final loader = FontLoader(
      family == HsType.family ? HsType.body.fontFamily! : family,
    );
    for (final font in entry['fonts'] as List) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  // Inside the package itself its assets have no package prefix.
  final reading = FontLoader(HsType.reading.fontFamily!);
  for (final file in const ['Regular', 'SemiBold', 'Italic']) {
    reading.addFont(rootBundle.load('fonts/STIXTwoText-$file.ttf'));
  }
  await reading.load();
}

void expectTarget(WidgetTester tester, Finder finder) {
  final size = tester.getSize(finder);
  expect(size.width, greaterThanOrEqualTo(HsLayout.touchTarget));
  expect(size.height, greaterThanOrEqualTo(HsLayout.touchTarget));
}

/// Writes what [boundary] shows to a PNG in the directory that the environment
/// variable HOUSE_STYLE_BOARDS names. Without it, nothing happens.
Future<void> savePicture(
  WidgetTester tester,
  GlobalKey boundary,
  String name, {
  double pixelRatio = 1.5,
}) async {
  final directory = Platform.environment['HOUSE_STYLE_BOARDS'];
  if (directory == null) return;
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: pixelRatio);
    final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    image.dispose();
    final file = File('$directory/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png.buffer.asUint8List());
  });
}
