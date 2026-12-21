import 'dart:js_interop';

import 'package:react/react_client/react_interop.dart';
import 'package:react/src/react_client/js_react_node.dart';
import 'package:web/web.dart';

extension type ReactDOM._(JSObject _) {
  external static Element? findDOMNode(JSAny? object);
  external static dynamic render(JSReactNode? component, Element element);
  external static bool unmountComponentAtNode(Element element);
  external static ReactPortal createPortal(JSReactNode? children, Element container);
}
