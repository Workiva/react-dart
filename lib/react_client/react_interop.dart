/// JS interop classes for main React JS APIs and react-dart internals.
///
/// For use in `react_client.dart` and by advanced react-dart users.
library;

// ignore_for_file: deprecated_member_use_from_same_package

import 'package:react/src/react_client/internal_react_interop.dart';
import 'package:react/src/react_client/js_react_node.dart';
import 'package:react/src/typedefs.dart' show ReactNode;
import 'package:web/web.dart' as web;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:meta/meta.dart';
import 'package:react/hooks.dart';
import 'package:react/react.dart';
import 'package:react/react_client/js_backed_map.dart';
import 'package:react/react_client/component_factory.dart' show ReactDartWrappedComponentFactoryProxy;
import 'package:react/src/react_client/dart2_interop_workaround_bindings.dart';
import 'package:react/src/react_client/private_utils.dart';

typedef ReactJsComponentFactory = ReactElement Function(dynamic props, dynamic children);

// ----------------------------------------------------------------------------
//   Top-level API
// ----------------------------------------------------------------------------

extension type React._(JSObject _) implements JSObject {
  external static String get version;
  external static ReactElement cloneElement(ReactElement element, [JsMap? props, JSAny? children]);
  external static ReactContext createContext([
    JSAny? defaultValue,
    JSFunction<int Function(JSAny? currentValue, JSAny? nextValue)>? calculateChangedBits,
  ]);
  @Deprecated('For internal use only.')
  external static ReactClass createClass(ReactClassConfig reactClassConfig);
  external static ReactElement createElement(JSAny type, JsMap? props, [JSAny? children]);
  external static JsRef createRef();
  external static ReactClass forwardRef(JSFunction<JSAny? Function(JsMap props, JSAny? ref)> wrapperFunction);
  external static ReactClass memo(
    JSAny wrapperFunction, [
    JSFunction<bool Function(JsMap prevProps, JsMap nextProps)>? areEqual,
  ]);
  external static ReactClass lazy(JSFunction<JSPromise Function()> load);

  external static bool isValidElement(JSAny? object);

  external static JSComponentType get StrictMode;
  external static JSComponentType get Suspense;
  external static JSComponentType get Fragment;

  external static JsStateHookResult useState(ExternalDartReference<Object?> initialValue);
  @JS('useState')
  external static JsStateHookResult useStateLazy(JSFunction<ExternalDartReference<Object?> Function()> init);
  external static void useEffect(JSFunction<JSAny? Function()> sideEffect, [JSArray<JSAny?>? dependencies]);
  external static JsReducerHookResult useReducer(JSFunction<JsHookReducer> reducer, ExternalDartReference<Object?> initialState);
  @JS('useReducer')
  external static JsReducerHookResult useReducerLazy(
    JSFunction<JsHookReducer> reducer,
    ExternalDartReference<Object?> initialArg,
    JSFunction<ExternalDartReference<Object?> Function(ExternalDartReference<Object?> initialArg)> init,
  );
  external static JSFunction<T> useCallback<T extends Function>(JSFunction<T> callback, JSArray<JSAny?> dependencies);
  external static JSAny? useContext(ReactContext context);
  external static JsRef useRef([JSAny? initialValue]);
  external static ExternalDartReference<T> useMemo<T>(
    JSFunction<ExternalDartReference<T> Function()> createFunction, [
    JSArray<JSAny?>? dependencies,
  ]);
  external static void useLayoutEffect(JSFunction<JSAny? Function()> sideEffect, [JSArray<JSAny?>? dependencies]);
  external static void useImperativeHandle(JSAny? ref, JSFunction<JSAny? Function()> createHandle, [JSArray<JSAny?>? dependencies]);
  // NOTE: The use of generics on the `useDebugValue` interop will break the hook.
  external static JSAny? useDebugValue(JSAny? value, [JSFunction? format]);
}

/// A reducer function passed to [React.useReducer], which operates on opaque references to Dart values.
typedef JsHookReducer = ExternalDartReference<Object?> Function(
    ExternalDartReference<Object?> state, ExternalDartReference<Object?> action);

/// The `[state, setState]` pair returned by [React.useState].
///
/// The setter accepts either a new state value or an updater function. Since Dart doesn't have type unions,
/// it's exposed as separate members for each, which call the setter (the second item in the pair) directly.
extension type JsStateHookResult._(JSArray<JSAny?> _) implements JSArray<JSAny?> {
  @JS('0')
  external ExternalDartReference<Object?> get state;

  @JS('1')
  external void setState(ExternalDartReference<Object?> value);

  @JS('1')
  external void setStateWithUpdater(
      JSFunction<ExternalDartReference<Object?> Function(ExternalDartReference<Object?> oldValue)> updater);
}

/// The `[state, dispatch]` pair returned by [React.useReducer].
extension type JsReducerHookResult._(JSArray<JSAny?> _) implements JSArray<JSAny?> {
  @JS('0')
  external ExternalDartReference<Object?> get state;

  /// Calls the dispatch function (the second item in the pair) with [action].
  @JS('1')
  external void dispatch(ExternalDartReference<Object?> action);
}

/// Creates a [Ref] object that can be attached to a [ReactElement] via the ref prop.
///
/// __Example__:
///
///     class FooComponent extends react.Component2 {
///       final Ref<BarComponent> barRef = createRef();
///       final Ref<InputElement> inputRef = createRef();
///
///       render() => react.div({}, [
///         Bar({'ref': barRef}),
///         react.input({'ref': inputRef}),
///       ]);
///     }
///
/// Learn more: <https://reactjs.org/docs/refs-and-the-dom.html#creating-refs>.
// This return type must always be nullable since the ref is always initially empty,
// and in most usages represents a component ref object which could be null.
// useRef2 on the other hand, can be made non-nullable.
Ref<T?> createRef<T>() => Ref<T?>.fromJs(React.createRef());

/// When this is provided as the ref prop, a reference to the rendered component
/// will be available via [current].
///
/// See [createRef] for usage examples and more info.
@sealed
class Ref<T> {
  /// A JavaScript ref object returned by [React.createRef].
  final JsRef jsRef;

  Ref.fromJs(this.jsRef);

  /// A reference to the latest instance of the rendered component.
  ///
  /// See [createRef] for usage examples and more info.
  T get current {
    final jsCurrent = jsRef.current;

    // Note: this ReactComponent check will pass for many types of JS objects,
    // so don't assume for sure that it's a ReactComponent
    if (jsCurrent != null && !jsCurrent.isA<web.Element>() && jsCurrent.isA<JSObject>()) {
      final dartCurrent = (jsCurrent as ReactComponent).dartComponent;

      if (dartCurrent != null) {
        return dartCurrent as T;
      }
    }
    return DartValueWrapper.unwrapIfNeeded(jsCurrent) as T;
  }

  /// Sets the value of [current].
  ///
  /// See: <https://reactjs.org/docs/hooks-faq.html#is-there-something-like-instance-variables>.
  set current(T value) {
    if (value is Component) {
      jsRef.current = value.jsThis;
    } else {
      jsRef.current = DartValueWrapper.wrapIfNeeded(value);
    }
  }
}

/// A JS ref object returned by [React.createRef].
///
/// Dart factories will automatically unwrap [Ref] objects to this JS representation,
/// so using this class directly shouldn't be necessary.
extension type JsRef._(JSObject _) implements JSObject {
  external JSAny? get current;
  external set current(JSAny? value);
}

/// Automatically passes a [Ref] through a component to one of its children.
///
/// __Example 1:__ Forwarding refs to DOM components
///
/// _[Analogous JS Demo](https://reactjs.org/docs/forwarding-refs.html#forwarding-refs-to-dom-components)_
///
/// ```dart
/// import 'dart:html';
/// import 'package:react/react.dart' as react;
///
/// // ---------- Component Definition ----------
/// final FancyButton = react.forwardRef2((props, ref) {
///   return react.button({'ref': ref, 'className': 'FancyButton'}, 'Click me!');
/// }, displayName: 'FancyButton');
///
/// // ---------- Component Consumption ----------
/// void main() {
///   final ref = createRef<Element>();
///
///   react_dom.render(FancyButton({'ref': ref}));
///
///   // You can now get a ref directly to the DOM button:
///   final buttonNode = ref.current;
/// }
/// ```
///
/// __Example 2:__ Forwarding refs in higher-order components
///
/// _[Analogous JS Demo](https://reactjs.org/docs/forwarding-refs.html#forwarding-refs-in-higher-order-components)_
///
/// ```dart
/// import 'dart:html';
/// import 'package:react/react.dart' as react;
/// import 'package:react/react_client.dart' show setClientConfiguration, ReactJsComponentFactoryProxy;
/// import 'package:react/react_dom.dart' as react_dom;
///
/// // ---------- Component Definitions ----------
///
/// final FancyButton = react.forwardRef2((props, ref) {
///   return react.button({'ref': ref, 'className': 'FancyButton'}, 'Click me!');
/// }, displayName: 'FancyButton');
///
/// class _LogProps extends react.Component2 {
///   @override
///   void componentDidUpdate(Map prevProps, _, [__]) {
///     print('old props: $prevProps');
///     print('new props: ${this.props}');
///   }
///
///   @override
///   render() {
///     final propsToForward = {...props}..remove('forwardedRef');
///
///     // Assign the custom prop `forwardedRef` as a ref on the component passed in via `props.component`
///     return props['component']({...propsToForward, 'ref': props['forwardedRef']}, props['children']);
///   }
/// }
/// final _logPropsHoc = react.registerComponent2(() => _LogProps());
///
/// final LogProps = react.forwardRef2((props, ref) {
///   // Note the second param "ref" provided by react.forwardRef2.
///   // We can pass it along to LogProps as a regular prop, e.g. "forwardedRef"
///   // And it can then be attached to the Component.
///   return _logPropsHoc({...props, 'forwardedRef': ref});
///   // Optional: Make the displayName more useful for the React dev tools.
///   // See: https://reactjs.org/docs/forwarding-refs.html#displaying-a-custom-name-in-devtools
/// }, displayName: 'LogProps(${_logPropsHoc.type.displayName})');
///
/// // ---------- Component Consumption ----------
/// void main() {
///   setClientConfiguration();
///   final ref = react.createRef<Element>();
///
///   react_dom.render(LogProps({'component': FancyButton, 'ref': ref}),
///       querySelector('#idOfSomeNodeInTheDom'));
///
///   // You can still get a ref directly to the DOM button:
///   final buttonNode = ref.current;
/// }
/// ```
/// See: <https://reactjs.org/docs/forwarding-refs.html>.
ReactComponentFactoryProxy forwardRef2(
  DartForwardRefFunctionComponent wrapperFunction, {
  String? displayName,
}) =>
    ReactDartWrappedComponentFactoryProxy.forwardRef(wrapperFunction, displayName: displayName);

/// A [higher order component](https://reactjs.org/docs/higher-order-components.html) for function components
/// that behaves similar to the way [`React.PureComponent`](https://reactjs.org/docs/react-api.html#reactpurecomponent)
/// does for class-based components.
///
/// If your function component renders the same result given the same props, you can wrap it in a call to
/// `memo` for a performance boost in some cases by memoizing the result. This means that React will skip
/// rendering the component, and reuse the last rendered result.
///
/// ```dart
/// import 'package:react/react.dart' as react;
///
/// final MyComponent = react.memo2(react.registerFunctionComponent((props) {
///   /* render using props */
/// }));
/// ```
///
/// `memo2` only affects props changes. If your function component wrapped in `memo2` has a
/// [useState] or [useContext] Hook in its implementation, it will still rerender when `state` or `context` change.
///
/// By default it will only shallowly compare complex objects in the props map.
/// If you want control over the comparison, you can also provide a custom comparison
/// function to the [areEqual] argument as shown in the example below.
///
/// ```dart
/// import 'package:react/react.dart' as react;
///
/// final MyComponent = react.memo2(react.registerFunctionComponent((props) {
///   // render using props
/// }), areEqual: (prevProps, nextProps) {
///   // Do some custom comparison logic to return a bool based on prevProps / nextProps
/// });
/// ```
///
/// > __This method only exists as a performance optimization.__
/// >
/// > Do not rely on it to “prevent” a render, as this can lead to bugs.
///
/// See: <https://reactjs.org/docs/react-api.html#reactmemo>.
ReactComponentFactoryProxy memo2(ReactComponentFactoryProxy factory,
    {bool Function(Map prevProps, Map nextProps)? areEqual}) {
  final _areEqual = areEqual == null
      ? null
      : ((JsMap prevProps, JsMap nextProps) {
          final dartPrevProps = JsBackedMap.backedBy(prevProps);
          final dartNextProps = JsBackedMap.backedBy(nextProps);
          return areEqual(dartPrevProps, dartNextProps);
        }).toJS;
  final hoc = React.memo(factory.type, _areEqual);
  hoc['dartComponentVersion'] = ReactDartComponentVersion.component2.toJS;

  return ReactDartWrappedComponentFactoryProxy(hoc);
}

abstract class ReactDom {
  static web.Element? findDOMNode(JSAny? object) => ReactDOM.findDOMNode(object);
  static dynamic render(ReactNode component, web.Element element) => ReactDOM.render(JSReactNode.toJs(component), element);
  static bool unmountComponentAtNode(web.Element element) => ReactDOM.unmountComponentAtNode(element);

  /// Returns a a portal that renders [children] into a [container].
  ///
  /// Portals provide a first-class way to render children into a DOM node that exists outside the DOM hierarchy of the parent component.
  ///
  /// [children] can be any renderable React child, such as a [ReactElement], [String], or fragment.
  ///
  /// See: <https://reactjs.org/docs/portals.html>
  static ReactPortal createPortal(ReactNode children, web.Element container) => ReactDOM.createPortal(JSReactNode.toJs(children), container);
}

@JS('ReactDOMServer')
extension type ReactDomServer._(JSObject _) implements JSObject {
  external static String renderToString(ReactElement component);
  external static String renderToStaticMarkup(ReactElement component);
}

/// Runtime type checking for React props and similar objects.
///
/// See: <https://reactjs.org/docs/typechecking-with-proptypes.html>
/// See: <https://www.npmjs.com/package/prop-types>
@JS('React.PropTypes')
extension type PropTypes._(JSObject _) implements JSObject {
  /// PropTypes.checkPropTypes(...) only console.error(...)s a given message once.
  /// To reset the cache while testing call PropTypes.resetWarningCache()
  ///
  /// See: <https://www.npmjs.com/package/prop-types#proptypesresetwarningcache>
  external static JSAny? resetWarningCache();
}

// ----------------------------------------------------------------------------
//   Types and data structures
// ----------------------------------------------------------------------------

/// A React class specification returned by `React.createClass`.
///
/// To be used as the value of [ReactElement.type], which is set upon initialization
/// by a component factory or by [React.createElement].
///
/// See: <https://reactjs.org/docs/react-api.html#components>
extension type ReactClass._(JSObject _) implements JSObject {
  /// The cached, unmodifiable copy of [Component2.defaultProps] computed in
  /// [registerComponent2].
  ///
  /// For use in `ReactDartComponentFactoryProxy2` when creating new [ReactElement]s,
  /// or for external use involving inspection of Dart prop defaults.
  external JsMap? get defaultProps;
  external set defaultProps(JsMap? value);

  /// The `displayName` string is used in debugging messages.
  ///
  /// See: <https://reactjs.org/docs/react-component.html#displayname>
  external String? get displayName;
  external set displayName(String? value);

  /// The cached, unmodifiable copy of [Component.getDefaultProps] computed in
  /// [registerComponent].
  ///
  /// For use in `ReactDartComponentFactoryProxy` when creating new [ReactElement]s,
  /// or for external use involving inspection of Dart prop defaults.
  @Deprecated('Only used with the deprecated Component base class and not Component2.')
  Map? get dartDefaultProps => _dartDefaultProps?.toDartObject;
  set dartDefaultProps(Map? value) => _dartDefaultProps = value?.toExternalReference;

  @JS('dartDefaultProps')
  external ExternalDartReference<Map>? _dartDefaultProps;

  /// A string to distinguish between different Dart component implementations / base classes.
  ///
  /// See [ReactDartComponentVersion] for values.
  ///
  /// __For internal use only.__
  @protected
  external String? get dartComponentVersion;
  @protected
  external set dartComponentVersion(String? value);
}

/// Constants for use with [ReactClass.dartComponentVersion] to distinguish
/// different versions of Dart component implementations / base classes.
///
/// __For internal use only.__
@protected
@sealed
abstract class ReactDartComponentVersion {
  /// A [Component]-based component.
  @protected
  static const String component = '1';

  /// A [Component2]-based component.
  @protected
  static const String component2 = '2';

  /// Returns [ReactClass.dartComponentVersion] if [type] is the [ReactClass] for a Dart component
  /// (a react-dart [ReactElement] or [ReactComponent]), and null otherwise.
  @protected
  static String? fromType(JSAny? type) {
    // Handles both ReactClass and JS functions
    if (type != null && type.isA<JSObject>()) {
      return (type as JSObject).getProperty<JSString?>('dartComponentVersion'.toJS)?.toDart;
    }

    return null;
  }

  /// Returns [ReactClass.dartComponentVersion] if [instance] is a Dart component
  /// (react-dart [ReactElement] or [ReactComponent]), and null for other types of components.
  @protected
  static String? fromInstance(JSObject? instance) {
    if (instance == null) return null;
    if (instance.isA<web.Element>()) return null;

    // We need `type` if it's a ReactElement, or `constructor` if it's a `ReactComponent`.
    final type = instance['type'] ?? instance['constructor'];
    // ignore: invalid_use_of_protected_member
    return ReactDartComponentVersion.fromType(type);
  }
}

/// A JS interop class used as an argument to [React.createClass].
///
/// See: <https://reactjs.org/docs/react-api.html#components>.
///
/// > __DEPRECATED.__
/// >
/// > Will be removed alongside [React.createClass].
@Deprecated('For internal use only.')
extension type ReactClassConfig._(JSObject _) implements JSObject {
  external factory ReactClassConfig({
    String? displayName,
    JSArray? mixins,
    JSFunction? componentWillMount,
    JSFunction? componentDidMount,
    JSFunction? componentWillReceiveProps,
    JSFunction? shouldComponentUpdate,
    JSFunction? componentWillUpdate,
    JSFunction? componentDidUpdate,
    JSFunction? componentWillUnmount,
    JSFunction? getChildContext,
    ExternalDartReference<Map<String, dynamic>>? childContextTypes,
    JSFunction? getDefaultProps,
    JSFunction? getInitialState,
    JSFunction? render,
  });

  /// The `displayName` string is used in debugging messages.
  ///
  /// See: <https://reactjs.org/docs/react-component.html#displayname>
  external String get displayName;
  external set displayName(String value);
}

/// A virtual DOM element representing an instance of a DOM element,
/// React component, or fragment.
///
/// React elements are the building blocks of React applications.
/// One might confuse elements with a more widely known concept of "components".
/// An element describes what you want to see on the screen. React elements are immutable.
///
/// Typically, elements are not used directly, but get returned from components.
///
/// These can be created directly by [React.createElement], or by invoking
/// React element DOM/component factories.
///
///     react.h1({}, 'Content here');
///     MaterialButton({}, 'Click me');
///
/// See <https://reactjs.org/docs/glossary.html#elements>
/// and <https://reactjs.org/docs/glossary.html#components>.
extension type ReactElement._(JSObject _) implements JSObject {
  /// The type of this element.
  ///
  /// For DOM components, this will be a [String] tagName (e.g., `'div'`, `'a'`).
  ///
  /// For composite components (react-dart or pure JS), this will be a [ReactClass].
  external JSAny get type;

  /// The props this element was created with.
  external InteropProps get props;

  /// This element's `key`, which is used to uniquely identify it among its siblings.
  ///
  /// Not needed when children are passed variadically
  /// (as arguments to a factory, as opposed to items within a list/iterable).
  ///
  /// See: <https://reactjs.org/docs/reconciliation.html#keys>.
  external String? get key;

  /// This element's `ref`, which can be used to access the associated
  /// [Component]/[ReactComponent]/[web.Element] after it has been rendered.
  ///
  /// See: <https://reactjs.org/docs/refs-and-the-dom.html>.
  external JSAny? get ref;
}

/// A virtual DOM node representing a React Portal, returned by [ReactDom.createPortal].
///
/// Portals provide a first-class way to render children into a DOM node that exists outside the DOM hierarchy of the parent component.
///
/// Children can be any renderable React child, such as an element, string, or fragment.
///
/// While closely related, portals are not [ReactElement]s.
///
/// See: <https://reactjs.org/docs/portals.html>
extension type ReactPortal._(JSObject _) implements JSObject {
  external JSReactNode? get children;
  external JSAny? get containerInfo;
}

/// The JavaScript component instance, which backs each react-dart [Component].
///
/// See: <https://reactjs.org/docs/glossary.html#react-components>
extension type ReactComponent._(JSObject _) implements JSObject {
  /// The Dart component instance backing this JS component, if it's a react-dart class component.
  Component? get dartComponent => _dartComponent?.toDartObject;

  // Stored by the JS component class as an opaque reference; see `ReactDartInteropStatics`.
  @JS('dartComponent')
  external ExternalDartReference<Component>? get _dartComponent;
  // TODO how to make this JsMap without breaking stuff?
  external InteropProps get props;
  external JSAny? get context;
  external JsMap? get state;
  external set state(JsMap? value);
  external JSAny? get refs;
  external void setState(JSAny? state, [JSFunction? callback]);
  external void forceUpdate([JSFunction? callback]);
}

// ----------------------------------------------------------------------------
//   Interop internals
// ----------------------------------------------------------------------------

/// A JavaScript interop class representing the return value of `createContext`.
///
/// Used for accessing Dart [Context.Provider] & [Context.Consumer] components.
///
/// __For internal/advanced use only.__
extension type ReactContext._(JSObject _) implements JSObject {
  external ReactClass get Provider;
  external ReactClass get Consumer;
}

/// A JavaScript interop class representing a React JS `props` object.
///
/// Used for storing/accessing [ReactDartComponentInternal] objects in
/// react-dart [ReactElement]s and [ReactComponent]s, as well as for preparing
/// reserved props (`key` and `ref`) for consumption by ReactJS.
///
/// __For internal/advanced use only.__
extension type InteropProps._(JsMap _) implements JsMap {
  /// The Dart props for components using [Component], but not [Component2],
  /// which stores props as properties on this object.
  @Deprecated('Only used with the deprecated Component base class and not Component2,'
      ' which stores props as properties on this object.')
  ReactDartComponentInternal get internal => _internal.toDartObject;

  @JS('internal')
  external ExternalDartReference<ReactDartComponentInternal> get _internal;

  external JSAny? get key;
  external JSAny? get ref;

  external set key(JSAny? value);
  external set ref(JSAny? value);

  @Deprecated('For internal use only. Only used with the deprecated Component base class and not Component2.')
  external factory InteropProps({
    ExternalDartReference<ReactDartComponentInternal>? internal,
    String? key,
    JSAny? ref,
  });
}

/// __Deprecated.__
///
/// This has been deprecated along with `Component` since its
/// replacement - `Component2` utilizes JS Maps for props,
/// making `InteropProps` obsolete.
///
/// Will be removed alongside `Component` in a future major release.
///
/// > Internal react-dart information used to proxy React JS lifecycle to Dart
/// > [Component] instances.
/// >
/// > __For internal/advanced use only.__
@Deprecated('Only used with the deprecated Component base class and not Component2.')
class ReactDartComponentInternal {
  ReactDartComponentInternal(this.props);

  /// For a `ReactElement`, this is the initial props with defaults merged.
  ///
  /// For a `ReactComponent`, this is the props the component was last rendered with,
  /// and is used within props-related lifecycle internals.
  final Map props;
}

/// A JS variable that can be used with Dart interop in order to force returning a JavaScript `null`.
/// Use this if dart2js is possibly converting Dart `null` into `undefined`.
@JS('_jsNull')
// ignore: prefer_void_to_null
external Null get jsNull;

/// A JS variable that can be used with Dart interop in order to force returning a JavaScript `undefined`.
/// Use this if dart2js is possibly converting Dart `undefined` into `null`.
// This annotation is necessaery for some reason
@JS('jsUndefined')
// ignore: prefer_void_to_null
external Null get jsUndefined;

/// Throws the error passed to it from Javascript.
/// This allows us to catch the error in dart which re-dartifies the js errors/exceptions.
// This wrapper avoids not being able to type external methods as Never.
Never throwErrorFromJS(JSAny? error) => _throwErrorFromJS(error) as Never; // ignore: cast_nullable_to_non_nullable

@JS('_throwErrorFromJS')
external void _throwErrorFromJS(JSAny? error);

@JS('React.__isDevelopment')
external bool get _inReactDevMode;

/// Whether the "dev" build of react.js is being used.
///
/// Useful for creating conditional logic based on whether your application is being served in a production environment.
///
///     if (inReactDevMode) {
///       print('Debug info that only developers should see.');
///     }
///
/// > This value will be `true` if your HTML page includes `react.js` or `react_with_addons.js`,
///   and `false` if your HTML page includes `react_prod.js` or `react_with_react_dom_prod.js`.
bool get inReactDevMode => _inReactDevMode;

/// Information on an error caught by `componentDidCatch`.
extension type ReactErrorInfo._(JSObject _) implements JSObject {
  /// The component stack trace associated with this error.
  ///
  /// See: https://reactjs.org/docs/error-boundaries.html#component-stack-traces
  external String get componentStack;
  external set componentStack(String value);

  /// The dart stack trace associated with this error.
  StackTrace get dartStackTrace => _dartStackTrace.toDartObject;
  set dartStackTrace(StackTrace value) => _dartStackTrace = value.toExternalReference;

  @JS('dartStackTrace')
  external ExternalDartReference<StackTrace> _dartStackTrace;
}
