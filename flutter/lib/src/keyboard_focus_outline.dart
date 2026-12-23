import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'house_motion.dart';
import 'tokens.g.dart';
import 'browser_pointer_stub.dart'
    if (dart.library.js_interop) 'browser_pointer_web.dart';

/// One keyboard-only ring for Material and custom controls, outside their bounds.
/// The overlay never participates in focus, pointer input or layout.
class KeyboardFocusOutline extends StatefulWidget {
  const KeyboardFocusOutline({super.key, required this.child});
  final Widget child;

  @override
  State<KeyboardFocusOutline> createState() => _KeyboardFocusOutlineState();
}

class _KeyboardFocusOutlineState extends State<KeyboardFocusOutline> {
  final _overlay = GlobalKey();
  bool _keyboard = false;
  bool _scheduled = false;
  Rect? _rect;
  late final VoidCallback _stopBrowserPointerWatch;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_update);
    HardwareKeyboard.instance.addHandler(_onKey);
    _stopBrowserPointerWatch = watchBrowserPointerDown(_hideOutline);
  }

  void _hideOutline() {
    _keyboard = false;
    if (mounted && _rect != null) setState(() => _rect = null);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      _keyboard = true;
      _update();
    }
    return false;
  }

  /// A field being typed in already shows its own ring and cursor. Text that
  /// can only be read has neither, so it keeps this ring.
  static bool _isTyping(FocusNode focus) {
    final field = focus.context?.findAncestorWidgetOfExactType<EditableText>();
    return field != null && !field.readOnly;
  }

  void _update() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final focus = FocusManager.instance.primaryFocus;
      // Shortcut listeners and page scopes receive keys but are not controls.
      final target =
          focus == null ||
              focus is FocusScopeNode ||
              focus.skipTraversal ||
              _isTyping(focus)
          ? null
          : focus.context?.findRenderObject();
      final overlay = _overlay.currentContext?.findRenderObject();
      Rect? next;
      if (_keyboard &&
          target is RenderBox &&
          target.attached &&
          target.hasSize &&
          overlay is RenderBox &&
          overlay.attached &&
          overlay.hasSize) {
        next =
            overlay.globalToLocal(target.localToGlobal(Offset.zero)) &
            target.size;
        if (next.isEmpty || !next.overlaps(Offset.zero & overlay.size)) {
          next = null;
        }
      }
      if (next != _rect) setState(() => _rect = next);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_update);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _stopBrowserPointerWatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _hideOutline(),
    child: NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _update();
        return false;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          _update();
          final theme = Theme.of(context);
          final reducedMotion = HouseMotion.isDisabled(context);
          return Semantics(
            container: true,
            explicitChildNodes: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Theme(
                  data: theme.copyWith(
                    splashFactory: reducedMotion
                        ? NoSplash.splashFactory
                        : theme.splashFactory,
                    expansionTileTheme: theme.expansionTileTheme.copyWith(
                      expansionAnimationStyle: AnimationStyle(
                        duration: HouseMotion.duration(
                          context,
                          HouseMotion.base,
                        ),
                        reverseDuration: HouseMotion.duration(
                          context,
                          HouseMotion.fast,
                        ),
                        curve: HouseMotion.standard,
                        reverseCurve: HouseMotion.leave,
                      ),
                    ),
                  ),
                  child: widget.child,
                ),
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: _overlay,
                        foregroundPainter: KeyboardFocusPainter(
                          rect: _rect,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// Public so acceptance tests can verify the actual painted ring geometry.
class KeyboardFocusPainter extends CustomPainter {
  const KeyboardFocusPainter({required this.rect, required this.color});
  final Rect? rect;
  final Color color;
  static const width = HsStroke.focus;
  static const offset = HsStroke.focusOffset;

  @override
  void paint(Canvas canvas, Size size) {
    if (rect == null) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect!.inflate(offset + width / 2),
        // The ring follows the main button's rounder corners.
        Radius.circular(
          (rect!.height >= HsMainButton.height
                  ? HsRadius.button
                  : HsRadius.word) +
              offset,
        ),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(KeyboardFocusPainter oldDelegate) =>
      oldDelegate.rect != rect || oldDelegate.color != color;
}
