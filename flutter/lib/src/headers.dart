import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'tokens.g.dart';

class HouseHeaderAction {
  const HouseHeaderAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  Widget _button() => IconButton(
    icon: Icon(icon, size: HsHeader.iconSize, color: HsHeader.iconColor),
    tooltip: label,
    onPressed: onPressed,
  );
}

/// A header for scrollable page content. An overflow sheet occupies one of
/// the two icon slots. Expose any remaining actions in the sheet.
class HousePageHeader extends StatelessWidget {
  const HousePageHeader({
    super.key,
    required this.title,
    this.contextLine,
    this.actions = const [],
    this.overflowBuilder,
  });

  final String title;
  final String? contextLine;
  final List<HouseHeaderAction> actions;
  final WidgetBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final actionSlots =
        HsHeader.maxIconActions - (overflowBuilder == null ? 0 : 1);
    assert(
      actions.length <= actionSlots,
      'Put additional actions in the overflow sheet.',
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HsSpace.relatedLines),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: HsHeader.titleStyle),
                ),
                if (contextLine case final line?) ...[
                  const SizedBox(height: HsSpace.relatedLines),
                  Text(line, style: HsHeader.contextStyle),
                ],
              ],
            ),
          ),
        ),
        for (final action in actions.take(actionSlots)) action._button(),
        if (overflowBuilder case final builder?)
          HouseHeaderAction(
            icon: Icons.more_horiz,
            label: 'More actions',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              sheetAnimationStyle: AnimationStyle(
                duration: HouseMotion.duration(context, HsMotion.base),
                reverseDuration: HouseMotion.duration(context, HsMotion.fast),
              ),
              builder: (context) =>
                  SafeArea(top: false, child: builder(context)),
            ),
          )._button(),
      ],
    );
  }
}

class HousePushedHeader extends StatelessWidget {
  const HousePushedHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BackButton(color: HsHeader.iconColor, onPressed: onBack),
        const SizedBox(width: HsSpace.relatedLines),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: HsType.pushedTitle),
          ),
        ),
      ],
    );
  }
}
