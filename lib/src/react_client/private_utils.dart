import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:react/react_client/react_interop.dart';
import 'package:react/src/js_interop_util.dart';
import 'package:react/src/react_client/component_registration.dart' show registerComponent2;
import 'package:react/src/react_client/internal_react_interop.dart';

import '../../react.dart' show Component2;

/// A flag used to cache whether React is accessible.
///
/// This is used when setting environment variables to ensure they can be set properly.
bool _isJsApiValid = false;

@Deprecated(
    'This is only used with the legacy context APIs in the deprecated Component, and will be removed along with them.')
InteropContextValue jsifyContext(Map<String, dynamic> context) {
  final interopContext = InteropContextValue();
  context.forEach((key, Object? value) {
    interopContext.setProperty(key.toJS, value?.toJSBox);
  });

  return interopContext;
}

/// Validates that React is available (see [validateJsApi]) before returning the result of [computeReturn]).
T validateJsApiThenReturn<T>(T Function() computeReturn) {
  validateJsApi();
  return computeReturn();
}

@Deprecated(
    'This is only used with the legacy context APIs in the deprecated Component, and will be removed along with them.')
Map<String, dynamic> unjsifyContext(InteropContextValue interopContext) {
  // TODO consider using `contextKeys` for this if perf of objectKeys is bad.
  return {
    for (final key in objectKeys(interopContext))
      key: (interopContext.getProperty(key.toJS) as JSBoxedDartObject?)?.toDart
  };
}

/// Validates that React JS has been loaded and its APIs made available on the window,
/// throwing an exception otherwise.
void validateJsApi() {
  if (_isJsApiValid) return;

  try {
    // Attempt to invoke JS interop methods, which will throw if the
    // corresponding JS functions are not available.
    React.isValidElement(null);
    ReactDom.findDOMNode(null);
    // This indirectly calls createReactDartComponentClass2
    registerComponent2(() => _DummyComponent2());
    _isJsApiValid = true;
  } on NoSuchMethodError catch (_) {
    throw Exception('`packages/react/js/react.dev.js` or `packages/react/js/react.min.js` must be loaded.');
  } catch (_) {
    throw Exception('Loaded react.js must include react-dart JS interop helpers.');
  }
}

class _DummyComponent2 extends Component2 {
  @override
  render() => null;
}

/// FIXME surely there's something better than this...
final Expando<JSBoxedDartObject> _boxCache = Expando();

extension<T extends Object> on Expando<T> {
  T putIfAbsent(Object key, T Function() ifAbsent) {
    final value = this[key];
    if (value != null) return value;

    return this[key] = ifAbsent();
  }
}

/// A wrapper around a value that can't be stored in its raw form
/// within a JS object (e.g., a Dart function).
class DartValueWrapper {
  final Object? value;

  const DartValueWrapper._(this.value);

  static JSAny? wrapIfNeeded(Object? value) {
    // Promote to non-null, preserve undefined.
    if (value == null) return value as Null;
    if (value.isA<JSAny>()) return value as JSAny;

    return switch (value) {
      String() => value.toJS,
      bool() => value.toJS,
      num() => value.toJS,
      _ => _boxCache.putIfAbsent(value, () => value.toJSBox),
    };
  }

  /// Converts [value] to an opaque reference that React can store and pass back unchanged (e.g., hook state).
  ///
  /// Functions are wrapped, since React calls functions it receives in some of those places
  /// (e.g., as state initializers and updaters), and some compilers represent Dart functions as JS functions.
  ///
  /// Gotcha: a new wrapper is created each time, so wrapped functions won't be identical to React
  /// (e.g., setting state to the same function will still rerender).
  static ExternalDartReference<Object?> wrapAsExternalReference(Object? value) =>
      (value is Function ? DartValueWrapper._(value) : value).toExternalReference;

  /// Converts a reference created by [wrapAsExternalReference] back to its Dart value.
  static Object? unwrapExternalReference(ExternalDartReference<Object?> reference) {
    final value = reference.toDartObject;
    return value is DartValueWrapper ? value.value : value;
  }

  static dynamic unwrapIfNeeded(JSAny? value) {
    // Promote to non-null, preserve undefined.
    if (value == null) return value as Null;
    if (value.isA<JSBoxedDartObject>()) {
      return (value as JSBoxedDartObject).toDart;
    }
    return switch (value) {
      JSString() => value.toDart,
      JSBoolean() => value.toDart,
      JSNumber() => value.toDartDouble,
      _ => value,
    };
  }
}
