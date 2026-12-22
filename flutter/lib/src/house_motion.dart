import 'package:flutter/material.dart';

import 'tokens.g.dart';

abstract final class HouseMotion {
  static const fast = HsMotion.fast;
  static const base = HsMotion.base;
  static const slow = HsMotion.slow;
  static const page = HsMotion.page;

  /// Fast start, long soft landing. Use it for everything that arrives.
  static const standard = HsMotion.standard;

  /// The same curve for something leaving: pass it as a `reverseCurve`, which
  /// runs backwards, so the thing still starts fast.
  static const leave = FlippedCurve(HsMotion.standard);

  // Names from version 1.
  static const decelerate = standard;
  static const accelerate = leave;

  static bool isDisabled(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration normal) =>
      isDisabled(context) ? Duration.zero : normal;
}
