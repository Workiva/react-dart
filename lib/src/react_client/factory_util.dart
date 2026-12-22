import 'dart:js_interop';

import 'package:react/react_client/component_factory.dart';
import 'package:react/react_client/js_backed_map.dart';
import 'package:react/react_client/js_interop_helpers.dart';
import 'package:react/react_client/react_interop.dart';
import 'package:react/src/react_client/internal_react_interop.dart';
import 'package:react/src/react_client/js_react_node.dart';
import 'package:react/src/react_client/private_utils.dart';
import 'package:react/src/typedefs.dart';

/// Converts a list of variadic children arguments to children that should be passed to ReactJS.
///
/// Returns:
///
/// - `null` if there are no args
/// - the single child if only one was specified
/// - otherwise, the same list of args, will all top-level children validated
ReactNode convertArgsToChildren(List childrenArgs) {
  if (childrenArgs.isEmpty) {
    return null;
  } else if (childrenArgs.length == 1) {
    return childrenArgs.single;
  } else {
    markChildrenValidated(childrenArgs);
    return childrenArgs;
  }
}

void convertRefValue(Map args) {
  final ref = args['ref'];
  if (ref is Ref) {
    args['ref'] = ref.jsRef;
  }
}

void convertRefValue2(
  Map<dynamic, Object?> args, {
  bool convertCallbackRefValue = true,
  List<String> additionalRefPropKeys = const [],
}) {
  final refKeys = ['ref', ...additionalRefPropKeys];

  for (final refKey in refKeys) {
    final ref = args[refKey];
    if (ref != null) {
      args[refKey] = jsifyRef(ref, convertCallbackRefValue: convertCallbackRefValue);
    }
  }
}

/// Converts [ref] to a value that can be passed to ReactJS.
///
/// When [convertCallbackRefValue] is `true`, Dart callback refs are called with the Dart component instance
/// instead of the JS ReactComponent instance when attached to a Dart component.
/// When it's `false` (e.g., for refs on JS components), callback refs receive the raw JS value,
/// and JS callback refs are passed through as-is.
JSAny jsifyRef(Object ref, {bool convertCallbackRefValue = true}) {
  // Pass through JS callback refs when not converting callback refs.
  // Check this before the Dart callback case below, since JS functions are also Dart `Function`s
  // in dart2js and DDC.
  if (!convertCallbackRefValue && ref.isA<JSFunction>()) {
    return ref as JSFunction;
  }

  if (ref is Ref) {
    return ref.jsRef;
    // If the ref is a callback, pass ReactJS a function that will call it
    // with the Dart Component instance, not the ReactComponent instance.
    //
    // Use _CallbackRef<Null> to check arity, since parameters could be non-dynamic, and thus
    // would fail the `is _CallbackRef<dynamic>` check.
    // See https://github.com/dart-lang/sdk/issues/34593 for more information on arity checks.
    // ignore: prefer_void_to_null
  } else if (ref is Function(Never)) {
    assert(!isRefArgumentDefinitelyNonNullable(ref), nonNullableCallbackRefArgMessage);
    return (JSAny? instance) {
      // Call as dynamic to perform dynamic dispatch, since we can't cast to _CallbackRef<dynamic>,
      // and since calling with non-null values will fail at runtime due to the _CallbackRef<Null> typing.
      if (convertCallbackRefValue &&
          instance != null &&
          instance.isA<JSObject>() &&
          (instance as ReactComponent).dartComponent != null) {
        return (ref as dynamic)(instance.dartComponent) as JSAny?;
      }

      // Need to unwrap imperative handle values
      return (ref as dynamic)(DartValueWrapper.unwrapIfNeeded(instance)) as JSAny?;
    }.toJS;
  } else if (ref is String) {
    return ref.toJS;
  } else {
    return ref as JSAny;
  }
}

const nonNullableCallbackRefArgMessage =
    'Arguments to callback ref functions must not be non-nullable, since React passes null to callback refs'
    ' when they\'re detached. For instance, the callback will be called with `null` when the component is unmounted,'
    ' and also when the owner component rerenders when using a non-memoized callback ref.'
    '\n\nInstead of: `(MyComponent ref) { myComponentRef = ref; }`'
    '\nDo either:'
    '\n- `(MyComponent? ref) { myComponentRef = ref; }`'
    '\n- `(ref) { myComponentRef = ref as MyComponent?; }';

/// Returns whether [props] contains a ref that is a callback ref with a non-nullable argument.
bool mapHasCallbackRefWithDefinitelyNonNullableArgument(Map props) {
  final ref = props['ref'];
  return ref is Function(Never) && isRefArgumentDefinitelyNonNullable(ref);
}

/// Returns whether the argument to [callbackRef] is definitely a non-nullable type.
///
/// "Definitely", since function will always return `false` when running under unsound null safety,
/// even if the ref argument is typed as non-nullable.
bool isRefArgumentDefinitelyNonNullable(Function(Never) callbackRef) {
  return callbackRef is! Function(Null);
}

/// Converts a list of variadic children arguments to children that should be passed to ReactJS.
///
/// Returns:
///
/// - `null` if there are no args and [shouldAlwaysBeList] is false
/// - `[]` if there are no args and [shouldAlwaysBeList] is true
/// - the single child if only one was specified
/// - otherwise, the same list of args, will all top-level children validated
JSReactNode? generateChildren(List childrenArgs, {bool shouldAlwaysBeList = false}) {
  var children;

  if (childrenArgs.isEmpty) {
    if (!shouldAlwaysBeList) return jsUndefined;
    children = childrenArgs;
  } else if (childrenArgs.length == 1) {
    if (shouldAlwaysBeList) {
      final singleChild = listifyChildren(childrenArgs.single);
      if (singleChild is List) {
        children = singleChild;
      }
    } else {
      children = childrenArgs.single;
    }
  }

  if (children is Iterable && children is! List) {
    children = children.toList(growable: false);
  }

  if (children == null) {
    children = shouldAlwaysBeList ? childrenArgs.map(listifyChildren).toList() : childrenArgs;
    markChildrenValidated(children);
  }

  return JSReactNode.toJs(children);
}

/// Converts [props] into a [JsMap] that can be utilized with `React.createElement()`.
JsMap generateJsProps(Map props,
    {bool convertRefValue = true,
    bool convertCallbackRefValue = true,
    List<String> additionalRefPropKeys = const [],
    bool wrapWithJsify = true}) {
  final propsForJs = JsBackedMap.from(props);
  if (convertRefValue) {
    convertRefValue2(propsForJs,
        convertCallbackRefValue: convertCallbackRefValue, additionalRefPropKeys: additionalRefPropKeys);
  }

  assert(!mapHasCallbackRefWithDefinitelyNonNullableArgument(propsForJs), nonNullableCallbackRefArgMessage);

  return wrapWithJsify ? jsifyAndAllowInterop(propsForJs) : propsForJs.jsObject;
}
