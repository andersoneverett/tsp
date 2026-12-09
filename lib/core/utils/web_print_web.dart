import 'dart:js_interop';

@JS('window.print')
external void _windowPrint();

bool triggerBrowserPrint() {
  _windowPrint();
  return true;
}
