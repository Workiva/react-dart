library react_client.component_factory;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:react/react.dart';
import 'package:react/react_client.dart';
import 'package:react/react_client/js_backed_map.dart';
import 'package:react/react_client/react_interop.dart';

import 'package:react/src/js_interop_util.dart';
import 'package:react/src/react_client/factory_util.dart';
import 'package:react/src/react_client/internal_react_interop.dart' show JSComponentType;
import 'package:react/src/react_client/js_react_node.dart';
import 'package:react/src/react_client/private_utils.dart' show DartValueWrapper;

// ignore: deprecated_member_use_from_same_package
export 'package:react/src/react_client/factory_util.dart' show generateJsProps;

/// Prepares [children] to be passed to the ReactJS [React.createElement] and
/// the Dart [Component2].
///
/// Currently only involves converting a top-level non-[List] [Iterable] to
/// a non-growable [List], but this may be updated in the future to support
/// advanced nesting and other kinds of children.
ReactNode listifyChildren(ReactNode children) {
  if (children != null && children.isA<JSObject>() && React.isValidElement(children as JSObject)) {
    // Short-circuit if we're dealing with a ReactElement to avoid the dart2js
    // interceptor lookup involved in Dart type-checking.
    return children;
  } else if (children is Iterable && children is! List) {
    return children.toList(growable: false);
  } else {
    return children;
  }
}

JSReactNode? listifyAndJsifyChildren(ReactNode children) => JSReactNode.toJs(listifyChildren(children));

/// Returns the props for a [ReactElement] or composite [ReactComponent] [instance],
/// shallow-converted to a Dart Map for convenience.
///
/// If `style` is specified in props, then it too is shallow-converted and included
/// in the returned Map.
Map unconvertJsProps(/* ReactElement|ReactComponent */ instance) {
  // Read `props` via `getProperty` rather than a dynamic `instance.props`, which dart2js has to treat as
  // potentially targeting every `props` member in the program, slowing down global type inference.
  final originalProps = JsBackedMap.backedBy((instance as JSObject).getProperty<JsMap>('props'.toJS));

  // Catch if a Dart component has been passed in. Component (version 1) can be identified by having the "internal"
  // prop. Component2, however, does not have that but can be detected by checking whether or not the style prop is a
  // Map. Because non-Dart components will have a JS Object, it can be assumed that if the style prop is a Map then
  // it is a Dart Component.
  // ignore: deprecated_member_use_from_same_package
  if (originalProps['internal'] is ReactDartComponentInternal || originalProps['style'] is Map) {
    throw ArgumentError('A Dart Component cannot be passed into unconvertJsProps.');
  }

  Object? unconvert(Object? key, Object? value) {
    if (value == null) return null;
    // Convert the nested style map so it can be read by Dart code.
    if (key == 'style') {
      return Map<String, dynamic>.from(JsBackedMap.backedBy(value as JsMap));
    }
    if (value.isA<JSExportedDartFunction>()) {
      // Unwrap .toJs'd functions
      return (value as JSExportedDartFunction).toDart;
    }
    return value;
  }

  return {
    for (final MapEntry(:key, :value) in originalProps.entries) key: unconvert(key, value),
  };
}

/// Shared component factory proxy [build] method for components that utilize [JsBackedMap]s.
mixin JsBackedMapComponentFactoryMixin on ReactComponentFactoryProxy {
  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    final children = generateChildren(childrenArgs, shouldAlwaysBeList: true);
    final convertedProps = generateExtendedJsProps(props);
    return React.createElement(type, convertedProps, children);
  }

  static JsMap generateExtendedJsProps(Map props) => generateJsProps(props, wrapWithJsify: false);
}

@Deprecated('Only used with the deprecated Component base class and not Component2,'
    ' which uses ReactDartComponentFactoryProxy2. Will be removed along with Component.')
class ReactDartComponentFactoryProxy<TComponent extends Component> extends ReactComponentFactoryProxy {
  /// The ReactJS class used as the type for all [ReactElement]s built by
  /// this factory.
  final ReactClass reactClass;

  /// The cached Dart default props retrieved from [reactClass] that are passed
  /// into [generateExtendedJsProps] upon [ReactElement] creation.
  final Map defaultProps;

  ReactDartComponentFactoryProxy(this.reactClass) : defaultProps = reactClass.dartDefaultProps!.toDartObject;

  @override
  ReactClass get type => reactClass;

  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    var children = convertArgsToChildren(childrenArgs);
    children = listifyChildren(children);

    return React.createElement(type, generateExtendedJsProps(props, children, defaultProps: defaultProps), JSReactNode.toJs(children));
  }

  /// Returns a JavaScript version of the specified [props], preprocessed for consumption by ReactJS and prepared for
  /// consumption by the `react` library internals.
  static InteropProps generateExtendedJsProps(Map props, ReactNode children, {Map? defaultProps}) {
    if (children == null) {
      children = [];
    } else if (children is! Iterable) {
      children = [children];
    }

    // 1. Merge in defaults (if they were specified)
    // 2. Add specified props and children.
    // 3. Remove "reserved" props that should not be visible to the rendered component.

    // [1]
    final extendedProps = (defaultProps != null ? Map.from(defaultProps) : {})
      // [2]
      ..addAll(props)
      ..['children'] = children
      // [3]
      ..remove('key')
      ..remove('ref');

    final internal = ReactDartComponentInternal(extendedProps);

    final interopProps = InteropProps(internal: internal.toExternalReference);

    // Don't pass a key into InteropProps if one isn't defined, so that the value will
    // be `undefined` in the JS, which is ignored by React, whereas `null` isn't.
    if (props.containsKey('key')) {
      interopProps.key = props['key'];
    }

    if (props.containsKey('ref')) {
      final ref = props['ref'];

      // If the ref is a callback, pass ReactJS a function that will call it
      // with the Dart Component instance, not the ReactComponent instance.
      //
      // Use CallbackRef<Null> to check arity, since parameters could be non-dynamic, and thus
      // would fail the `is CallbackRef<dynamic>` check.
      // See https://github.com/dart-lang/sdk/issues/34593 for more information on arity checks.
      // ignore: prefer_void_to_null
      if (ref is Function(Never)) {
        assert(!isRefArgumentDefinitelyNonNullable(ref), nonNullableCallbackRefArgMessage);
        interopProps.ref = (JSAny? instance) {
          // Call as dynamic to perform dynamic dispatch, since we can't cast to CallbackRef<dynamic>,
          // and since calling with non-null values will fail at runtime due to the CallbackRef<Null> typing.
          if (instance != null && instance.isA<JSObject>() && (instance as ReactComponent).dartComponent != null) {
            return (ref as dynamic)(instance.dartComponent) as JSAny?;
          }

          return (ref as dynamic)(instance) as JSAny?;
        }.toJS;
      } else if (ref is Ref) {
        interopProps.ref = ref.jsRef;
      } else {
        interopProps.ref = ref;
      }
    }

    return interopProps;
  }
}

/// Creates ReactJS [Component2] instances for Dart components.
///
/// > Related: [registerComponent2]
class ReactDartComponentFactoryProxy2<TComponent extends Component2> extends ReactComponentFactoryProxy
    with
        JsBackedMapComponentFactoryMixin
    implements
        // ignore: deprecated_member_use_from_same_package
        ReactDartComponentFactoryProxy {
  /// The ReactJS class used as the type for all [ReactElement]s built by
  /// this factory.
  @override
  final ReactClass reactClass;

  @override
  final Map defaultProps;

  ReactDartComponentFactoryProxy2(this.reactClass)
      // While .defaultProps will be non-null on all Dart components created via registerComponent2,
      // there are some valid usages of ReactDartComponentFactoryProxy2 (such as within over_react's connect)
      // where we're dealing with other components, so we can't assume this is non-null
      : defaultProps = JsBackedMap.fromJs(reactClass.defaultProps ?? JsMap());

  @override
  ReactClass get type => reactClass;

  /// Returns a JavaScript version of the specified [props], preprocessed for consumption by ReactJS and prepared for
  /// consumption by the `react` library internals.
  static JsMap generateExtendedJsProps(Map props) => generateJsProps(props, wrapWithJsify: false);
}

/// Creates ReactJS [ReactElement] instances for `JSContext` components.
///
/// Adds special jsifying and unjsifying of the `value` prop.
class ReactJsContextComponentFactoryProxy extends ReactJsComponentFactoryProxy {
  /// The JS class used by this factory.
  @override
  final ReactClass type;
  final bool isConsumer;
  final bool isProvider;
  @override
  final bool shouldConvertDomProps;

  ReactJsContextComponentFactoryProxy(
    ReactClass jsClass, {
    this.shouldConvertDomProps = true,
    this.isConsumer = false,
    this.isProvider = false,
  })  : type = jsClass,
        super(jsClass, shouldConvertDomProps: shouldConvertDomProps);

  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    var children = generateChildren(childrenArgs);

    if (isConsumer) {
      // TODO this is gross, maybe we have a version of generateChildren that doesn't jsify?
      final contextCallback = children.tryJsUnboxAs<Function>();
      if (contextCallback != null) {
        children = JSReactNode((JSAny? args) {
          return DartValueWrapper.wrapIfNeeded(contextCallback(DartValueWrapper.unwrapIfNeeded(args)));
        }.toJS);
      }
    }

    return React.createElement(type, generateExtendedJsProps(props), children);
  }

  /// Returns a JavaScript version of the specified [props], preprocessed for consumption by ReactJS and prepared for
  /// consumption by the `react` library internals.
  JsMap generateExtendedJsProps(Map props) {
    // The Provider's `value` doesn't need any special handling, since JsBackedMap wraps it (when needed)
    // in a way that consumers can unwrap.
    final propsForJs = JsBackedMap.from(props);

    return propsForJs.jsObject;
  }
}

extension on JSAny? {
  Object? get tryJsUnbox {
    final self = this;
    if (self != null && isA<JSBoxedDartObject>()) {
      return (self as JSBoxedDartObject).toDart;
    }
    return null;
  }
  T? tryJsUnboxAs<T>() {
    final unboxed = tryJsUnbox;
    return unboxed is T ? unboxed : null;
  }
}

/// Creates ReactJS [ReactElement] instances for components defined in the JS.
class ReactJsComponentFactoryProxy extends ReactComponentFactoryProxy {
  /// The JS class used by this factory.
  @override
  final ReactClass type;

  /// Whether to automatically prepare props relating to bound values and event handlers
  /// via [ReactDomComponentFactoryProxy.convertProps] for consumption by React JS DOM components.
  ///
  /// Useful when the JS component forwards DOM props to its rendered DOM components.
  ///
  /// Disable for more custom handling of these props.
  final bool shouldConvertDomProps;

  /// Whether the props.children should always be treated as a list or not.
  /// Default: `false`
  final bool alwaysReturnChildrenAsList;

  final List<String> _additionalRefPropKeys;

  ReactJsComponentFactoryProxy(
    ReactClass jsClass, {
    this.shouldConvertDomProps = true,
    this.alwaysReturnChildrenAsList = false,
    this._additionalRefPropKeys = const [],
  })  : type = jsClass {
    ArgumentError.checkNotNull(jsClass, 'jsClass');
  }

  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    final children = generateChildren(childrenArgs, shouldAlwaysBeList: alwaysReturnChildrenAsList);
    final convertedProps =
        generateJsProps(props, convertCallbackRefValue: false, additionalRefPropKeys: _additionalRefPropKeys);
    return React.createElement(type, convertedProps, children);
  }
}

/// Creates ReactJS [ReactElement] instances for DOM components.
class ReactDomComponentFactoryProxy extends ReactComponentFactoryProxy {
  /// The name of the proxied DOM component.
  ///
  /// E.g. `'div'`, `'a'`, `'h1'`
  final String name;

  ReactDomComponentFactoryProxy(this.name);

  @override
  String get type => name;

  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    final children = generateChildren(childrenArgs);
    final convertedProps = generateJsProps(props, convertCallbackRefValue: false, wrapWithJsify: true);
    return React.createElement(type.toJS, convertedProps, children);
  }

  /// Performs special handling of certain props for consumption by ReactJS DOM components.
  static void convertProps(Map props) {
    convertRefValue(props);
  }
}

class ReactBuiltInComponentFactoryProxy extends ReactComponentFactoryProxy {
  @override
  final JSComponentType type;

  ReactBuiltInComponentFactoryProxy(this.type);

  @override
  ReactElement build(Map props, [List<ReactNode> childrenArgs = const []]) {
    final children = generateChildren(childrenArgs);
    final convertedProps = generateJsProps(props, convertCallbackRefValue: false, wrapWithJsify: false);
    return React.createElement(type, convertedProps, children);
  }
}

/// Creates ReactJS [Function Component] from Dart Function.
class ReactDartFunctionComponentFactoryProxy extends ReactComponentFactoryProxy with JsBackedMapComponentFactoryMixin {
  /// The name of this function.
  final String? displayName;

  /// The React JS component definition of this Function Component.
  final JSFunction<JsFunctionComponent> reactFunction;

  ReactDartFunctionComponentFactoryProxy(DartFunctionComponent dartFunctionComponent, {String? displayName})
      : displayName = displayName,
        reactFunction = _wrapFunctionComponent(dartFunctionComponent,
            displayName: displayName);

  @override
  JSFunction<JsFunctionComponent> get type => reactFunction;
}

/// A wrapper for a Dart component that's been wrapped by a JS component/HOC (e.g., [React.memo], [React.forwardRef]).
class ReactDartWrappedComponentFactoryProxy extends ReactComponentFactoryProxy with JsBackedMapComponentFactoryMixin {
  /// The React JS component definition of this Function Component.
  @override
  final ReactClass type;

  ReactDartWrappedComponentFactoryProxy(this.type);

  ReactDartWrappedComponentFactoryProxy.forwardRef(DartForwardRefFunctionComponent dartFunctionComponent,
      {String? displayName})
      : type = _wrapForwardRefFunctionComponent(dartFunctionComponent,
            displayName: displayName);
}

/// Creates a function component from the given [dartFunctionComponent] that can be used with React.
///
/// [displayName] Sets the component name for debugging purposes.
///
/// In DDC, this will be the [DartFunctionComponent] name, but in dart2js it will be null unless
/// overridden, since using runtimeType can lead to larger dart2js output.
JSFunction<JsFunctionComponent> _wrapFunctionComponent(DartFunctionComponent dartFunctionComponent, {String? displayName}) {
  // dart2js uses null and undefined interchangeably, meaning returning `null` from dart
  // may show up in js as `undefined`, ReactJS doesnt like that and expects a js `null` to be returned,
  // and throws if it gets `undefined`. `jsNull` is an interop variable that holds a JS `null` value
  // to force `null` as the return value if user returns a Dart `null`.
  // See: https://github.com/dart-lang/sdk/issues/27485
  JSAny? jsFunctionComponent(JsMap jsProps, [JsMap? _legacyContext]) =>
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() => JSReactNode.toJs(dartFunctionComponent(JsBackedMap.backedBy(jsProps))));
  final interopFunction = jsFunctionComponent.toJS;
  if (displayName != null) {
    // This is a work-around to display the correct name in the React DevTools and error boundary component stacks.
    defineProperty(interopFunction, 'name', JsPropertyDescriptor(value: displayName.toJS));
  }
  // ignore: invalid_use_of_protected_member
  interopFunction.setProperty('dartComponentVersion'.toJS, ReactDartComponentVersion.component2.toJS);
  return interopFunction;
}

/// Creates a function component from the given [dartFunctionComponent] that can be used with React.
///
/// [displayName] Sets the component name for debugging purposes.
///
/// In DDC, this will be the [DartFunctionComponent] name, but in dart2js it will be null unless
/// overridden, since using runtimeType can lead to larger dart2js output.
ReactClass _wrapForwardRefFunctionComponent(DartForwardRefFunctionComponent dartFunctionComponent,
    {String? displayName}) {
  // dart2js uses null and undefined interchangeably, meaning returning `null` from dart
  // may show up in js as `undefined`, ReactJS doesnt like that and expects a js `null` to be returned,
  // and throws if it gets `undefined`. `jsNull` is an interop variable that holds a JS `null` value
  // to force `null` as the return value if user returns a Dart `null`.
  // See: https://github.com/dart-lang/sdk/issues/27485
  jsFunctionComponent(JsMap props, JSAny? ref) =>
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() => JSReactNode.toJs(dartFunctionComponent(JsBackedMap.backedBy(props), ref)));

  final interopFunction = jsFunctionComponent.toJS;
  if (displayName != null) {
    // This is a work-around to display the correct name in the React DevTools and error boundary component stacks.
    defineProperty(interopFunction, 'name', JsPropertyDescriptor(value: displayName.toJS));
  }
  final jsForwardRefFunction = React.forwardRef(interopFunction);
  // ignore: invalid_use_of_protected_member
  jsForwardRefFunction['dartComponentVersion'] = ReactDartComponentVersion.component2.toJS;
  return jsForwardRefFunction;
}
