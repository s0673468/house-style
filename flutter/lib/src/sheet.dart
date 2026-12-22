import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'lifted.dart';
import 'tokens.g.dart';

/// Opens a sheet: lifted, rounded at the top, no line, no shadow. It takes the
/// height of its content and scrolls when that is taller than the screen.
///
/// [under] is the context of the button that was tapped, from a [Builder]
/// around it. On a window from 600 wide the sheet then opens right there, where
/// the hand is, and leaves the page in sight.
Future<T?> showHouseSheet<T>(
  BuildContext context, {
  String? title,
  BuildContext? under,
  required WidgetBuilder builder,
}) {
  Widget content(BuildContext context, EdgeInsets padding) => HouseLifted(
    child: SingleChildScrollView(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(header: true, child: Text(title, style: HsType.section)),
            const SizedBox(height: HsSpace.titleToContent),
          ],
          builder(context),
        ],
      ),
    ),
  );

  final button = under?.findRenderObject();
  if (button is RenderBox &&
      MediaQuery.sizeOf(context).width >= HsLayout.sideFrom) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final spot =
        button.localToGlobal(
          Offset.zero,
          ancestor: navigator.context.findRenderObject(),
        ) &
        button.size;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: HsColors.scrim,
      transitionDuration: HouseMotion.duration(context, HsMotion.fast),
      transitionBuilder: (_, motion, _, child) =>
          FadeTransition(opacity: motion, child: child),
      pageBuilder: (context, _, _) {
        final media = MediaQuery.of(context);
        return CustomSingleChildLayout(
          delegate: _UnderButton(spot, media.viewPadding + media.viewInsets),
          child: Material(
            color: HsColors.lift,
            borderRadius: const BorderRadius.all(
              Radius.circular(HsRadius.sheet),
            ),
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              scopesRoute: true,
              explicitChildNodes: true,
              child: content(
                context,
                const EdgeInsets.symmetric(
                  horizontal: HsLayout.pageMargin,
                  vertical: HsSpace.objectPadding,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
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
      return content(
        context,
        EdgeInsets.fromLTRB(
          HsLayout.pageMargin,
          HsSpace.betweenSections,
          HsLayout.pageMargin,
          HsSpace.betweenSections +
              media.padding.bottom +
              media.viewInsets.bottom,
        ),
      );
    },
  );
}

/// Places a sheet below [button], in line with its outer edge. It goes above
/// when there is more room, and stays clear of the window's edges.
class _UnderButton extends SingleChildLayoutDelegate {
  const _UnderButton(this.button, this.taken);

  final Rect button;

  /// What the system's own bars, the camera and the keyboard take.
  final EdgeInsets taken;

  static const _edge = HsSpace.titleToContent;

  double _below(double height) => height - taken.bottom - _edge - button.bottom;
  double get _above => button.top - taken.top - _edge;
  bool _opensUp(double height) =>
      _below(height) < 240 && _above > _below(height);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints window) =>
      BoxConstraints(
        minWidth: math.min(HsLayout.menuWidth, window.maxWidth - 2 * _edge),
        maxWidth: math.min(HsLayout.menuWidth, window.maxWidth - 2 * _edge),
        maxHeight: math.max(
          0,
          _opensUp(window.maxHeight) ? _above : _below(window.maxHeight),
        ),
      );

  @override
  Offset getPositionForChild(Size window, Size child) {
    final left = button.center.dx > window.width / 2
        ? button.right - child.width
        : button.left;
    return Offset(
      left.clamp(
        taken.left + _edge,
        window.width - taken.right - _edge - child.width,
      ),
      _opensUp(window.height) ? button.top - child.height : button.bottom,
    );
  }

  @override
  bool shouldRelayout(_UnderButton old) =>
      old.button != button || old.taken != taken;
}
