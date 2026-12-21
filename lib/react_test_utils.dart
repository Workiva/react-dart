// Copyright (c) 2016, the Clean project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@JS()
library react.test_utils;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:react/react_client.dart';
import 'package:react/react_client/js_interop_helpers.dart';
import 'package:react/react_client/react_interop.dart';
import 'package:react/src/react_client/internal_react_interop.dart' show JSComponentType, JSComponentInstance;
import 'package:react/src/react_test_utils/simulate_wrappers.dart' as sw;



// Notes
// ---------------------------------------------------------------------------
// 2.  Only Elements corresponding to DOM components rendered by React
//     should be passed in here.
//     This is dynamic since DOM components previously could be typed as ReactComponents.


/// Returns the [ReactComponentFactoryProxy.type] of a given [componentFactory].
///
/// * For DOM components, this with return the String corresponding to its tagName ('div', 'a', etc.).
/// * For custom composite components React.createClass()-based components, this will return the [ReactClass].
JSComponentType getComponentTypeV2(ReactComponentFactoryProxy componentFactory) => componentFactory.type;

typedef ComponentTestFunction = bool Function(JSComponentInstance component);

JSObject _jsifyEventData(Map? eventData) => jsifyAndAllowInterop(eventData ?? const {});

/// Event simulation interface.
///
/// Provides methods for each type of event that can be handled by a React
/// component.  All methods are used in the same way:
///
///   Simulate.{eventName}(Element node, [Map] eventData)
///
/// This should include all events documented at:
/// https://reactjs.org/docs/events.html
class Simulate {
  static void animationEnd(dynamic node, [Map? eventData]) =>
      sw.Simulate.animationEnd(node, _jsifyEventData(eventData));
  static void animationIteration(dynamic node, [Map? eventData]) =>
      sw.Simulate.animationIteration(node, _jsifyEventData(eventData));
  static void animationStart(dynamic node, [Map? eventData]) =>
      sw.Simulate.animationStart(node, _jsifyEventData(eventData));
  static void blur(dynamic node, [Map? eventData]) => sw.Simulate.blur(node, _jsifyEventData(eventData));
  static void change(dynamic node, [Map? eventData]) => sw.Simulate.change(node, _jsifyEventData(eventData));
  static void click(dynamic node, [Map? eventData]) => sw.Simulate.click(node, _jsifyEventData(eventData));
  static void contextMenu(dynamic node, [Map? eventData]) => sw.Simulate.contextMenu(node, _jsifyEventData(eventData));
  static void copy(dynamic node, [Map? eventData]) => sw.Simulate.copy(node, _jsifyEventData(eventData));
  static void compositionEnd(dynamic node, [Map? eventData]) =>
      sw.Simulate.compositionEnd(node, _jsifyEventData(eventData));
  static void compositionStart(dynamic node, [Map? eventData]) =>
      sw.Simulate.compositionStart(node, _jsifyEventData(eventData));
  static void compositionUpdate(dynamic node, [Map? eventData]) =>
      sw.Simulate.compositionUpdate(node, _jsifyEventData(eventData));
  static void cut(dynamic node, [Map? eventData]) => sw.Simulate.cut(node, _jsifyEventData(eventData));
  static void doubleClick(dynamic node, [Map? eventData]) => sw.Simulate.doubleClick(node, _jsifyEventData(eventData));
  static void drag(dynamic node, [Map? eventData]) => sw.Simulate.drag(node, _jsifyEventData(eventData));
  static void dragEnd(dynamic node, [Map? eventData]) => sw.Simulate.dragEnd(node, _jsifyEventData(eventData));
  static void dragEnter(dynamic node, [Map? eventData]) => sw.Simulate.dragEnter(node, _jsifyEventData(eventData));
  static void dragExit(dynamic node, [Map? eventData]) => sw.Simulate.dragExit(node, _jsifyEventData(eventData));
  static void dragLeave(dynamic node, [Map? eventData]) => sw.Simulate.dragLeave(node, _jsifyEventData(eventData));
  static void dragOver(dynamic node, [Map? eventData]) => sw.Simulate.dragOver(node, _jsifyEventData(eventData));
  static void dragStart(dynamic node, [Map? eventData]) => sw.Simulate.dragStart(node, _jsifyEventData(eventData));
  static void drop(dynamic node, [Map? eventData]) => sw.Simulate.drop(node, _jsifyEventData(eventData));
  static void focus(dynamic node, [Map? eventData]) => sw.Simulate.focus(node, _jsifyEventData(eventData));
  static void gotPointerCapture(dynamic node, [Map? eventData]) =>
      sw.Simulate.gotPointerCapture(node, _jsifyEventData(eventData));
  static void input(dynamic node, [Map? eventData]) => sw.Simulate.input(node, _jsifyEventData(eventData));
  static void keyDown(dynamic node, [Map? eventData]) => sw.Simulate.keyDown(node, _jsifyEventData(eventData));
  static void keyPress(dynamic node, [Map? eventData]) => sw.Simulate.keyPress(node, _jsifyEventData(eventData));
  static void keyUp(dynamic node, [Map? eventData]) => sw.Simulate.keyUp(node, _jsifyEventData(eventData));
  static void lostPointerCapture(dynamic node, [Map? eventData]) =>
      sw.Simulate.lostPointerCapture(node, _jsifyEventData(eventData));
  static void mouseDown(dynamic node, [Map? eventData]) => sw.Simulate.mouseDown(node, _jsifyEventData(eventData));
  static void mouseMove(dynamic node, [Map? eventData]) => sw.Simulate.mouseMove(node, _jsifyEventData(eventData));
  static void mouseOut(dynamic node, [Map? eventData]) => sw.Simulate.mouseOut(node, _jsifyEventData(eventData));
  static void mouseOver(dynamic node, [Map? eventData]) => sw.Simulate.mouseOver(node, _jsifyEventData(eventData));
  static void mouseUp(dynamic node, [Map? eventData]) => sw.Simulate.mouseUp(node, _jsifyEventData(eventData));
  static void pointerCancel(dynamic node, [Map? eventData]) =>
      sw.Simulate.pointerCancel(node, _jsifyEventData(eventData));
  static void pointerDown(dynamic node, [Map? eventData]) => sw.Simulate.pointerDown(node, _jsifyEventData(eventData));
  static void pointerEnter(dynamic node, [Map? eventData]) =>
      sw.Simulate.pointerEnter(node, _jsifyEventData(eventData));
  static void pointerLeave(dynamic node, [Map? eventData]) =>
      sw.Simulate.pointerLeave(node, _jsifyEventData(eventData));
  static void pointerMove(dynamic node, [Map? eventData]) => sw.Simulate.pointerMove(node, _jsifyEventData(eventData));
  static void pointerOut(dynamic node, [Map? eventData]) => sw.Simulate.pointerOut(node, _jsifyEventData(eventData));
  static void pointerOver(dynamic node, [Map? eventData]) => sw.Simulate.pointerOver(node, _jsifyEventData(eventData));
  static void pointerUp(dynamic node, [Map? eventData]) => sw.Simulate.pointerUp(node, _jsifyEventData(eventData));
  static void paste(dynamic node, [Map? eventData]) => sw.Simulate.paste(node, _jsifyEventData(eventData));
  static void scroll(dynamic node, [Map? eventData]) => sw.Simulate.scroll(node, _jsifyEventData(eventData));
  static void submit(dynamic node, [Map? eventData]) => sw.Simulate.submit(node, _jsifyEventData(eventData));
  static void touchCancel(dynamic node, [Map? eventData]) => sw.Simulate.touchCancel(node, _jsifyEventData(eventData));
  static void touchEnd(dynamic node, [Map? eventData]) => sw.Simulate.touchEnd(node, _jsifyEventData(eventData));
  static void touchMove(dynamic node, [Map? eventData]) => sw.Simulate.touchMove(node, _jsifyEventData(eventData));
  static void touchStart(dynamic node, [Map? eventData]) => sw.Simulate.touchStart(node, _jsifyEventData(eventData));
  static void transitionEnd(dynamic node, [Map? eventData]) =>
      sw.Simulate.transitionEnd(node, _jsifyEventData(eventData));
  static void wheel(dynamic node, [Map? eventData]) => sw.Simulate.wheel(node, _jsifyEventData(eventData));
}

/// Traverse all components in tree and accumulate all components where
/// test(component) is true. This is not that useful on its own, but it's
/// used as a primitive for other test utils
///
/// Included in Dart for completeness
List<dynamic> findAllInRenderedTree(dynamic tree, ComponentTestFunction test) => _findAllInRenderedTree(tree, test);

@JS('React.addons.TestUtils.findAllInRenderedTree')
external List<dynamic> _findAllInRenderedTree(JSComponentInstance tree, ComponentTestFunction test);

/// Like scryRenderedDOMComponentsWithClass() but expects there to be one
/// result, and returns that one result, or throws exception if there is
/// any other number of matches besides one.
@JS('React.addons.TestUtils.findRenderedDOMComponentWithClass')
external JSComponentInstance findRenderedDOMComponentWithClass(JSComponentInstance tree, String className);

/// Like scryRenderedDOMComponentsWithTag() but expects there to be one result,
/// and returns that one result, or throws exception if there is any other
/// number of matches besides one.
@JS('React.addons.TestUtils.findRenderedDOMComponentWithTag')
external JSComponentInstance findRenderedDOMComponentWithTag(JSComponentInstance tree, String tag);

@JS('React.addons.TestUtils.findRenderedComponentWithType')
external JSComponentInstance _findRenderedComponentWithType(JSComponentInstance tree, dynamic type);

/// Same as [scryRenderedComponentsWithTypeV2] but expects there to be one result
/// and returns that one result, or throws exception if there is any other
/// number of matches besides one.
JSComponentInstance findRenderedComponentWithTypeV2(JSComponentInstance tree, ReactComponentFactoryProxy componentFactory) {
  return _findRenderedComponentWithType(tree, getComponentTypeV2(componentFactory));
}

@JS('React.addons.TestUtils.isCompositeComponent')
external bool _isCompositeComponent(JSComponentInstance instance);

/// Returns true if element is a composite component.
/// (created with React.createClass()).
bool isCompositeComponent(JSComponentInstance instance) {
  return _isCompositeComponent(instance)
      // Workaround for DOM components being detected as composite: https://github.com/facebook/react/pull/3839
      &&
      instance['tagName'] == null;
}

@JS('React.addons.TestUtils.isCompositeComponentWithType')
external bool _isCompositeComponentWithType(JSComponentInstance instance, dynamic type);

/// Returns `true` if instance is a custom composite component created using `React.createClass()`
/// that is of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
bool isCompositeComponentWithTypeV2(JSComponentInstance instance, ReactComponentFactoryProxy componentFactory) {
  return _isCompositeComponentWithType(instance, getComponentTypeV2(componentFactory));
}

/// Returns true if instance is a DOM component (such as a <div> or <span>).
@JS('React.addons.TestUtils.isDOMComponent')
external bool isDOMComponent(JSComponentInstance instance);

/// Returns true if [object] is a valid React component.
@JS('React.addons.TestUtils.isElement')
external bool isElement(dynamic object);

@JS('React.addons.TestUtils.isElementOfType')
external bool _isElementOfType(dynamic element, dynamic componentClass);

/// Returns `true` if [element] is a [ReactElement]
/// that is of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
bool isElementOfTypeV2(dynamic element, ReactComponentFactoryProxy componentFactory) {
  return _isElementOfType(element, getComponentTypeV2(componentFactory));
}

@JS('React.addons.TestUtils.scryRenderedComponentsWithType')
external List<JSComponentInstance> _scryRenderedComponentsWithType(JSComponentInstance tree, dynamic type);

/// Finds all instances within the provided [tree]
/// that are of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
List<JSComponentInstance> scryRenderedComponentsWithTypeV2(JSComponentInstance tree, ReactComponentFactoryProxy componentFactory) {
  return _scryRenderedComponentsWithType(tree, getComponentTypeV2(componentFactory));
}

@JS('React.addons.TestUtils.scryRenderedDOMComponentsWithClass')

/// Finds all instances of components in the rendered tree that are DOM
/// components with the class name matching className.
external List<dynamic> scryRenderedDOMComponentsWithClass(JSComponentInstance tree, String className);

@JS('React.addons.TestUtils.scryRenderedDOMComponentsWithTag')

/// Finds all instances of components in the rendered tree that are DOM
/// components with the tag name matching tagName.
external List<dynamic> scryRenderedDOMComponentsWithTag(JSComponentInstance tree, String tagName);

/// Render a Component into a detached DOM node in the document.
@JS('React.addons.TestUtils.renderIntoDocument')
external JSComponentInstance renderIntoDocument(ReactElement? instance);

/// Pass a mocked component module to this method to augment it with useful
/// methods that allow it to be used as a dummy React component. Instead of
/// rendering as usual, the component will become a simple <div> (or other tag
/// if mockTagName is provided) containing any provided children.
@JS('React.addons.TestUtils.mockComponent')
external ReactClass mockComponent(ReactClass componentClass, String mockTagName);

/// Returns a ReactShallowRenderer instance
///
/// More info on using shallow rendering: https://reactjs.org/docs/test-renderer.html
@JS('React.addons.TestUtils.createRenderer')
external ReactShallowRenderer createRenderer();

/// ReactShallowRenderer wrapper
///
/// Usage:
/// ```
/// ReactShallowRenderer shallowRenderer = createRenderer();
/// shallowRenderer.render(div({'className': 'active'}));
///
/// ReactElement renderedOutput = shallowRenderer.getRenderOutput();
/// Map props = getProps(renderedOutput);
/// expect(props['className'], 'active');
/// ```
///
/// See react_with_addons.js#ReactShallowRenderer
@JS()
@anonymous
class ReactShallowRenderer {
  /// Get the rendered output. [render] must be called first
  external ReactElement getRenderOutput();
  external void render(ReactElement? element, [context]);
  external void unmount();
}
