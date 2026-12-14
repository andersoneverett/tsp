import 'dart:js_interop';

@JS('window.print')
external void _windowPrint();

@JS('document.createElement')
external _JSElement _createElement(String tagName);

@JS('document.body')
external _JSElement? get _documentBody;

extension type _JSStyle(JSObject _) implements JSObject {
  external set position(String v);
  external set right(String v);
  external set bottom(String v);
  external set width(String v);
  external set height(String v);
  external set border(String v);
}

extension type _JSElement(JSObject _) implements JSObject {
  external _JSStyle get style;
  external _JSDocument? get contentDocument;
  external _JSWindow? get contentWindow;
  external void append(_JSElement child);
  external void remove();
}

extension type _JSWindow(JSObject _) implements JSObject {
  external void focus();
  external void print();
}

extension type _JSDocument(JSObject _) implements JSObject {
  external void open();
  external void write(String html);
  external void close();
}

bool triggerBrowserPrint({String? title, String? textContent}) {
  if (textContent == null || textContent.trim().isEmpty) {
    _windowPrint();
    return true;
  }

  try {
    final body = _documentBody;
    if (body == null) {
      _windowPrint();
      return true;
    }

    final escapedTitle = _escapeHtml(title ?? 'Teen Service Project Document');
    final escapedBody = _escapeHtml(textContent);

    final iframe = _createElement('iframe');
    iframe.style
      ..position = 'fixed'
      ..right = '0'
      ..bottom = '0'
      ..width = '0'
      ..height = '0'
      ..border = '0';

    body.append(iframe);
    final doc = iframe.contentDocument;
    if (doc == null) {
      iframe.remove();
      _windowPrint();
      return true;
    }

    doc.open();
    doc.write('''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>$escapedTitle</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      color: #0F172A;
      line-height: 1.55;
      margin: 28px;
    }
    h1 {
      font-size: 20px;
      border-bottom: 2px solid #0F172A;
      padding-bottom: 8px;
      margin-bottom: 16px;
    }
    pre {
      white-space: pre-wrap;
      font-family: inherit;
      font-size: 13px;
      margin: 0;
    }
  </style>
</head>
<body>
  <main>
    <h1>$escapedTitle</h1>
    <pre>$escapedBody</pre>
  </main>
</body>
</html>''');
    doc.close();

    final win = iframe.contentWindow;
    if (win != null) {
      win.focus();
      win.print();
    } else {
      _windowPrint();
    }

    Future<void>.delayed(const Duration(seconds: 2), () {
      iframe.remove();
    });
    return true;
  } catch (_) {
    _windowPrint();
    return true;
  }
}

String _escapeHtml(String input) {
  return input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}
