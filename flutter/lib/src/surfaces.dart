import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'tokens.g.dart';

/// The bordered surface for the primary interaction. Place other content in
/// open sections, and never nest panels.
class HousePanel extends StatelessWidget {
  const HousePanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: HsColors.panel,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: HsColors.rule, width: HsStroke.rule),
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.panel)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HsSpace.panelPadding),
        child: Theme(
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              filled: true,
              fillColor: HsField.fillInPanel,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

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
            curve: HouseMotion.decelerate,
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
                    Text(title, style: HsType.label),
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

class HouseStat extends StatelessWidget {
  const HouseStat({super.key, required this.value, required this.caption});

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.all(HsSpace.relatedLines),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: HsType.numeral),
          Text(caption, style: HsType.caption),
        ],
      ),
    ),
  );
}

/// Use two to four cells for secondary readouts.
class HouseStatStrip extends StatelessWidget {
  const HouseStatStrip({super.key, required this.stats});

  final List<HouseStat> stats;

  @override
  Widget build(BuildContext context) {
    const rule = BorderSide(color: HsColors.rule, width: HsStroke.rule);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledCaption = MediaQuery.textScalerOf(
          context,
        ).scale(HsType.caption.fontSize!);
        final stack =
            stats.length > 2 &&
            constraints.maxWidth / stats.length <
                HsLayout.touchTarget * scaledCaption / HsType.caption.fontSize!;
        return DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: rule, bottom: rule),
          ),
          child: stack
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, stat) in stats.indexed) ...[
                      if (index != 0) const Divider(),
                      stat,
                    ],
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, stat) in stats.indexed) ...[
                        if (index != 0) const VerticalDivider(),
                        Expanded(child: stat),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class HouseDisplayNumber extends StatelessWidget {
  const HouseDisplayNumber({super.key, required this.value, this.unit});

  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Wrap(
      spacing: HsSpace.relatedLines,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(value, style: HsType.display),
        if (unit case final label?) Text(label, style: HsType.caption),
      ],
    ),
  );
}
