import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.g.dart';

/// What an app does with the room it has.
///
/// An unfolded phone is the folded one with more room: the same single page,
/// the words still along the bottom, larger reading text in one comfortable
/// measure. Only a laptop window puts the words at the side and may show two
/// pages.
abstract final class HouseRoom {
  /// Whether the words stand at the side: on a laptop, and on a phone lying
  /// down, because height is what it lacks.
  static bool wordsBeside(Size window) =>
      window.width >= HsLayout.sideFrom ||
      window.width >= HsLayout.roomFrom && window.height < HsLayout.lowUnder;

  /// Whether this is one page with room to spare, as on an unfolded phone.
  static bool roomy(Size window) =>
      window.width >= HsLayout.roomFrom && !wordsBeside(window);

  /// The side margin that keeps a page [width] wide at the reading measure, in
  /// the middle. It is the ordinary page margin where there is less room.
  static double margin(double width) =>
      math.max(HsLayout.pageMargin, (width - HsLayout.measure) / 2);

  /// A reading style, larger where the page has room for it.
  static TextStyle reading(BuildContext context, TextStyle style) =>
      roomy(MediaQuery.sizeOf(context))
      ? style.apply(fontSizeFactor: HsLayout.readingGrowth)
      : style;
}
