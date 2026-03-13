// ignore_for_file: avoid_web_libraries_in_flutter
// Web implementation: reads window._flutterCtrlDown set by index.html.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Access window._flutterCtrlDown using unsafe interop for dynamic property access.
bool get flutterCtrlDown {
  try {
    // Get the window object
    final window = globalContext;
    // Check if the property exists and read it
    if (window.has('_flutterCtrlDown')) {
      final value = window.getProperty('_flutterCtrlDown'.toJS);
      // Convert JSAny? to bool
      if (value != null && value.typeofEquals('boolean')) {
        return (value as JSBoolean).toDart;
      }
    }
    return false;
  } catch (e) {
    // Log error for debugging
    // ignore: avoid_print
    print('[ZOOM] JS interop error: $e');
    return false;
  }
}
