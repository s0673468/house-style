import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'action.dart';
import 'house_motion.dart';
import 'sheet.dart';
import 'tokens.g.dart';

/// The dot after an app's name is its only status light.
enum HouseDot {
  still('all well', HsDot.still),
  working('working', HsDot.working),
  needsYou('needs you', HsDot.needsYou);

  const HouseDot(this.words, this.color);

  /// What a screen reader says after the name.
  final String words;
  final Color color;
}

/// The app's name with its dot, the first thing on every first screen.
///
/// [says] is one plain sentence about the dot: what it is doing, or what it
/// needs. Give it whenever the dot is [HouseDot.needsYou]; tapping the name
/// shows it. Add [fixLabel] and [onFix] when one button settles the matter.
class HouseName extends StatefulWidget {
  const HouseName(
    this.name, {
    super.key,
    this.dot = HouseDot.still,
    this.says,
    this.fixLabel,
    this.onFix,
  }) : assert((fixLabel == null) == (onFix == null));

  final String name;
  final HouseDot dot;
  final String? says;
  final String? fixLabel;
  final VoidCallback? onFix;

  @override
  State<HouseName> createState() => _HouseNameState();
}

class _HouseNameState extends State<HouseName> implements HouseNameSpot {
  final _text = GlobalKey();
  HouseNameLanding? _landing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final landing = HouseNameScope.maybeOf(context);
    if (landing == _landing) return;
    _landing?.remove(this);
    _landing = landing?..add(this);
  }

  @override
  void dispose() {
    _landing?.remove(this);
    super.dispose();
  }

  @override
  Offset? origin(RenderObject? page) {
    final box = _text.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize && page != null
        ? box.localToGlobal(Offset.zero, ancestor: page)
        : null;
  }

  void _say() => showHouseSheet<void>(
    context,
    under: context,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.says!, style: HsType.lead),
        if (widget.onFix case final fix?) ...[
          const SizedBox(height: HsSpace.betweenSections),
          HouseMainButton(
            label: widget.fixLabel!,
            onPressed: () {
              Navigator.pop(sheet);
              fix();
            },
          ),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final says = widget.says;
    final tap = says == null ? null : _say;
    Widget name = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: HsLayout.touchTarget),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    widget.name,
                    key: _text,
                    style: HsType.name,
                    textWidthBasis: TextWidthBasis.longestLine,
                  ),
                ),
                _Dot(widget.dot),
              ],
            ),
          ),
        ],
      ),
    );
    if (_landing case final landing?) {
      // The opening draws the name until it has landed here.
      name = ValueListenableBuilder(
        valueListenable: landing.landing,
        builder: (context, spot, child) => Opacity(
          opacity: spot == this ? 0 : 1,
          alwaysIncludeSemantics: true,
          child: child,
        ),
        child: name,
      );
    }
    return Semantics(
      container: true,
      header: true,
      button: tap == null ? null : true,
      liveRegion: widget.dot == HouseDot.needsYou,
      label:
          '${widget.name}, ${widget.dot.words}${says == null ? '' : '. $says'}',
      onTap: tap,
      excludeSemantics: true,
      child: tap == null
          ? name
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: tap,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                child: name,
              ),
            ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot(this.dot);

  final HouseDot dot;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    // One breath is in and out.
    duration: HsMotion.breath ~/ 2,
  );
  late final _glow = CurvedAnimation(parent: _breath, curve: Curves.easeInOut);

  void _sync() {
    final working = widget.dot == HouseDot.working;
    if (working && !HouseMotion.isDisabled(context)) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else {
      // Under reduced motion the glow stays on, without moving.
      _breath
        ..stop()
        ..value = working ? 1 : 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Dot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _glow.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = HsType.name.fontSize!;
    final unit = MediaQuery.textScalerOf(context).scale(size) / size;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: HsDot.gap * unit),
      child: _StandsOnBaseline(
        child: CustomPaint(
          size: Size.square(HsDot.size * unit),
          painter: HouseDotPainter(
            color: widget.dot.color,
            glow: _glow,
            glowing: widget.dot == HouseDot.working,
          ),
        ),
      ),
    );
  }
}

/// Gives a picture a baseline: its lower edge, as a full stop has.
class _StandsOnBaseline extends SingleChildRenderObjectWidget {
  const _StandsOnBaseline({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStandsOnBaseline();
}

class _RenderStandsOnBaseline extends RenderProxyBox {
  @override
  double computeDistanceToActualBaseline(TextBaseline baseline) => size.height;

  @override
  double computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => getDryLayout(constraints).height;
}

/// Public so acceptance tests can read the dot that is really painted.
class HouseDotPainter extends CustomPainter {
  HouseDotPainter({
    required this.color,
    required this.glow,
    required this.glowing,
  }) : super(repaint: glow);

  final Color color;
  final Animation<double> glow;
  final bool glowing;

  static final _glowPaint = Paint();
  static final _ringPaint = Paint();
  static final _dotPaint = Paint();
  static double _cachedBlurSigma = -1;
  static MaskFilter? _cachedBlur;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.width / HsDot.size;
    if (glowing) {
      // Never quite out, so the state still reads between two breaths.
      final strength = .3 + .7 * glow.value;
      final sigma = HsDot.glowBlur * unit / 2;
      if (_cachedBlurSigma != sigma) {
        _cachedBlurSigma = sigma;
        _cachedBlur = MaskFilter.blur(BlurStyle.normal, sigma);
      }
      _glowPaint
        ..color = color.withValues(alpha: HsDot.glowOpacity * strength)
        ..maskFilter = _cachedBlur;
      _ringPaint.color = color.withValues(alpha: HsDot.ringOpacity * strength);
      canvas
        ..drawCircle(center, HsDot.glowRadius * unit, _glowPaint)
        ..drawCircle(center, HsDot.ringRadius * unit, _ringPaint);
    }
    canvas.drawCircle(center, size.width / 2, _dotPaint..color = color);
  }

  @override
  bool shouldRepaint(HouseDotPainter old) =>
      old.color != color || old.glow != glow || old.glowing != glowing;
}

/// The empty space above the row that holds the name or a page's title, so it
/// sits at the same height in every app. Space a [SafeArea] already took counts.
double houseTopSpace(BuildContext context) {
  final view = View.of(context);
  final open = MediaQuery.paddingOf(context).top;
  final screen = math.max(view.viewPadding.top / view.devicePixelRatio, open);
  return math.max(HsLayout.nameRowTop, screen) - (screen - open);
}

/// The first row of a first page: the name at the left, at most one quiet
/// control at the right, usually [HouseMoreButton]. Place it at the top of the
/// page's scrolling content, inside the page margin.
///
/// Inside a `HouseFrame` leave [name] out. The frame knows it, and moves it to
/// the side column when the window is wide.
class HouseTopRow extends StatelessWidget {
  const HouseTopRow({super.key, this.name, this.trailing});

  final Widget? name;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final frame = HouseFrameName.maybeOf(context);
    return Padding(
      padding: EdgeInsets.only(top: houseTopSpace(context)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: HsLayout.touchTarget),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child:
                    name ?? (frame == null || frame.beside ? null : frame.name),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// The three quiet dots at the top right.
class HouseMoreButton extends StatelessWidget {
  const HouseMoreButton({
    super.key,
    required this.onPressed,
    this.label = 'More',
  });

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    padding: EdgeInsets.zero,
    // The dots end on the page margin; the target reaches inwards from there.
    alignment: AlignmentDirectional.centerEnd,
    constraints: const BoxConstraints.tightFor(
      width: HsLayout.touchTarget,
      height: HsLayout.touchTarget,
    ),
    icon: const CustomPaint(size: Size(17, 3), painter: _MorePainter()),
  );
}

class _MorePainter extends CustomPainter {
  const _MorePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = HsHeader.iconColor;
    final radius = size.height / 2;
    for (var i = 0; i < 3; i++) {
      final x = radius + i * (size.width - size.height) / 2;
      canvas.drawCircle(Offset(x, radius), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_MorePainter oldDelegate) => false;
}

/// What the frame tells the pages inside it about the name.
class HouseFrameName extends InheritedWidget {
  const HouseFrameName({
    super.key,
    required this.name,
    required this.beside,
    required super.child,
  });

  final Widget name;

  /// The name already stands in the side column.
  final bool beside;

  static HouseFrameName? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HouseFrameName>();

  @override
  bool updateShouldNotify(HouseFrameName oldWidget) =>
      oldWidget.name != name || oldWidget.beside != beside;
}

/// A name the opening can land on.
abstract interface class HouseNameSpot {
  Offset? origin(RenderObject? page);
}

/// The opening, seen from a name.
abstract interface class HouseNameLanding {
  ValueNotifier<HouseNameSpot?> get landing;
  void add(HouseNameSpot name);
  void remove(HouseNameSpot name);
}

class HouseNameScope extends InheritedWidget {
  const HouseNameScope({
    super.key,
    required this.landing,
    required super.child,
  });

  final HouseNameLanding landing;

  static HouseNameLanding? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HouseNameScope>()?.landing;

  @override
  bool updateShouldNotify(HouseNameScope oldWidget) =>
      oldWidget.landing != landing;
}
