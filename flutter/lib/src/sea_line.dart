import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'tokens.g.dart';

/// The range that is usual for him.
class HouseUsual {
  const HouseUsual(this.low, this.high) : assert(low <= high);

  final double low;
  final double high;
}

/// A measured line in sea light, over the band of what is usual.
///
/// [values] are evenly spaced, oldest first. A missing one is null and leaves a
/// gap; it is never drawn as zero. The line passes through every value and
/// never swings past one. Only the last value glows, because it is now; when
/// the last one is missing, nothing glows.
///
/// It draws itself once, left to right, the first time it is on screen. Give it
/// a [seenKey] when it can scroll away and come back, so it does not draw twice.
class HouseSeaLine extends StatefulWidget {
  const HouseSeaLine({
    super.key,
    required this.values,
    required this.summary,
    this.usual,
    this.low,
    this.high,
    this.height = 84,
    this.seenKey,
  });

  final List<double?> values;

  /// One sentence for a screen reader, such as "HRV, 58 ms, steady".
  final String summary;
  final HouseUsual? usual;

  /// The ends of the scale. Without them it fits the values and the band.
  final double? low;
  final double? high;
  final double height;
  final Object? seenKey;

  static final _seen = <Object>{};

  @override
  State<HouseSeaLine> createState() => _HouseSeaLineState();
}

class _HouseSeaLineState extends State<HouseSeaLine>
    with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: HsMotion.draw);
  late final _progress = CurvedAnimation(
    parent: _draw,
    curve: HouseMotion.standard,
  );
  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HouseMotion.isDisabled(context) ||
        HouseSeaLine._seen.contains(widget.seenKey)) {
      _draw.value = 1;
    }
    if (_draw.value == 1 || _draw.isAnimating) return;
    _scroll?.removeListener(_look);
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_look);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  /// Starts once any part of the line is really on screen.
  void _look() {
    if (!mounted || _draw.value > 0 || _draw.isAnimating) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    if (top >= screen || top + box.size.height <= 0) return;
    _scroll?.removeListener(_look);
    _scroll = null;
    if (widget.seenKey case final key?) HouseSeaLine._seen.add(key);
    _draw.forward();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_look);
    _progress.dispose();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: widget.summary,
    child: SizedBox(
      height: widget.height,
      width: double.infinity,
      child: CustomPaint(
        painter: HouseSeaLinePainter(
          progress: _progress,
          values: widget.values,
          usual: widget.usual,
          low: widget.low,
          high: widget.high,
        ),
      ),
    ),
  );
}

/// Public so a chart with its own axes can paint the same line.
class HouseSeaLinePainter extends CustomPainter {
  const HouseSeaLinePainter({
    required this.progress,
    required this.values,
    this.usual,
    this.low,
    this.high,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<double?> values;
  final HouseUsual? usual;
  final double? low;
  final double? high;

  static final _bandPaint = Paint()..color = HsChart.band;
  static final _linePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = HsChart.lineWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _glowPaint = Paint();
  static final _nowPaint = Paint();

  /// The centre of every value on a canvas of [size]; null where one is missing.
  List<Offset?> points(Size size) => _points(size, _scale());

  List<Offset?> _points(Size size, (double, double) bounds) {
    final (bottom, top) = bounds;
    // The glow of the last point needs its radius at the right edge.
    final width = math.max(0, size.width - HsChart.glowRadius);
    final step = values.length < 2 ? 0.0 : width / (values.length - 1);
    final span = top - bottom;
    return [
      for (final (index, value) in values.indexed)
        value == null
            ? null
            : Offset(
                values.length < 2 ? width.toDouble() : index * step,
                size.height * (1 - (value - bottom) / span),
              ),
    ];
  }

  (double, double) _scale() {
    double? least;
    double? most;
    void include(double value) {
      if (least == null || value < least!) least = value;
      if (most == null || value > most!) most = value;
    }

    for (final value in values) {
      if (value != null) include(value);
    }
    if (usual case final u?) {
      include(u.low);
      include(u.high);
    }
    if (least == null) return (0, 1);
    // Air above and below, so neither the line nor the glow is cut.
    final air = most == least ? 1.0 : (most! - least!) / 4;
    final bottom = low ?? least! - air;
    final top = high ?? most! + air;
    return top > bottom ? (bottom, top) : (bottom, bottom + 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = _scale();
    if (usual case final usual?) {
      final (bottom, top) = bounds;
      final span = top - bottom;
      double y(double value) => size.height * (1 - (value - bottom) / span);
      canvas.drawRRect(
        RRect.fromLTRBR(
          0,
          y(usual.high).clamp(0, size.height),
          size.width,
          y(usual.low).clamp(0, size.height),
          const Radius.circular(HsChart.bandRadius),
        ),
        _bandPaint,
      );
    }
    final spots = _points(size, bounds);
    final drawn = progress.value;
    _linePaint.shader = ui.Gradient.linear(Offset.zero, Offset(size.width, 0), [
      HsColors.sea.withValues(alpha: HsChart.lineStartOpacity),
      HsColors.sea,
    ]);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        -HsChart.lineWidth,
        -HsChart.glowRadius,
        size.width * drawn,
        size.height + HsChart.glowRadius,
      ),
    );
    var run = <Offset>[];
    for (final spot in spots) {
      if (spot != null) {
        run.add(spot);
      } else if (run.isNotEmpty) {
        canvas.drawPath(_through(run), _linePaint);
        run.clear();
      }
    }
    if (run.isNotEmpty) {
      canvas.drawPath(_through(run), _linePaint);
    }
    canvas.restore();

    final now = spots.lastOrNull;
    if (now == null) return;
    // The point lights up as the line reaches it.
    final light = ((drawn - .9) / .1).clamp(0.0, 1.0);
    if (light == 0) return;
    canvas
      ..drawCircle(
        now,
        HsChart.glowRadius,
        _glowPaint
          ..shader = ui.Gradient.radial(now, HsChart.glowRadius, [
            HsColors.sea.withValues(alpha: HsChart.glowOpacity * light),
            HsColors.sea.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(
        now,
        HsChart.nowRadius,
        _nowPaint..color = HsChart.now.withValues(alpha: light),
      );
  }

  /// A smooth path that never rises above or falls below its own points
  /// (monotone cubic, Fritsch and Carlson).
  static Path _through(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    // A lone value between two gaps is still a value: a round dot.
    if (points.length == 1) {
      return path..lineTo(points.first.dx + .01, points.first.dy);
    }
    final slopes = [
      for (var i = 0; i < points.length - 1; i++)
        (points[i + 1].dy - points[i].dy) / (points[i + 1].dx - points[i].dx),
    ];
    final tangents = [
      slopes.first,
      for (var i = 1; i < slopes.length; i++)
        slopes[i - 1] * slopes[i] <= 0
            ? 0.0
            : 2 / (1 / slopes[i - 1] + 1 / slopes[i]),
      slopes.last,
    ];
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      final third = (to.dx - from.dx) / 3;
      path.cubicTo(
        from.dx + third,
        from.dy + tangents[i] * third,
        to.dx - third,
        to.dy - tangents[i + 1] * third,
        to.dx,
        to.dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(HouseSeaLinePainter old) =>
      old.progress != progress ||
      old.values != values ||
      old.usual != usual ||
      old.low != low ||
      old.high != high;
}
