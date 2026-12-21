import 'dart:js_interop';

@JS('Object.keys')
external JSArray<JSString> objectKeysRaw(JSObject object);

@JS('Object.assign')
external T objectAssign<T extends JSObject>(T target, JSObject source1);

List<String> objectKeys(JSObject object) => objectKeysRaw(object).toDartStringList;

extension type JsPropertyDescriptor._(JSObject _) {
  external factory JsPropertyDescriptor({JSAny? value});
}

@JS('Object.defineProperty')
external void defineProperty(JSObject object, String propertyName, JsPropertyDescriptor descriptor);

String getJsFunctionName(JSFunction object) => object.name;

/// Creates JS `Promise` which is resolved when [future] completes.
///
/// See also:
/// - [promiseToFuture]
JSPromise futureToPromise<T>(Future<T> future) => future.toJS;

/// Converts an arbitrary [key] into a value that can be passed into `dart:js_util` methods
/// such as [getProperty] and [setProperty], which only accept non-nullable
/// `name` arguments.
///
/// This function converts `null` to the string `'null'`, which is what JavaScript does under
/// the hood when `null` is used as an object property. Source: the ES6 spec:
/// - https://262.ecma-international.org/6.0/#sec-property-accessors-runtime-semantics-evaluation
/// - https://262.ecma-international.org/6.0/#sec-topropertykey
///
/// See also: https://github.com/dart-lang/sdk/issues/45219
JSString nonNullableJsPropertyName(Object? key) => (key?.toString() ?? 'null').toJS;
