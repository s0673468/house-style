import 'package:flutter/material.dart';

import 'tokens.g.dart';

abstract final class HouseMotion {
  static const fast = HsMotion.fast;
  static const base = HsMotion.base;
  static const slow = HsMotion.slow;
  static const page = HsMotion.page;

  static const standard = HsMotion.standard;
  static const decelerate = HsMotion.decelerate;
  static const accelerate = HsMotion.accelerate;

  static bool isDisabled(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration normal) =>
      isDisabled(context) ? Duration.zero : normal;
}
