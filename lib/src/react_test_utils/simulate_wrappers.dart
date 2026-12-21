// Copyright (c) 2016, the Clean project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';

import 'package:react/src/react_client/internal_react_interop.dart' show JSComponentInstance;

@JS('React.addons.TestUtils.Simulate')
extension type Simulate._(JSObject _) {
  external static void animationEnd(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void animationIteration(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void animationStart(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void blur(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void change(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void click(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void contextMenu(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void copy(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void compositionEnd(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void compositionStart(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void compositionUpdate(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void cut(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void doubleClick(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void drag(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragEnd(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragEnter(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragExit(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragLeave(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragOver(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void dragStart(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void drop(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void focus(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void gotPointerCapture(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void input(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void keyDown(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void keyPress(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void keyUp(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void lostPointerCapture(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void mouseDown(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void mouseMove(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void mouseOut(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void mouseOver(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void mouseUp(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerCancel(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerDown(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerEnter(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerLeave(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerMove(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerOut(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerOver(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void pointerUp(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void paste(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void scroll(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void submit(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void touchCancel(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void touchEnd(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void touchMove(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void touchStart(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void transitionEnd(JSComponentInstance componentOrNode, [JSObject eventData]);
  external static void wheel(JSComponentInstance componentOrNode, [JSObject eventData]);
}
