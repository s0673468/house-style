import 'package:flutter/material.dart';

import 'action.dart';
import 'tokens.g.dart';

/// Two pages side by side with a line between them, in a laptop window. A phone always
/// shows one page, unfolded too.
///
/// The main [action] stands under the page it acts on, at the family's height,
/// and the other page keeps its full length. Put this below the `HouseTopRow`
/// in the body of a `HouseFrame`, and leave the frame's own action out:
///
/// ```dart
/// final two = HouseTwoPages.fit(context);
/// HouseFrame(
///   action: two ? null : rate,
///   body: two
///       ? Column(children: [top, Expanded(child: HouseTwoPages(
///           first: question, second: answer, action: rate))])
///       : onePage,
/// )
/// ```
class HouseTwoPages extends StatelessWidget {
  const HouseTwoPages({
    super.key,
    required this.first,
    required this.second,
    this.action,
    this.actionUnderFirst = false,
  });

  final Widget first;
  final Widget second;

  /// A [HouseMainButton] or a [HouseSplitStrip].
  final Widget? action;
  final bool actionUnderFirst;

  /// Whether the window has room for two pages at the reader's text size.
  static bool fit(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return width >= HsLayout.twoPagesFrom &&
        width / scale >= HsMainButton.maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    Widget page(Widget page, {required bool acts}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: page),
          if (acts && action != null) HouseFoot(action: action),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        page(first, acts: actionUnderFirst),
        const Padding(
          padding: EdgeInsets.only(bottom: HsBar.lineInset),
          child: ColoredBox(
            color: HsColors.line,
            child: SizedBox(width: HsStroke.rule),
          ),
        ),
        page(second, acts: !actionUnderFirst),
      ],
    );
  }
}
