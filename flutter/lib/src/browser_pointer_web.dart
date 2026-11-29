import 'dart:js_interop';

@JS('document.addEventListener')
external void _addEventListener(String type, JSFunction listener, bool capture);

@JS('document.removeEventListener')
external void _removeEventListener(
  String type,
  JSFunction listener,
  bool capture,
);

/// Accessible DOM controls can consume pointer events before Flutter's Listener.
/// Observe the input mode only; never inspect or retain event contents.
void Function() watchBrowserPointerDown(void Function() onPointerDown) {
  final listener = ((JSAny? _) {
    onPointerDown();
  }).toJS;
  _addEventListener('pointerdown', listener, true);
  return () => _removeEventListener('pointerdown', listener, true);
}
