// Copyright (c) 2016, the Clean project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:react/react_client.dart';
import 'package:react/react_client/js_interop_helpers.dart';
import 'package:react/react_client/react_interop.dart';
import 'package:react/src/react_client/internal_react_interop.dart' show JSComponentType, JSComponentInstance;
import 'package:react/src/react_test_utils/simulate_wrappers.dart' as sw;



// Notes
// ---------------------------------------------------------------------------
//
// 1.  This is of type `dynamic` out of necessity instead of JSComponentType, to preserve public API compatibility.
//
// 2.  Only Elements corresponding to DOM components rendered by React
//     should be passed in here.
//     This is dynamic since DOM components previously could be typed as ReactComponents.


/// Returns the [ReactComponentFactoryProxy.type] of a given [componentFactory].
///
/// * For DOM components, this with return the String corresponding to its tagName ('div', 'a', etc.).
/// * For custom composite components React.createClass()-based components, this will return the [ReactClass].
JSComponentType getComponentTypeV2(ReactComponentFactoryProxy componentFactory) => componentFactory.type;

typedef ComponentTestFunction = bool Function(dynamic /* [1] */ component);
typedef _JSComponentTestFunction = JSFunction<bool Function(JSAny? component)>;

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
  static void animationEnd(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.animationEnd(node, _jsifyEventData(eventData));
  static void animationIteration(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.animationIteration(node, _jsifyEventData(eventData));
  static void animationStart(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.animationStart(node, _jsifyEventData(eventData));
  static void blur(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.blur(node, _jsifyEventData(eventData));
  static void change(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.change(node, _jsifyEventData(eventData));
  static void click(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.click(node, _jsifyEventData(eventData));
  static void contextMenu(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.contextMenu(node, _jsifyEventData(eventData));
  static void copy(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.copy(node, _jsifyEventData(eventData));
  static void compositionEnd(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.compositionEnd(node, _jsifyEventData(eventData));
  static void compositionStart(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.compositionStart(node, _jsifyEventData(eventData));
  static void compositionUpdate(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.compositionUpdate(node, _jsifyEventData(eventData));
  static void cut(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.cut(node, _jsifyEventData(eventData));
  static void doubleClick(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.doubleClick(node, _jsifyEventData(eventData));
  static void drag(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.drag(node, _jsifyEventData(eventData));
  static void dragEnd(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragEnd(node, _jsifyEventData(eventData));
  static void dragEnter(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragEnter(node, _jsifyEventData(eventData));
  static void dragExit(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragExit(node, _jsifyEventData(eventData));
  static void dragLeave(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragLeave(node, _jsifyEventData(eventData));
  static void dragOver(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragOver(node, _jsifyEventData(eventData));
  static void dragStart(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.dragStart(node, _jsifyEventData(eventData));
  static void drop(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.drop(node, _jsifyEventData(eventData));
  static void focus(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.focus(node, _jsifyEventData(eventData));
  static void gotPointerCapture(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.gotPointerCapture(node, _jsifyEventData(eventData));
  static void input(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.input(node, _jsifyEventData(eventData));
  static void keyDown(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.keyDown(node, _jsifyEventData(eventData));
  static void keyPress(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.keyPress(node, _jsifyEventData(eventData));
  static void keyUp(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.keyUp(node, _jsifyEventData(eventData));
  static void lostPointerCapture(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.lostPointerCapture(node, _jsifyEventData(eventData));
  static void mouseDown(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.mouseDown(node, _jsifyEventData(eventData));
  static void mouseMove(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.mouseMove(node, _jsifyEventData(eventData));
  static void mouseOut(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.mouseOut(node, _jsifyEventData(eventData));
  static void mouseOver(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.mouseOver(node, _jsifyEventData(eventData));
  static void mouseUp(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.mouseUp(node, _jsifyEventData(eventData));
  static void pointerCancel(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.pointerCancel(node, _jsifyEventData(eventData));
  static void pointerDown(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.pointerDown(node, _jsifyEventData(eventData));
  static void pointerEnter(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.pointerEnter(node, _jsifyEventData(eventData));
  static void pointerLeave(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.pointerLeave(node, _jsifyEventData(eventData));
  static void pointerMove(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.pointerMove(node, _jsifyEventData(eventData));
  static void pointerOut(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.pointerOut(node, _jsifyEventData(eventData));
  static void pointerOver(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.pointerOver(node, _jsifyEventData(eventData));
  static void pointerUp(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.pointerUp(node, _jsifyEventData(eventData));
  static void paste(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.paste(node, _jsifyEventData(eventData));
  static void scroll(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.scroll(node, _jsifyEventData(eventData));
  static void submit(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.submit(node, _jsifyEventData(eventData));
  static void touchCancel(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.touchCancel(node, _jsifyEventData(eventData));
  static void touchEnd(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.touchEnd(node, _jsifyEventData(eventData));
  static void touchMove(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.touchMove(node, _jsifyEventData(eventData));
  static void touchStart(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.touchStart(node, _jsifyEventData(eventData));
  static void transitionEnd(dynamic /* [1] */ node, [Map? eventData]) =>
      sw.Simulate.transitionEnd(node, _jsifyEventData(eventData));
  static void wheel(dynamic /* [1] */ node, [Map? eventData]) => sw.Simulate.wheel(node, _jsifyEventData(eventData));
}

/// Traverse all components in tree and accumulate all components where
/// test(component) is true. This is not that useful on its own, but it's
/// used as a primitive for other test utils
///
/// Included in Dart for completeness
List<dynamic> findAllInRenderedTree(dynamic /* [1] */ tree, ComponentTestFunction test) {
  bool dartTest(JSAny? component) => test(component);
  return _findAllInRenderedTree(tree, dartTest.toJS).toDart;
}

@JS('React.addons.TestUtils.findAllInRenderedTree')
external JSArray<JSAny?> _findAllInRenderedTree(JSComponentInstance tree, _JSComponentTestFunction test);

/// Like scryRenderedDOMComponentsWithClass() but expects there to be one
/// result, and returns that one result, or throws exception if there is
/// any other number of matches besides one.
dynamic /* [1] */ findRenderedDOMComponentWithClass(dynamic /* [1] */ tree, String className) =>
    _findRenderedDOMComponentWithClass(tree, className);

@JS('React.addons.TestUtils.findRenderedDOMComponentWithClass')
external JSComponentInstance _findRenderedDOMComponentWithClass(JSComponentInstance tree, String className);

/// Like scryRenderedDOMComponentsWithTag() but expects there to be one result,
/// and returns that one result, or throws exception if there is any other
/// number of matches besides one.
dynamic /* [1] */ findRenderedDOMComponentWithTag(dynamic /* [1] */ tree, String tag) =>
    _findRenderedDOMComponentWithTag(tree, tag);

@JS('React.addons.TestUtils.findRenderedDOMComponentWithTag')
external JSComponentInstance _findRenderedDOMComponentWithTag(JSComponentInstance tree, String tag);

@JS('React.addons.TestUtils.findRenderedComponentWithType')
external JSComponentInstance _findRenderedComponentWithType(JSComponentInstance tree, JSComponentType type);

/// Same as [scryRenderedComponentsWithTypeV2] but expects there to be one result
/// and returns that one result, or throws exception if there is any other
/// number of matches besides one.
dynamic /* [1] */ findRenderedComponentWithTypeV2(dynamic /* [1] */ tree, ReactComponentFactoryProxy componentFactory) {
  return _findRenderedComponentWithType(tree, getComponentTypeV2(componentFactory));
}

@JS('React.addons.TestUtils.isCompositeComponent')
external bool _isCompositeComponent(JSComponentInstance instance);

/// Returns true if element is a composite component.
/// (created with React.createClass()).
bool isCompositeComponent(dynamic /* [1] */ instance) {
  return _isCompositeComponent(instance)
      // Workaround for DOM components being detected as composite: https://github.com/facebook/react/pull/3839
      &&
      (instance as JSComponentInstance)['tagName'] == null;
}

@JS('React.addons.TestUtils.isCompositeComponentWithType')
external bool _isCompositeComponentWithType(JSComponentInstance instance, JSComponentType type);

/// Returns `true` if instance is a custom composite component created using `React.createClass()`
/// that is of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
bool isCompositeComponentWithTypeV2(dynamic /* [1] */ instance, ReactComponentFactoryProxy componentFactory) {
  return _isCompositeComponentWithType(instance, getComponentTypeV2(componentFactory));
}

/// Returns true if instance is a DOM component (such as a <div> or <span>).
bool isDOMComponent(dynamic /* [1] */ instance) => _isDOMComponent(instance);

@JS('React.addons.TestUtils.isDOMComponent')
external bool _isDOMComponent(JSComponentInstance instance);

/// Returns true if [object] is a valid React component.
bool isElement(dynamic object) => _isElement(object);

@JS('React.addons.TestUtils.isElement')
external bool _isElement(JSAny? object);

@JS('React.addons.TestUtils.isElementOfType')
external bool _isElementOfType(JSAny? element, JSComponentType componentClass);

/// Returns `true` if [element] is a [ReactElement]
/// that is of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
bool isElementOfTypeV2(dynamic element, ReactComponentFactoryProxy componentFactory) {
  return _isElementOfType(element, getComponentTypeV2(componentFactory));
}

@JS('React.addons.TestUtils.scryRenderedComponentsWithType')
external JSArray<JSComponentInstance> _scryRenderedComponentsWithType(JSComponentInstance tree, JSComponentType type);

/// Finds all instances within the provided [tree]
/// that are of the [ReactComponentFactoryProxy.type] of the provided [componentFactory].
List<dynamic> /* [1] */ scryRenderedComponentsWithTypeV2(dynamic /* [1] */ tree, ReactComponentFactoryProxy componentFactory) {
  return _scryRenderedComponentsWithType(tree, getComponentTypeV2(componentFactory)).toDart;
}

/// Finds all instances of components in the rendered tree that are DOM
/// components with the class name matching className.
List<dynamic> scryRenderedDOMComponentsWithClass(dynamic /* [1] */ tree, String className) =>
    _scryRenderedDOMComponentsWithClass(tree, className).toDart;

@JS('React.addons.TestUtils.scryRenderedDOMComponentsWithClass')
external JSArray<JSAny?> _scryRenderedDOMComponentsWithClass(JSComponentInstance tree, String className);

/// Finds all instances of components in the rendered tree that are DOM
/// components with the tag name matching tagName.
List<dynamic> scryRenderedDOMComponentsWithTag(dynamic /* [1] */ tree, String tagName) =>
    _scryRenderedDOMComponentsWithTag(tree, tagName).toDart;

@JS('React.addons.TestUtils.scryRenderedDOMComponentsWithTag')
external JSArray<JSAny?> _scryRenderedDOMComponentsWithTag(JSComponentInstance tree, String tagName);

/// Render a Component into a detached DOM node in the document.
dynamic /* [1] */ renderIntoDocument(ReactElement? instance) => _renderIntoDocument(instance);

@JS('React.addons.TestUtils.renderIntoDocument')
external JSComponentInstance _renderIntoDocument(ReactElement? instance);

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
extension type ReactShallowRenderer._(JSObject _) {
  /// Get the rendered output. [render] must be called first
  external ReactElement getRenderOutput();
  external void render(ReactElement? element, [JSAny? context]);
  external void unmount();
}
