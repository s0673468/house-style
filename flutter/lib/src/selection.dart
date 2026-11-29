import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'tokens.g.dart';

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
    radius: HsRadius.chip,
    horizontalPadding: HsSpace.relatedLines,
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
    radius: HsRadius.control,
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
          final measured = _wordWidth(context, label) + HsSpace.grid * 2;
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

double _wordWidth(BuildContext context, String label) {
  final painter = TextPainter(
    text: TextSpan(text: label, style: HsType.label),
    textDirection: Directionality.of(context),
    locale: Localizations.maybeLocaleOf(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.minIntrinsicWidth.ceilToDouble();
  painter.dispose();
  return width;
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
      runSpacing: HsSpace.betweenTiles,
      children: [
        for (final option in options.entries)
          _Choice(
            label: option.value,
            selected: option.key == selected,
            onTap: change == null ? null : () => change(option.key),
            radius: HsRadius.control,
            horizontalPadding: HsSpace.relatedLines,
            singleSelect: true,
          ),
      ],
    );
  }
}

/// A counter with the ordinary rule outline, including when its count is positive.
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
    const radius = BorderRadius.all(Radius.circular(HsRadius.control));
    final tile = Container(
      constraints: const BoxConstraints(
        minHeight: HsLayout.touchTarget,
        minWidth: HsLayout.touchTarget,
      ),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: HsUnselected.outline,
          width: HsUnselected.outlineWidth,
        ),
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
            Text(count, textAlign: TextAlign.center, style: HsType.numeral),
            Text(label, textAlign: TextAlign.center, style: HsType.label),
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: tile);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, borderRadius: radius, child: tile),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.radius,
    required this.horizontalPadding,
    this.singleSelect = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double radius;
  final double horizontalPadding;
  final bool singleSelect;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: singleSelect ? selected : null,
      toggled: singleSelect ? null : selected,
      inMutuallyExclusiveGroup: singleSelect,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: HouseMotion.duration(context, HouseMotion.fast),
        curve: HouseMotion.standard,
        constraints: const BoxConstraints(
          minHeight: HsLayout.touchTarget,
          minWidth: HsLayout.touchTarget,
        ),
        decoration: BoxDecoration(
          color: selected ? HsSelected.fill : HsUnselected.fill,
          borderRadius: shape,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(
            color: selected ? accent : HsUnselected.outline,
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
                  softWrap: true,
                  style: HsType.label.copyWith(
                    color: onTap == null
                        ? HsColors.textDisabled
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
    );
  }
}
