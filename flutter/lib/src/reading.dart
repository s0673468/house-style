import 'package:flutter/services.dart';

import 'tokens.g.dart';

Future<void>? _loading;

/// Loads the reading face behind [HsType.reading], [HsType.readingTitle] and
/// [HsType.readingStrong].
///
/// Only an app that sets reading text calls this, once, from `main`. The font
/// is an asset instead of a pubspec font because a web app downloads every
/// pubspec font before its first frame, used or not. No need to wait for it:
/// text on screen sets itself again when the font arrives.
Future<void> loadHouseReadingFont() => _loading ??= () async {
  final loader = FontLoader('packages/house_style/${HsType.readingFamily}');
  for (final file in const ['Regular', 'SemiBold', 'Italic']) {
    loader.addFont(
      rootBundle.load('packages/house_style/fonts/STIXTwoText-$file.ttf'),
    );
  }
  await loader.load();
}();
