import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'lifted.dart';
import 'tokens.g.dart';

/// Opens a sheet: lifted, rounded at the top, no line, no shadow. It takes the
/// height of its content and scrolls when that is taller than the screen.
Future<T?> showHouseSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: HsMainButton.maxWidth),
  sheetAnimationStyle: AnimationStyle(
    curve: HouseMotion.standard,
    duration: HouseMotion.duration(context, HsMotion.slow),
    reverseCurve: HouseMotion.leave,
    reverseDuration: HouseMotion.duration(context, HsMotion.base),
  ),
  builder: (context) {
    final media = MediaQuery.of(context);
    return HouseLifted(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          HsLayout.pageMargin,
          HsSpace.betweenSections,
          HsLayout.pageMargin,
          HsSpace.betweenSections +
              media.padding.bottom +
              media.viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Semantics(
                header: true,
                child: Text(title, style: HsType.section),
              ),
              const SizedBox(height: HsSpace.titleToContent),
            ],
            builder(context),
          ],
        ),
      ),
    );
  },
);
