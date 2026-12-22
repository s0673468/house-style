import 'package:flutter/material.dart';

import 'format.dart';
import 'tokens.g.dart';

/// A static, accessible placeholder. Give each bar the width and height of the
/// content it replaces. For a complex layout, compose the bars in [child].
class HouseLoadingSkeleton extends StatelessWidget {
  const HouseLoadingSkeleton({super.key, this.label = 'Loading', this.child});

  final String label;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child:
          child ??
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HouseSkeletonBar(widthFactor: 0.6, height: HsLayout.rowMinHeight),
              SizedBox(height: HsSpace.relatedLines),
              HouseSkeletonBar(),
            ],
          ),
    );
  }
}

class HouseSkeletonBar extends StatelessWidget {
  const HouseSkeletonBar({
    super.key,
    this.height = HsSpace.titleToContent,
    this.widthFactor = 1,
  });

  final double height;
  final double widthFactor;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: widthFactor,
    alignment: AlignmentDirectional.centerStart,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: HsColors.lift,
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.word)),
      ),
      child: SizedBox(height: height),
    ),
  );
}

class HouseEmptyState extends StatelessWidget {
  const HouseEmptyState({super.key, required this.message, this.nextStep});

  final String message;
  final Widget? nextStep;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(message, style: HsType.body),
      if (nextStep case final action?) ...[
        const SizedBox(height: HsSpace.relatedLines),
        action,
      ],
    ],
  );
}

class HouseErrorState extends StatelessWidget {
  const HouseErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HouseStatusBanner(message: message, status: HouseStatus.danger),
      const SizedBox(height: HsSpace.relatedLines),
      OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
    ],
  );
}

enum HouseStatus {
  success(HsStatus.success),
  attention(HsStatus.attention),
  danger(HsStatus.danger),
  info(HsStatus.info),
  neutral(HsStatus.neutral);

  const HouseStatus(this.color);
  final Color color;
}

/// Set [message] to describe the status in words. The mark is decorative.
class HouseStatusBanner extends StatelessWidget {
  const HouseStatusBanner({
    super.key,
    required this.message,
    this.status = HouseStatus.neutral,
  });

  final String message;
  final HouseStatus status;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: HsSpace.relatedLines,
            height: HsSpace.relatedLines,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: HsSpace.relatedLines),
        Expanded(child: Text(message, style: HsType.supporting)),
      ],
    ),
  );
}

/// The version 1 sync line. The dot after the name now says this, with the
/// count in its sentence.
class HousePendingLine extends StatelessWidget {
  const HousePendingLine({super.key, required this.count}) : assert(count >= 0);

  final int count;

  @override
  Widget build(BuildContext context) => count == 0
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true,
          child: Text(
            HouseFormat.facts(['Waiting to sync', HouseFormat.count(count)]),
            style: HsType.supporting,
          ),
        );
}
