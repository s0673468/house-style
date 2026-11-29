import 'package:flutter/material.dart';

import 'house_motion.dart';

/// A state-preserving tab stack that fades in only the selected content.
///
/// Every child remains mounted, matching [IndexedStack]'s state contract.
/// Only the selected page is painted, including during a fade. Hidden pages
/// are offstage with ticking, semantics, and input disabled.
class SmoothIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const SmoothIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = HouseMotion.page,
  }) : assert(index >= 0),
       assert(index < children.length);

  @override
  State<SmoothIndexedStack> createState() => _SmoothIndexedStackState();
}

class _SmoothIndexedStackState extends State<SmoothIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _currentIndex;
  bool _motionDisabled = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = HouseMotion.isDisabled(context);
    if (disabled == _motionDisabled) return;
    _motionDisabled = disabled;
    if (disabled) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(SmoothIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (widget.index == _currentIndex) return;

    _currentIndex = widget.index;

    if (_motionDisabled || widget.duration == Duration.zero) {
      _controller.value = 1;
      return;
    }

    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _page({
    required int index,
    required bool visible,
    required double opacity,
    required bool interactive,
  }) {
    return KeyedSubtree(
      key: ValueKey<int>(index),
      child: Offstage(
        offstage: !visible,
        child: ExcludeFocus(
          excluding: !interactive,
          child: IgnorePointer(
            ignoring: !interactive,
            child: ExcludeSemantics(
              excluding: !interactive,
              child: TickerMode(
                enabled: interactive,
                child: Opacity(
                  opacity: opacity.clamp(0, 1),
                  child: widget.children[index],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = _motionDisabled
            ? 1.0
            : HouseMotion.standard.transform(_controller.value);

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (var i = 0; i < widget.children.length; i++)
                _page(
                  index: i,
                  visible: i == _currentIndex,
                  opacity: i == _currentIndex ? progress : 0,
                  interactive: i == _currentIndex,
                ),
            ],
          ),
        );
      },
    );
  }
}
