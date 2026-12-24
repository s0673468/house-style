import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'measure.dart';
import 'name.dart';
import 'tokens.g.dart';

/// The places of an app as plain words along the bottom. The line above them
/// turns sand over the current word, and that piece slides when you move.
///
/// Words share the width equally. When one no longer fits, as four words at
/// 200% text on a small phone, they take two rows, each under its own line.
class HouseWordsBar extends StatelessWidget {
  const HouseWordsBar({
    super.key,
    required this.places,
    required this.current,
    required this.onPlace,
  });

  final List<String> places;
  final int current;
  final ValueChanged<int> onPlace;

  @override
  Widget build(BuildContext context) => Material(
    color: HsBar.background,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        HsBar.lineInset,
        0,
        HsBar.lineInset,
        math.max(HsBar.gestureArea, MediaQuery.viewPaddingOf(context).bottom),
      ),
      // As wide as the main button at most, so every word stays near the hand.
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HsBar.maxWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = _columns(context, constraints.maxWidth);
              final rows = (places.length / columns).ceil();
              final cell = constraints.maxWidth / columns;
              final height = math.max(
                HsBar.wordHeight,
                houseLineHeight(context, HsBar.wordStyle) + 2 * HsSpace.grid,
              );
              return SizedBox(
                height: height * rows,
                child: Stack(
                  children: [
                    for (var row = 0; row < rows; row++)
                      Positioned(
                        top: row * height,
                        left: 0,
                        right: 0,
                        height: HsStroke.rule,
                        child: const ColoredBox(color: HsBar.line),
                      ),
                    for (final (index, place) in places.indexed)
                      PositionedDirectional(
                        start: index % columns * cell,
                        top: index ~/ columns * height,
                        width: cell,
                        height: height,
                        child: _Word(
                          place,
                          current: index == current,
                          onTap: () => onPlace(index),
                        ),
                      ),
                    AnimatedPositionedDirectional(
                      key: const ValueKey('mark'),
                      duration: HouseMotion.duration(context, HsMotion.base),
                      curve: HouseMotion.standard,
                      start:
                          (current % columns + .5) * cell -
                          HsBar.markLength / 2,
                      top: current ~/ columns * height,
                      width: HsBar.markLength,
                      height: HsBar.markThickness,
                      child: const _Mark(
                        BorderRadius.vertical(
                          bottom: Radius.circular(HsBar.markThickness),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  int _columns(BuildContext context, double width) {
    final widest = _widest(context, places);
    for (var rows = 1; rows < places.length; rows++) {
      final columns = (places.length / rows).ceil();
      if (widest + HsSpace.relatedLines <= width / columns) return columns;
    }
    return 1;
  }
}

/// The same words down the left side, for a laptop or a phone lying down. The
/// line stands between them and the page.
class HouseWordsSide extends StatelessWidget {
  const HouseWordsSide({
    super.key,
    required this.places,
    required this.current,
    required this.onPlace,
    this.name,
    this.leading,
    this.last,
    this.onLast,
  }) : assert(name == null || leading == null);

  final List<String> places;
  final int current;
  final ValueChanged<int> onPlace;

  /// The app's name, at the same spot as on a phone.
  final HouseName? name;

  /// Anything else in the name's place. It gets the width the words leave.
  final Widget? leading;

  /// One more word at the foot, such as Settings.
  final String? last;
  final VoidCallback? onLast;

  @override
  Widget build(BuildContext context) {
    final height = math.max(
      HsRail.wordHeight,
      houseLineHeight(context, HsBar.wordStyle) + 2 * HsSpace.grid,
    );
    // Room for the longest word or the name on one line, at any text size.
    var widest = _widest(context, [...places, ?last]);
    if (name case final name?) {
      final size = HsType.name.fontSize!;
      final unit = MediaQuery.textScalerOf(context).scale(size) / size;
      final dot = (HsDot.gap + HsDot.size) * unit;
      widest = math.max(
        widest,
        houseWordWidth(context, name.name, HsType.name) + dot,
      );
    }
    return Material(
      color: HsRail.background,
      child: SizedBox(
        width: math.max(HsRail.width, widest + 2 * HsLayout.pageMargin),
        child: Stack(
          children: [
            const PositionedDirectional(
              end: 0,
              top: HsBar.lineInset,
              bottom: HsBar.lineInset,
              width: HsStroke.rule,
              child: ColoredBox(color: HsRail.line),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: houseTopSpace(context),
                    start: HsLayout.pageMargin,
                    end: HsLayout.pageMargin,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: HsLayout.touchTarget,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: name ?? leading,
                    ),
                  ),
                ),
                const SizedBox(height: HsSpace.titleToContent),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: height * places.length,
                      child: Stack(
                        children: [
                          for (final (index, place) in places.indexed)
                            Positioned(
                              top: index * height,
                              left: 0,
                              right: 0,
                              height: height,
                              child: _Word(
                                place,
                                current: index == current,
                                beside: true,
                                onTap: () => onPlace(index),
                              ),
                            ),
                          AnimatedPositionedDirectional(
                            key: const ValueKey('mark'),
                            duration: HouseMotion.duration(
                              context,
                              HsMotion.base,
                            ),
                            curve: HouseMotion.standard,
                            end: 0,
                            top: (current + .5) * height - HsBar.markLength / 2,
                            width: HsBar.markThickness,
                            height: HsBar.markLength,
                            child: const _Mark(
                              BorderRadiusDirectional.horizontal(
                                start: Radius.circular(HsBar.markThickness),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (last case final word?)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: math.max(
                        HsBar.lineInset,
                        MediaQuery.paddingOf(context).bottom,
                      ),
                    ),
                    child: SizedBox(
                      height: height,
                      child: _Word(word, beside: true, onTap: onLast),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

double _widest(BuildContext context, List<String> words) => words.fold(
  0,
  (width, word) =>
      math.max(width, houseWordWidth(context, word, HsBar.wordStyle)),
);

class _Mark extends StatelessWidget {
  const _Mark(this.radius);

  final BorderRadiusGeometry radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: radius,
    ),
  );
}

class _Word extends StatelessWidget {
  const _Word(
    this.word, {
    this.current = false,
    this.beside = false,
    required this.onTap,
  });

  final String word;
  final bool current;
  final bool beside;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: current,
    enabled: onTap != null,
    label: word,
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(HsRadius.word)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: beside ? HsLayout.pageMargin : 0,
          ),
          child: Align(
            alignment: beside
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            child: AnimatedDefaultTextStyle(
              duration: HouseMotion.duration(context, HsMotion.fast),
              style: HsBar.wordStyle.copyWith(
                color: current ? HsBar.current : HsBar.other,
              ),
              child: Text(word),
            ),
          ),
        ),
      ),
    ),
  );
}
