import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
///
/// Await [prepare] in `main`, before `runApp`, so the letter waits for
/// Android's launch screen to leave.
class HouseOpening extends StatefulWidget {
  const HouseOpening({
    super.key,
    required this.name,
    this.enabled = true,
    this.letterScale = kIsWeb ? HsOpening.letterScale : HsOpening.launchScale,
    required this.child,
  });

  final String name;
  final bool enabled;

  /// The size of the first letter against its size in the name at 100% text. On
  /// a phone it is the size of the launcher icon's letter on Android's launch
  /// screen, so the letter does not jump when the app takes over.
  final double letterScale;
  final Widget child;

  /// How long the letter waits for a launch screen that never says it left. A
  /// phone needs a fraction of it; a very busy one can need more than a second,
  /// and a letter that left too early is seen twice.
  static const patience = Duration(seconds: 2);

  static const _android = MethodChannel('house.style/launch');
  static bool _played = false;
  static bool _fromIcon = true;
  static Future<bool>? _screenLeft;

  /// Asks Android how the app was opened and when its launch screen leaves.
  ///
  /// That screen stays on top for a moment after the first frame. The opening
  /// holds its first picture, the same letter, until then. It does not play at
  /// all when the launcher did not open the app. Elsewhere this does nothing.
  static Future<void> prepare() async {
    WidgetsFlutterBinding.ensureInitialized();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final fromIcon = _android.invokeMethod<bool>('fromIcon');
      _fromIcon = await fromIcon.timeout(patience) ?? true;
      _screenLeft = _android
          .invokeMethod<bool>('left')
          .then((letter) => letter ?? true, onError: (_) => true);
    } on Exception {
      // Nobody to ask, so there is nothing to wait for.
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _played = false;
    _fromIcon = true;
    _screenLeft = null;
  }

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
  Timer? _patience;
  bool _decided = false;
  _OpeningText? _text;

  void _disposeText() {
    _text?.dispose();
    _text = null;
  }

  _OpeningText _openingText(TextScaler scaler, TextDirection direction) {
    final existing = _text;
    if (existing != null && existing.matches(widget.name, scaler, direction)) {
      return existing;
    }
    existing?.dispose();
    return _text = _OpeningText(widget.name, scaler, direction);
  }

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
        HouseOpening._fromIcon &&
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
      final screenLeft = HouseOpening._screenLeft;
      if (screenLeft == null) return _start(controller);
      _patience = Timer(HouseOpening.patience, () => _start(controller));
      screenLeft.then((letter) {
        if (_controller != controller) return;
        // Without the letter on it, there is none to carry on from.
        letter ? _start(controller) : _finish();
      });
    });
  }

  void _start(AnimationController controller) {
    _patience?.cancel();
    if (_controller != controller || controller.isAnimating) return;
    controller.forward().whenComplete(_finish);
  }

  void _finish() {
    _patience?.cancel();
    final controller = _controller;
    if (controller == null || !mounted) return;
    _disposeText();
    setState(() => _controller = null);
    _landing.value = null;
    controller.dispose();
  }

  @override
  void dispose() {
    _patience?.cancel();
    _disposeText();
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
                        text: _openingText(
                          MediaQuery.textScalerOf(context),
                          Directionality.of(context),
                        ),
                        letterScale: widget.letterScale,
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

/// How high the capital letters of the name stand: .7 of their size.
const _capHeight = 14.7;

class _OpeningText {
  _OpeningText(this.name, this.scaler, this.direction)
    : firstChar = name.characters.first,
      whole = _layout(name, scaler, direction),
      letter = _layout(name.characters.first, scaler, direction),
      unit = scaler.scale(HsType.name.fontSize!) / HsType.name.fontSize! {
    baseline = whole.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    // Where the second letter starts in the finished name, kerning included.
    rest = whole
        .getOffsetForCaret(TextPosition(offset: firstChar.length), Rect.zero)
        .dx;
  }

  final String name;
  final TextScaler scaler;
  final TextDirection direction;
  final String firstChar;
  final TextPainter whole;
  final TextPainter letter;
  final double unit;
  late final double baseline;
  late final double rest;

  static TextPainter _layout(
    String text,
    TextScaler scaler,
    TextDirection direction,
  ) => TextPainter(
    text: TextSpan(text: text, style: HsType.name),
    textDirection: direction,
    textScaler: scaler,
  )..layout();

  bool matches(String name, TextScaler scaler, TextDirection direction) =>
      this.name == name && this.scaler == scaler && this.direction == direction;

  void dispose() {
    whole.dispose();
    letter.dispose();
  }
}

class _OpeningPainter extends CustomPainter {
  _OpeningPainter({
    required this.progress,
    required this.landing,
    required this.page,
    required this.text,
    required this.letterScale,
  }) : super(repaint: Listenable.merge([progress, landing]));

  final Animation<double> progress;
  final ValueNotifier<HouseNameSpot?> landing;
  final GlobalKey page;
  final _OpeningText text;
  final double letterScale;

  static final _coverPaint = Paint();
  static final _layerPaint = Paint();
  static final _dotPaint = Paint()..color = HsDot.still;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final spot = landing.value;
    final cover = 1 - Curves.easeInOut.transform(((t - .31) / .47).clamp(0, 1));
    canvas.drawRect(
      Offset.zero & size,
      _coverPaint..color = HsColors.ground.withValues(alpha: cover),
    );

    final whole = text.whole;
    final letter = text.letter;
    final unit = text.unit;
    final baseline = text.baseline;
    final rest = text.rest;

    final move = spot == null ? 0.0 : _part(t, 0, 1);
    final write = spot == null ? 0.0 : _part(t, .2, 1);
    // The launch screen does not follow the reader's text size.
    final first = letterScale / unit;
    final scale = first + (1 - first) * move;
    final written = letter.width + (whole.width - letter.width) * write;
    // On the icon the dot is a full stop: smaller and closer to the letter than
    // in the name.
    double grow(double icon, double name) => icon + (name - icon) * move;
    final radius = grow(HsOpening.dotSize, HsDot.size) / 2 * unit;
    Offset dot(double edge) => Offset(
      edge + grow(HsOpening.dotGap, HsDot.gap) * unit + radius,
      baseline - radius,
    );
    final icon =
        HsOpening.launchDots[text.firstChar] ?? const Offset(.457, .412);
    const startRadius = HsOpening.dotSize / 2;
    final from =
        size.center(icon * (_capHeight * letterScale)) -
        Offset(
              letter.width + (HsOpening.dotGap + startRadius) * unit,
              baseline - startRadius * unit,
            ) *
            first;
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
        _layerPaint..color = Colors.white.withValues(alpha: ink),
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
    canvas.drawCircle(dot(written), radius, _dotPaint);
    if (ink < 1) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OpeningPainter old) =>
      old.progress != progress ||
      old.text != text ||
      old.letterScale != letterScale;
}
