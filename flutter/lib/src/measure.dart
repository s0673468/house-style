import 'package:flutter/widgets.dart';

/// The width the widest single word of [text] needs at the current text size.
double houseWordWidth(BuildContext context, String text, TextStyle style) {
  final painter = _measure(context, text, style);
  final width = painter.minIntrinsicWidth.ceilToDouble();
  painter.dispose();
  return width;
}

/// The width [text] needs to stay on one line.
double houseLineWidth(
  BuildContext context,
  String text,
  TextStyle style, {
  TextScaler? scaler,
}) {
  final painter = _measure(context, text, style, scaler);
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

TextPainter _measure(
  BuildContext context,
  String text,
  TextStyle style, [
  TextScaler? scaler,
]) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: Directionality.of(context),
  locale: Localizations.maybeLocaleOf(context),
  textScaler: scaler ?? MediaQuery.textScalerOf(context),
)..layout();

/// The height of one line of [style] at the current text size.
double houseLineHeight(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
