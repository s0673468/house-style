import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Marks what sits on the lift colour. Fields, choices and quiet buttons inside
/// step up to the second lift, so they still stand out.
class HouseLifted extends StatelessWidget {
  const HouseLifted({super.key, required this.child});

  final Widget child;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Lifted>() != null;

  /// The fill of an unchosen word or a quiet button here.
  static Color fillOf(BuildContext context) =>
      of(context) ? HsColors.lift2 : HsColors.lift;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Lifted(
      child: Theme(
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            filled: true,
            fillColor: HsField.fillInPanel,
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              backgroundColor: HsColors.lift2,
            ).merge(theme.outlinedButtonTheme.style),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _Lifted extends InheritedWidget {
  const _Lifted({required super.child});

  @override
  bool updateShouldNotify(_Lifted oldWidget) => false;
}
