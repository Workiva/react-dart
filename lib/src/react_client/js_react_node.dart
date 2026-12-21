import 'dart:js_interop';

import 'package:react/react_client/react_interop.dart' show jsNull, ReactElement;

import '../typedefs.dart' show ReactNode;

extension type JSReactNode(JSAny _) implements JSAny {
  static JSReactNode? toJs(ReactNode? dart) {
    final js = _jsifyReactNode(dart);
    return js == null ? jsNull : JSReactNode(js);
  }
}

JSAny? _jsifyReactNode(Object? object) {
  if (object == null) return jsNull;

  // E.g., ReactElement
  if (object.isA<JSAny>()) return object as JSAny;

  return switch (object) {
    String() => object.toJS,
    num() => object.toJS,
    bool() => object.toJS,
    List<ReactElement>() => object.toJS,
    List() => object.map(_jsifyReactNode).toList().toJS,
    // Unsupported objects.
    _ => object.toJSBox,
  };
}
