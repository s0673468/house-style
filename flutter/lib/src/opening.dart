import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'name.dart';
import 'tokens.g.dart';

/// The way every app in the family opens, once, on a cold start.
///
/// The launcher icon's letter and dot shrink from the middle to the top left,
/// the rest of the name is written between them, and the page rises into place.
/// It is a drawing on top of a page that already works: touches go straight
/// through and end it at once. It does nothing under reduced motion.
///
/// Put it inside `MaterialApp.builder`, or around the home page. The first
/// [HouseName] on the first frame is where the letter lands. Without one, the
/// letter simply fades away with the ground.
///
/// Set [enabled] to false when something other than the launcher opened the
/// app, such as a reminder or a link.
class HouseOpening extends StatefulWidget {
  const HouseOpening({
    super.key,
    required this.name,
    this.enabled = true,
    this.letterScale = HsOpening.letterScale,
    required this.child,
  });

  final String name;
  final bool enabled;

  /// The size of the first letter against its size in the name. Match it to the
  /// launch screen, so the letter does not jump when the app takes over.
  final double letterScale;
  final Widget child;

  static bool _played = false;

  @visibleForTesting
  static void resetForTest() => _played = false;

  @override
  State<HouseOpening> createState() => _HouseOpeningState();
}

class _HouseOpeningState extends State<HouseOpening>
    with SingleTickerProviderStateMixin
    implements HouseNameLanding {
  final _page = GlobalKey();
  final _names = <HouseNameSpot>[];
  final _landing = ValueNotifier<HouseNameSpot?>(null);
  AnimationController? _controller;
  bool _decided = false;

  @override
  ValueNotifier<HouseNameSpot?> get landing => _landing;

  @override
  void add(HouseNameSpot name) => _names.add(name);

  @override
  void remove(HouseNameSpot name) {
    _names.remove(name);
    // Its page is going away, so there is nowhere left to land.
    if (_landing.value == name) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) {
      if (HouseMotion.isDisabled(context)) _finish();
      return;
    }
    _decided = true;
    final play =
        widget.enabled &&
        !HouseOpening._played &&
        !HouseMotion.isDisabled(context);
    HouseOpening._played = true;
    if (!play) return;
    final controller = _controller = AnimationController(
      vsync: this,
      duration: HsMotion.opening,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _controller != controller) return;
      _landing.value = _names.firstOrNull;
      controller.forward().whenComplete(_finish);
    });
  }

  void _finish() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    setState(() => _controller = null);
    _landing.value = null;
    controller.dispose();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    _landing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return HouseNameScope(
      landing: this,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _finish(),
        child: ColoredBox(
          // While the page is still low, this is what shows above it.
          color: controller == null ? Colors.transparent : HsColors.ground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: controller ?? kAlwaysCompleteAnimation,
                builder: (context, child) => Transform.translate(
                  offset: Offset(
                    0,
                    controller == null
                        ? 0
                        : HsOpening.rise *
                              (1 - _part(controller.value, .37, 1)),
                  ),
                  child: child,
                ),
                child: KeyedSubtree(key: _page, child: widget.child),
              ),
              if (controller != null)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: _OpeningPainter(
                        progress: controller,
                        landing: _landing,
                        page: _page,
                        name: widget.name,
                        letterScale: widget.letterScale,
                        scaler: MediaQuery.textScalerOf(context),
                        direction: Directionality.of(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How far a part has come that runs from [from] to [to] of the whole, with a
/// fast start and a soft landing. A little gentler than the standard curve: a
/// cold start drops frames, and the letter should be seen moving.
double _part(double value, double from, double to) {
  final t = ((value - from) / (to - from)).clamp(0.0, 1.0);
  return 1 - math.pow(1 - t, 3.2).toDouble();
}

class _OpeningPainter extends CustomPainter {
  _OpeningPainter({
    required this.progress,
    required this.landing,
    required this.page,
    required this.name,
    required this.letterScale,
    required this.scaler,
    required this.direction,
  }) : super(repaint: Listenable.merge([progress, landing]));

  final Animation<double> progress;
  final ValueNotifier<HouseNameSpot?> landing;
  final GlobalKey page;
  final String name;
  final double letterScale;
  final TextScaler scaler;
  final TextDirection direction;

  TextPainter _text(String text) => TextPainter(
    text: TextSpan(text: text, style: HsType.name),
    textDirection: direction,
    textScaler: scaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final spot = landing.value;
    final cover = 1 - Curves.easeInOut.transform(((t - .31) / .47).clamp(0, 1));
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = HsColors.ground.withValues(alpha: cover),
    );

    final whole = _text(name);
    final letter = _text(name.characters.first);
    final unit = scaler.scale(HsType.name.fontSize!) / HsType.name.fontSize!;
    final baseline = whole.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    const radius = HsDot.size / 2;

    final move = spot == null ? 0.0 : _part(t, 0, 1);
    final write = spot == null ? 0.0 : _part(t, .2, 1);
    final scale = letterScale + (1 - letterScale) * move;
    // Where the second letter starts in the finished name, kerning included.
    final rest = whole
        .getOffsetForCaret(
          TextPosition(offset: name.characters.first.length),
          Rect.zero,
        )
        .dx;
    final written = letter.width + (whole.width - letter.width) * write;
    final mark = Size(
      letter.width + (HsDot.gap + HsDot.size) * unit,
      whole.height,
    );
    final from =
        size.center(Offset.zero) - mark.center(Offset.zero) * letterScale;
    final to = spot?.origin(page.currentContext?.findRenderObject()) ?? from;
    final origin = Offset.lerp(from, to, move)!;
    // Nowhere to land: the letter leaves together with the ground.
    final ink = spot == null ? cover : 1.0;

    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    if (ink < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: ink),
      );
    }
    letter.paint(canvas, Offset.zero);
    if (write > 0) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(rest, -whole.height, written, whole.height * 2),
      );
      whole.paint(canvas, Offset.zero);
      canvas.restore();
    }
    canvas.drawCircle(
      Offset(written + (HsDot.gap + radius) * unit, baseline - radius * unit),
      radius * unit,
      Paint()..color = HsDot.still,
    );
    if (ink < 1) canvas.restore();
    canvas.restore();
    whole.dispose();
    letter.dispose();
  }

  @override
  bool shouldRepaint(_OpeningPainter old) =>
      old.progress != progress ||
      old.name != name ||
      old.letterScale != letterScale ||
      old.scaler != scaler ||
      old.direction != direction;
}
