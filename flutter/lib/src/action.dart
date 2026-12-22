import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'measure.dart';
import 'tokens.g.dart';

/// The one main action of a screen: solid sand, as wide as the page allows.
/// Put it in a [HouseFoot], which keeps it at the family's height.
class HouseMainButton extends StatelessWidget {
  const HouseMainButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, HsMainButton.height),
      padding: const EdgeInsets.symmetric(
        horizontal: HsSpace.objectPadding,
        vertical: HsSpace.relatedLines,
      ),
      textStyle: HsMainButton.labelStyle,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(HsMainButton.radius)),
      ),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// The quiet words that may sit under the main button when there is no bar.
class HouseUnderAction extends StatelessWidget {
  const HouseUnderAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: HsMainButton.underLabel),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// One part of a [HouseSplitStrip].
class HouseSplitPart {
  const HouseSplitPart(this.label, {this.note, required this.onPressed});

  final String label;

  /// A second, smaller line, such as when a card comes back.
  final String? note;
  final VoidCallback? onPressed;
}

/// The main button in parts: one lifted strip, with the sand part where the
/// thumb already is. [main] is the index of that part.
///
/// When a word no longer fits its part, as at 200% text, the strip becomes two
/// rows in the same order.
class HouseSplitStrip extends StatelessWidget {
  const HouseSplitStrip({super.key, required this.parts, required this.main})
    : assert(main >= 0 && main < parts.length);

  final List<HouseSplitPart> parts;
  final int main;

  @override
  Widget build(BuildContext context) {
    const shape = BorderRadius.all(Radius.circular(HsMainButton.radius));
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columns(context, constraints.maxWidth);
        return Material(
          color: HsSplit.fill,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var start = 0; start < parts.length; start += columns)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (
                        var i = start;
                        i < math.min(start + columns, parts.length);
                        i++
                      )
                        Expanded(
                          flex: _flex(i),
                          child: _part(context, parts[i], i == main, shape),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  int _flex(int index) => index == main ? (HsSplit.mainFlex * 10).round() : 10;

  int _columns(BuildContext context, double width) {
    double need(int i) {
      final part = parts[i];
      final label = houseWordWidth(
        context,
        part.label,
        i == main ? HsMainButton.labelStyle : HsSplit.labelStyle,
      );
      final note = part.note == null
          ? 0.0
          : houseWordWidth(context, part.note!, HsType.caption);
      return math.max(label, note) + 2 * HsSpace.grid;
    }

    for (var rows = 1; rows < parts.length; rows++) {
      final columns = (parts.length / rows).ceil();
      var fits = true;
      for (var start = 0; start < parts.length; start += columns) {
        final end = math.min(start + columns, parts.length);
        final row = [for (var i = start; i < end; i++) i];
        final total = row.fold(0, (sum, i) => sum + _flex(i));
        fits = fits && row.every((i) => need(i) <= width * _flex(i) / total);
      }
      if (fits) return columns;
    }
    return 1;
  }

  Widget _part(
    BuildContext context,
    HouseSplitPart part,
    bool isMain,
    BorderRadius shape,
  ) {
    final enabled = part.onPressed != null;
    final color = !enabled
        ? HsMainButton.disabledLabel
        : isMain
        ? HsMainButton.label
        : HsSplit.label;
    final style = isMain ? HsMainButton.labelStyle : HsSplit.labelStyle;
    final fill = !isMain
        ? Colors.transparent
        : enabled
        ? HsMainButton.fill
        : HsMainButton.disabledFill;
    return Semantics(
      button: true,
      enabled: enabled,
      label: part.note == null ? part.label : '${part.label}, ${part.note}',
      onTap: part.onPressed,
      excludeSemantics: true,
      child: Material(
        color: fill,
        borderRadius: shape,
        child: InkWell(
          onTap: part.onPressed,
          borderRadius: shape,
          overlayColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? (isMain
                      ? HsMainButton.label.withValues(alpha: .1)
                      : HsSplit.pressed)
                : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: HsMainButton.height),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HsSpace.grid,
                vertical: HsSpace.relatedLines,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    part.label,
                    textAlign: TextAlign.center,
                    style: style.copyWith(color: color),
                  ),
                  if (part.note case final note?)
                    Text(
                      note,
                      textAlign: TextAlign.center,
                      style: HsType.caption.copyWith(
                        color: isMain && enabled ? color : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bottom of every screen. It holds the main action with its lower edge
/// 100 above the bottom of the screen, whatever sits below it: the [bar], the
/// quiet [under] action, or nothing.
///
/// Give it to `Scaffold.bottomNavigationBar`; a `HouseFrame` does that itself.
/// It moves up only when the system's own buttons or 200% text need the room.
class HouseFoot extends StatelessWidget {
  const HouseFoot({super.key, this.action, this.under, this.bar})
    : assert(
        bar == null || under == null,
        'The bar takes the place of the quiet action.',
      );

  /// A [HouseMainButton] or a [HouseSplitStrip].
  final Widget? action;

  /// A [HouseUnderAction].
  final Widget? under;

  /// A `HouseWordsBar`.
  final Widget? bar;

  @override
  Widget build(BuildContext context) {
    final system = MediaQuery.viewPaddingOf(context).bottom;
    Widget held(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: HsMainButton.side),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HsMainButton.maxWidth),
        child: child,
      ),
    );
    return ColoredBox(
      color: HsColors.ground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (action case final child?) ...[
            // The page ends here, so nothing slides under the button.
            const SizedBox(height: HsMainButton.gap),
            held(child),
          ],
          if (bar case final words?) ...[
            if (action != null) const SizedBox(height: HsMainButton.gap),
            words,
          ] else if (under case final child?) ...[
            const SizedBox(height: HsMainButton.gap),
            held(child),
            SizedBox(height: math.max(HsMainButton.underFromBottom, system)),
          ] else if (action != null)
            SizedBox(
              height: math.max(
                HsMainButton.fromBottom,
                system + HsMainButton.gap,
              ),
            ),
        ],
      ),
    );
  }
}
