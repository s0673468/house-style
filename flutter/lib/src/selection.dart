import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'lifted.dart';
import 'measure.dart';
import 'theme.dart';
import 'tokens.g.dart';

/// A word to choose. Chosen ones lie on the sand wash with a fine sand line,
/// the others on the lift colour. It looks 40 high and takes touches over 48,
/// so rows of them need no gap of their own.
class HouseChoiceChip extends StatelessWidget {
  const HouseChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _Choice(
    label: label,
    selected: selected,
    onTap: onTap,
    horizontalPadding: 14,
    loose: true,
  );
}

class HouseChoiceTile extends StatelessWidget {
  const HouseChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _Choice(
    label: label,
    selected: selected,
    onTap: onTap,
    horizontalPadding: HsSpace.grid,
  );
}

/// Equal-width tiles with uniform heights within each row. Starts with three
/// columns, and reflows to fewer before any label would break mid-word.
/// Supply [HouseChoiceTile] or [HouseCountTile] so their labels can be measured.
class HouseChoiceTileGrid extends StatelessWidget {
  const HouseChoiceTileGrid({
    super.key,
    required this.children,
    this.columns = 3,
  }) : assert(columns > 0);

  final List<Widget> children;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final requiredWidth = children.fold(HsLayout.touchTarget, (
          width,
          child,
        ) {
          final label = switch (child) {
            HouseChoiceTile(:final label) => label,
            HouseCountTile(:final label) => label,
            _ => null,
          };
          if (label == null) return width;
          final measured =
              houseWordWidth(context, label, HsType.body) + HsSpace.grid * 2;
          return measured > width ? measured : width;
        });
        final gap = HsSpace.betweenTiles;
        final fittedColumns =
            ((constraints.maxWidth + gap) / (requiredWidth + gap))
                .floor()
                .clamp(1, columns);

        return Column(
          children: [
            for (
              var start = 0;
              start < children.length;
              start += fittedColumns
            ) ...[
              if (start != 0) const SizedBox(height: HsSpace.betweenTiles),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < fittedColumns; column++) ...[
                      if (column != 0)
                        const SizedBox(width: HsSpace.betweenTiles),
                      Expanded(
                        child: start + column < children.length
                            ? children[start + column]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A single-select range control. Values can be enums, numbers or strings.
class HouseSegmented<T> extends StatelessWidget {
  const HouseSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return Wrap(
      spacing: HsSpace.betweenTiles,
      children: [
        for (final option in options.entries)
          _Choice(
            label: option.value,
            selected: option.key == selected,
            onTap: change == null ? null : () => change(option.key),
            horizontalPadding: 14,
            loose: true,
            singleSelect: true,
          ),
      ],
    );
  }
}

/// A counter on the lift colour. It is not a choice, so it never takes the
/// sand line, whatever its count.
class HouseCountTile extends StatelessWidget {
  const HouseCountTile({
    super.key,
    required this.label,
    required this.count,
    this.onTap,
  });

  final String label;
  final String count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(HsRadius.word));
    final tile = Material(
      color: HouseLifted.fillOf(context),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HsLayout.touchTarget,
            minWidth: HsLayout.touchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HsSpace.grid,
              vertical: HsSpace.relatedLines,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(count, textAlign: TextAlign.center, style: _number),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: HsType.supporting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: onTap == null ? tile : Semantics(button: true, child: tile),
    );
  }

  static final _number = HsType.display.copyWith(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: 0,
    fontVariations: const [FontVariation.opticalSize(28)],
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.horizontalPadding,
    this.loose = false,
    this.singleSelect = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double horizontalPadding;

  /// Drawn a little smaller than its touch target.
  final bool loose;
  final bool singleSelect;

  @override
  Widget build(BuildContext context) {
    const shape = BorderRadius.all(Radius.circular(HsRadius.word));
    const air = HsSpace.grid;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: singleSelect ? selected : null,
      toggled: singleSelect ? null : selected,
      inMutuallyExclusiveGroup: singleSelect,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: loose ? air : 0),
          child: AnimatedContainer(
            duration: HouseMotion.duration(context, HouseMotion.fast),
            curve: HouseMotion.standard,
            constraints: BoxConstraints(
              minHeight: HsLayout.touchTarget - (loose ? 2 * air : 0),
              minWidth: HsLayout.touchTarget,
            ),
            decoration: BoxDecoration(
              color: selected ? HsSelected.fill : HouseLifted.fillOf(context),
              borderRadius: shape,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(
                color: selected
                    ? houseChosenLine(Theme.of(context).colorScheme.primary)
                    : HsUnselected.outline,
                width: selected
                    ? HsSelected.outlineWidth
                    : HsUnselected.outlineWidth,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: shape,
              child: InkWell(
                onTap: onTap,
                borderRadius: shape,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: HsSpace.relatedLines,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: HsType.body.copyWith(
                        color: onTap == null
                            ? HsColors.quiet
                            : selected
                            ? HsSelected.label
                            : HsUnselected.label,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
