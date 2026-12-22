import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'lifted.dart';
import 'measure.dart';
import 'tokens.g.dart';

/// Something that really is an object, such as a question to show someone. It
/// lies on the lift colour, without a line or a shadow. Everything else sits
/// openly on the ground. Never put one inside another.
class HouseObject extends StatelessWidget {
  const HouseObject({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const shape = BorderRadius.all(Radius.circular(HsRadius.object));
    final content = Padding(
      padding: const EdgeInsets.all(HsSpace.objectPadding),
      child: HouseLifted(child: child),
    );
    return Material(
      color: HsColors.lift,
      borderRadius: shape,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: shape,
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.pressed)
                    ? HsColors.lift2
                    : null,
              ),
              child: content,
            ),
    );
  }
}

/// [HouseObject] under its version 1 name.
typedef HousePanel = HouseObject;

class HouseSectionLabel extends StatelessWidget {
  const HouseSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(label, style: HsType.section));
}

/// An open heading and ruled rows. Use [HouseRuledRow] and
/// [HouseDisclosureRow] as children.
class HouseSection extends StatelessWidget {
  const HouseSection({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HouseSectionLabel(title),
        if (rows.isNotEmpty) const SizedBox(height: HsSpace.titleToContent),
        for (final (index, row) in rows.indexed) ...[
          if (index != 0) const Divider(),
          row,
        ],
      ],
    );
  }
}

class HouseRuledRow extends StatelessWidget {
  const HouseRuledRow({
    super.key,
    required this.title,
    this.supporting,
    this.trailing,
    this.chevron = false,
    this.onTap,
  });

  final String title;
  final String? supporting;

  /// Short, non-interactive information accompanying the row.
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _RowContent(
      title: title,
      supporting: supporting,
      trailing: trailing,
      direction: chevron ? Icons.chevron_right : null,
      onTap: onTap,
    );
  }
}

/// A ruled row that can either reveal inline details or open a pushed page.
/// Supply exactly one of [detail] and [onTap].
class HouseDisclosureRow extends StatefulWidget {
  const HouseDisclosureRow({
    super.key,
    required this.title,
    this.supporting,
    this.detail,
    this.onTap,
  }) : assert((detail == null) != (onTap == null));

  final String title;
  final String? supporting;
  final Widget? detail;
  final VoidCallback? onTap;

  @override
  State<HouseDisclosureRow> createState() => _HouseDisclosureRowState();
}

class _HouseDisclosureRowState extends State<HouseDisclosureRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RowContent(
          title: widget.title,
          supporting: widget.supporting,
          direction: detail == null
              ? Icons.chevron_right
              : _expanded
              ? Icons.expand_less
              : Icons.expand_more,
          expanded: detail == null ? null : _expanded,
          onTap: widget.onTap ?? () => setState(() => _expanded = !_expanded),
        ),
        if (detail != null)
          AnimatedSize(
            duration: HouseMotion.duration(context, HouseMotion.slow),
            curve: HouseMotion.standard,
            alignment: AlignmentDirectional.topStart,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(
                      bottom: HsSpace.titleToContent,
                    ),
                    child: detail,
                  )
                : const SizedBox(width: double.infinity),
          ),
      ],
    );
  }
}

class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.title,
    required this.supporting,
    required this.onTap,
    this.trailing,
    this.direction,
    this.expanded,
  });

  final String title;
  final String? supporting;
  final Widget? trailing;
  final IconData? direction;
  final bool? expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(HsType.label.fontSize!) >
        HsType.label.fontSize!;
    final secondary = trailing;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: HsLayout.rowMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HsSpace.relatedLines),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: HsType.body),
                    if (supporting case final line?) ...[
                      const SizedBox(height: HsSpace.relatedLines),
                      Text(line, style: HsType.supporting),
                    ],
                    if (isLargeText && secondary != null) ...[
                      const SizedBox(height: HsSpace.relatedLines),
                      DefaultTextStyle.merge(
                        style: HsType.supporting,
                        child: secondary,
                      ),
                    ],
                  ],
                ),
              ),
              if (!isLargeText && secondary != null) ...[
                const SizedBox(width: HsSpace.relatedLines),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 3,
                  ),
                  child: DefaultTextStyle.merge(
                    style: HsType.supporting,
                    child: secondary,
                  ),
                ),
              ],
              if (direction case final icon?) ...[
                const SizedBox(width: HsSpace.relatedLines),
                ExcludeSemantics(child: Icon(icon, color: HsHeader.iconColor)),
              ],
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return content;
    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// A small measured number under its label.
class HouseStat extends StatelessWidget {
  const HouseStat({super.key, required this.value, required this.caption});

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: HsType.caption),
          const SizedBox(height: 2),
          Text(value, style: HsType.numeral),
        ],
      ),
    ),
  );
}

/// Two to four small numbers side by side, between hairlines. Where they no
/// longer fit, as at 200% text, they take two columns, then one.
class HouseStatStrip extends StatelessWidget {
  const HouseStatStrip({super.key, required this.stats});

  final List<HouseStat> stats;

  @override
  Widget build(BuildContext context) {
    const rule = BorderSide(color: HsColors.line, width: HsStroke.rule);
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = stats.fold(0.0, (width, stat) {
          final value = houseLineWidth(context, stat.value, HsType.numeral);
          final caption = houseWordWidth(context, stat.caption, HsType.caption);
          return math.max(width, math.max(value, caption));
        });
        var columns = stats.length;
        for (var rows = 2; columns > 1; rows++) {
          if (needed + HsSpace.relatedLines <= constraints.maxWidth / columns) {
            break;
          }
          columns = (stats.length / rows).ceil();
        }
        return DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: rule, bottom: rule),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var start = 0; start < stats.length; start += columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < stats.length
                            ? stats[i]
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The one big number of a screen: thin, close set, on the margin.
///
/// [size] runs from 58 to 104. It grows with the text size as far as the width
/// allows, and never ends up smaller than [size].
class HouseBigNumber extends StatelessWidget {
  const HouseBigNumber({
    super.key,
    required this.value,
    this.unit,
    this.size = 96,
  }) : assert(size >= 58 && size <= 104);

  final String value;

  /// Small, quiet words after the number, such as "/100" or "ms, steady".
  final String? unit;
  final double size;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        // Larger figures sit closer together, -0.03 at 58 and -0.045 at 96,
        // and hang a little into the margin, 0 at 58 and 5 at 96.
        final large = (size - 58) / 38;
        final tracking = -.03 - .015 * large;
        // The engine puts half of the tracking before the first figure.
        final hang = 5 / 96 * large + tracking / 2;
        final base = HsType.displayLarge.copyWith(
          fontSize: size,
          letterSpacing: size * tracking,
        );
        final natural = houseLineWidth(
          context,
          value,
          base,
          scaler: TextScaler.noScaling,
        );
        final wanted = size * scaler.scale(size) / size;
        final fitting = size * constraints.maxWidth / natural;
        final shown = math.max(size, math.min(wanted, fitting));
        final width = natural * shown / size;
        final words = unit;
        final beside =
            words == null ||
            width +
                    HsSpace.relatedLines +
                    houseLineWidth(context, words, HsType.supporting) <=
                constraints.maxWidth;
        final number = Text(
          value,
          textScaler: TextScaler.noScaling,
          style: base.copyWith(
            fontSize: shown,
            letterSpacing: shown * tracking,
          ),
        );
        return Transform.translate(
          offset: Offset(-hang * shown, 0),
          child: beside
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(child: number),
                    if (words != null) ...[
                      const SizedBox(width: HsSpace.relatedLines),
                      Text(words, style: _unit),
                    ],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    number,
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: math.max(0, hang * shown),
                      ),
                      child: Text(words, style: _unit),
                    ),
                  ],
                ),
        );
      },
    ),
  );

  static final _unit = HsType.supporting.copyWith(color: HsColors.quiet);
}

/// [HouseBigNumber] under its version 1 name.
typedef HouseDisplayNumber = HouseBigNumber;
