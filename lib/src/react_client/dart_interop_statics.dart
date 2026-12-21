import 'dart:async';
import 'dart:collection';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:meta/meta.dart';
import 'package:react/react_client/bridge.dart';
import 'package:react/react_client/js_backed_map.dart';
import 'package:react/react_client/react_interop.dart';
import 'package:react/react_client/zone.dart';
import 'package:react/src/react_client/internal_react_interop.dart';
import 'package:react/src/react_client/js_react_node.dart';

import 'package:react/src/react_client/private_utils.dart';
import 'package:react/src/typedefs.dart';

import 'package:web/web.dart' as web;

import '../../react.dart';

/// The static methods that proxy JS component lifecycle methods to Dart components.
@internal
@Deprecated('Only used with the deprecated Component base class and not Component2.')
final ReactDartInteropStatics dartInteropStatics = (() {
  final zone = Zone.current;

  /// Wrapper for [Component.getInitialState].
  Component initComponent(ReactComponent jsThis, ReactDartComponentInternal internal, InteropContextValue context,
          ComponentStatics componentStatics) =>
      zone.run(() {
        void jsRedraw() {
          jsThis.setState(JSObject());
        }

        // Use a LHS type to ensure this has the same exact static type
        // (including arguments and return types) as initComponentInternal expects.
        // ignore: omit_local_variable_types, prefer_function_declarations_over_variables
        final RefMethod getRef = (name) {
          final ref = (jsThis.refs! as JSObject).getProperty(name.toJS);
          if (ref == null) return null;
          if (ref.isA<web.Element>()) return ref;
          // Like the previous `is ReactComponent` check, this passes for any JS object,
          // so don't assume for sure that it's a ReactComponent.
          if (ref.isA<JSObject>()) return (ref as ReactComponent).dartComponent ?? ref;

          return ref;
        };

        final component = componentStatics.componentFactory()
          ..initComponentInternal(internal.props, jsRedraw, getRef, jsThis, unjsifyContext(context))
          ..initStateInternal();

        // Return the component so that the JS proxying component can store it,
        // avoiding an interceptor lookup.
        return component;
      });

  InteropContextValue handleGetChildContext(Component component) => zone.run(() {
        return jsifyContext(component.getChildContext());
      });

  /// Wrapper for [Component.componentWillMount].
  void handleComponentWillMount(Component component) => zone.run(() {
        component
          ..componentWillMount()
          ..transferComponentState();
      });

  /// Wrapper for [Component.componentDidMount].
  void handleComponentDidMount(Component component) => zone.run(() {
        component.componentDidMount();
      });

  Map _getNextProps(Component component, ReactDartComponentInternal nextInternal) {
    return Map.of(nextInternal.props);
  }

  /// 1. Update [Component.props] using the value stored to [Component.nextProps]
  ///    in `componentWillReceiveProps`.
  /// 2. Update [Component.context] using the value stored to [Component.nextContext]
  ///    in `componentWillReceivePropsWithContext`.
  /// 3. Update [Component.state] by calling [Component.transferComponentState]
  void _afterPropsChange(Component component, InteropContextValue nextContext) {
    component
      ..props = component.nextProps! // [1]
      ..context = component.nextContext // [2]
      ..transferComponentState(); // [3]
  }

  void _clearPrevState(Component component) {
    component.prevState = null;
  }

  void _callSetStateCallbacks(Component component) {
    final callbacks = component.setStateCallbacks.toList();
    // Prevent concurrent modification during iteration
    component.setStateCallbacks.clear();
    for (final callback in callbacks) {
      callback();
    }
  }

  void _callSetStateTransactionalCallbacks(Component component) {
    final nextState = component.nextState;
    final props = UnmodifiableMapView(component.props);

    for (final _callback in component.transactionalSetStateCallbacks) {
      final callback = _callback as StateUpdaterCallback;
      final stateUpdates = callback(nextState, props);
      if (stateUpdates != null) nextState.addAll(stateUpdates);
    }
    component.transactionalSetStateCallbacks.clear();
  }

  /// Wrapper for [Component.componentWillReceiveProps].
  void handleComponentWillReceiveProps(
          Component component, ReactDartComponentInternal nextInternal, InteropContextValue nextContext) =>
      zone.run(() {
        final nextProps = _getNextProps(component, nextInternal);
        final newContext = unjsifyContext(nextContext);

        component
          ..nextProps = nextProps
          ..nextContext = newContext
          ..componentWillReceiveProps(nextProps)
          ..componentWillReceivePropsWithContext(nextProps, newContext);
      });

  /// Wrapper for [Component.shouldComponentUpdate].
  bool handleShouldComponentUpdate(Component component, InteropContextValue nextContext) => zone.run(() {
        _callSetStateTransactionalCallbacks(component);

        // If shouldComponentUpdateWithContext returns a valid bool (default implementation returns null),
        // then don't bother calling `shouldComponentUpdate` and have it trump.
        var shouldUpdate = component.shouldComponentUpdateWithContext(
            component.nextProps!, component.nextState, component.nextContext);

        shouldUpdate ??= component.shouldComponentUpdate(component.nextProps!, component.nextState);

        if (shouldUpdate) {
          return true;
        } else {
          // If component should not update, update props / transfer state because componentWillUpdate will not be called.
          _afterPropsChange(component, nextContext);
          _callSetStateCallbacks(component);
          // Clear out prevState after it's done being used so it's not retained
          _clearPrevState(component);
          return false;
        }
      });

  /// Wrapper for [Component.componentWillUpdate].
  void handleComponentWillUpdate(Component component, InteropContextValue nextContext) => zone.run(() {
        /// Call `componentWillUpdate` and the context variant
        component
          ..componentWillUpdate(component.nextProps!, component.nextState)
          ..componentWillUpdateWithContext(component.nextProps!, component.nextState, component.nextContext);

        _afterPropsChange(component, nextContext);
      });

  /// Wrapper for [Component.componentDidUpdate].
  ///
  /// Uses [prevState] which was transferred from [Component.nextState] in [componentWillUpdate].
  void handleComponentDidUpdate(Component component, ReactDartComponentInternal prevInternal) => zone.run(() {
        final prevInternalProps = prevInternal.props;

        /// Call `componentDidUpdate` and the context variant
        component.componentDidUpdate(prevInternalProps, component.prevState!);

        _callSetStateCallbacks(component);
        // Clear out prevState after it's done being used so it's not retained
        _clearPrevState(component);
      });

  /// Wrapper for [Component.componentWillUnmount].
  void handleComponentWillUnmount(Component component) => zone.run(() {
        component.componentWillUnmount();
        // Clear these callbacks in case they retain anything;
        // they definitely won't be called after this point.
        component.setStateCallbacks.clear();
        component.transactionalSetStateCallbacks.clear();
      });

  /// Wrapper for [Component.render].
  ReactNode handleRender(Component component) => zone.run(() {
        return component.render();
      });

  // Dart objects passed to and from the JS are passed as opaque references; see ReactDartInteropStatics.
  return ReactDartInteropStatics(
    initComponent: ((
      ReactComponent jsThis,
      ExternalDartReference<ReactDartComponentInternal> internal,
      InteropContextValue context,
      ExternalDartReference<ComponentStatics> componentStatics,
    ) =>
        initComponent(jsThis, internal.toDartObject, context, componentStatics.toDartObject).toExternalReference).toJS,
    handleGetChildContext: ((ExternalDartReference<Component> component) =>
        handleGetChildContext(component.toDartObject)).toJS,
    handleComponentWillMount: ((ExternalDartReference<Component> component) =>
        handleComponentWillMount(component.toDartObject)).toJS,
    handleComponentDidMount: ((ExternalDartReference<Component> component) =>
        handleComponentDidMount(component.toDartObject)).toJS,
    handleComponentWillReceiveProps: ((
      ExternalDartReference<Component> component,
      ExternalDartReference<ReactDartComponentInternal> nextInternal,
      InteropContextValue nextContext,
    ) =>
        handleComponentWillReceiveProps(component.toDartObject, nextInternal.toDartObject, nextContext)).toJS,
    handleShouldComponentUpdate: ((ExternalDartReference<Component> component, InteropContextValue nextContext) =>
        handleShouldComponentUpdate(component.toDartObject, nextContext)).toJS,
    handleComponentWillUpdate: ((ExternalDartReference<Component> component, InteropContextValue nextContext) =>
        handleComponentWillUpdate(component.toDartObject, nextContext)).toJS,
    handleComponentDidUpdate: ((
      ExternalDartReference<Component> component,
      ExternalDartReference<ReactDartComponentInternal> prevInternal,
    ) =>
        handleComponentDidUpdate(component.toDartObject, prevInternal.toDartObject)).toJS,
    handleComponentWillUnmount: ((ExternalDartReference<Component> component) =>
        handleComponentWillUnmount(component.toDartObject)).toJS,
    handleRender: ((ExternalDartReference<Component> component) =>
        JSReactNode.toJs(handleRender(component.toDartObject))).toJS,
  );
})();

abstract class ReactDartInteropStatics2 {
  static void _updatePropsAndStateWithJs(Component2 component, JsMap props, JsMap state) {
    component
      ..props = JsBackedMap.backedBy(props)
      ..state = JsBackedMap.backedBy(state);
  }

  static void _updateContextWithJs(Component2 component, JSAny? jsContext) {
    component.context = DartValueWrapper.unwrapIfNeeded(jsContext);
  }

  static Component2 initComponent(ReactComponent jsThis, ComponentStatics2 componentStatics) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        final component = componentStatics.componentFactory()
          // Return the component so that the JS proxying component can store it,
          // avoiding an interceptor lookup.
          ..jsThis = jsThis
          ..props = JsBackedMap.backedBy(jsThis.props)
          ..context = DartValueWrapper.unwrapIfNeeded(jsThis.context);

        final jsState = jsBackingMapOrJsCopy(component.initialState);
        jsThis.state = jsState;
        component.state = JsBackedMap.backedBy(jsState);

        // ignore: invalid_use_of_protected_member
        Component2Bridge.bridgeForComponent[component] = componentStatics.bridgeFactory(component);
        return component;
      });

  static void handleComponentDidMount(Component2 component) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        component.componentDidMount();
      });

  static bool handleShouldComponentUpdate(Component2 component, JsMap jsNextProps, JsMap jsNextState) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        final value = component.shouldComponentUpdate(
          JsBackedMap.backedBy(jsNextProps),
          JsBackedMap.backedBy(jsNextState),
        );

        if (!value) {
          _updatePropsAndStateWithJs(component, jsNextProps, jsNextState);
        }

        return value;
      });

  static JsMap? handleGetDerivedStateFromProps(
          ComponentStatics2 componentStatics, JsMap jsNextProps, JsMap jsPrevState) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        final derivedState = componentStatics.instanceForStaticMethods
            .getDerivedStateFromProps(JsBackedMap.backedBy(jsNextProps), JsBackedMap.backedBy(jsPrevState));
        if (derivedState != null) {
          return jsBackingMapOrJsCopy(derivedState);
        }
        return null;
      });

  static dynamic handleGetSnapshotBeforeUpdate(Component2 component, JsMap jsPrevProps, JsMap jsPrevState) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        final snapshotValue = component.getSnapshotBeforeUpdate(
          JsBackedMap.backedBy(jsPrevProps),
          JsBackedMap.backedBy(jsPrevState),
        );

        return snapshotValue;
      });

  static void handleComponentDidUpdate(
          Component2 component, ReactComponent jsThis, JsMap jsPrevProps, JsMap jsPrevState,
          [dynamic snapshot]) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        component.componentDidUpdate(
          JsBackedMap.backedBy(jsPrevProps),
          JsBackedMap.backedBy(jsPrevState),
          snapshot,
        );
      });

  static void handleComponentWillUnmount(Component2 component) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        component.componentWillUnmount();
      });

  static void handleComponentDidCatch(Component2 component, JSAny? error, ReactErrorInfo info) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        // Due to the error object being passed in from ReactJS it is a javascript object that does not get dartified.
        // To fix this we throw the error again from Dart to the JS side and catch it Dart side which re-dartifies it.
        try {
          throwErrorFromJS(error);
        } catch (e, stack) {
          info.dartStackTrace = stack.toExternalReference;
          // The Dart stack track gets lost so we manually add it to the info object for reference.
          component.componentDidCatch(e, info);
        }
      });

  static JsMap? handleGetDerivedStateFromError(ComponentStatics2 componentStatics, JSAny? error) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        // Due to the error object being passed in from ReactJS it is a javascript object that does not get dartified.
        // To fix this we throw the error again from Dart to the JS side and catch it Dart side which re-dartifies it.
        try {
          throwErrorFromJS(error);
        } catch (e) {
          final result = componentStatics.instanceForStaticMethods.getDerivedStateFromError(e);
          if (result != null) return jsBackingMapOrJsCopy(result);
          return null;
        }
      });

  static ReactNode handleRender(Component2 component, JsMap jsProps, JsMap jsState, JSAny? jsContext) => // dartfmt
      // ignore: invalid_use_of_visible_for_testing_member
      componentZone.run(() {
        _updatePropsAndStateWithJs(component, jsProps, jsState);
        _updateContextWithJs(component, jsContext);
        return component.render();
      });

  /// The JS object containing these static methods, for use by the JS component class.
  ///
  /// Dart objects passed to and from the JS (e.g., the [Component2] returned by [initComponent]
  /// and passed back to the other methods) are passed as opaque [ExternalDartReference]s.
  static final JsMap staticsForJs = JsMap()
    ..['initComponent'] = ((ReactComponent jsThis, ExternalDartReference<ComponentStatics2> componentStatics) =>
        initComponent(jsThis, componentStatics.toDartObject).toExternalReference).toJS
    ..['handleComponentDidMount'] = ((ExternalDartReference<Component2> component) =>
        handleComponentDidMount(component.toDartObject)).toJS
    ..['handleGetDerivedStateFromProps'] = ((
      ExternalDartReference<ComponentStatics2> componentStatics,
      JsMap jsNextProps,
      JsMap jsPrevState,
    ) =>
        handleGetDerivedStateFromProps(componentStatics.toDartObject, jsNextProps, jsPrevState)).toJS
    ..['handleShouldComponentUpdate'] =
        ((ExternalDartReference<Component2> component, JsMap jsNextProps, JsMap jsNextState) =>
            handleShouldComponentUpdate(component.toDartObject, jsNextProps, jsNextState)).toJS
    // The snapshot is only ever passed back to handleComponentDidUpdate, so it can be opaque.
    ..['handleGetSnapshotBeforeUpdate'] =
        ((ExternalDartReference<Component2> component, JsMap jsPrevProps, JsMap jsPrevState) =>
            (handleGetSnapshotBeforeUpdate(component.toDartObject, jsPrevProps, jsPrevState) as Object?)
                .toExternalReference).toJS
    ..['handleComponentDidUpdate'] = ((
      ExternalDartReference<Component2> component,
      ReactComponent jsThis,
      JsMap jsPrevProps,
      JsMap jsPrevState,
      ExternalDartReference<Object?> snapshot,
    ) =>
        handleComponentDidUpdate(component.toDartObject, jsThis, jsPrevProps, jsPrevState, snapshot.toDartObject)).toJS
    ..['handleComponentWillUnmount'] = ((ExternalDartReference<Component2> component) =>
        handleComponentWillUnmount(component.toDartObject)).toJS
    ..['handleComponentDidCatch'] =
        ((ExternalDartReference<Component2> component, JSAny? error, ReactErrorInfo info) =>
            handleComponentDidCatch(component.toDartObject, error, info)).toJS
    ..['handleGetDerivedStateFromError'] =
        ((ExternalDartReference<ComponentStatics2> componentStatics, JSAny? error) =>
            handleGetDerivedStateFromError(componentStatics.toDartObject, error)).toJS
    ..['handleRender'] =
        ((ExternalDartReference<Component2> component, JsMap jsProps, JsMap jsState, JSAny? jsContext) =>
            JSReactNode.toJs(handleRender(component.toDartObject, jsProps, jsState, jsContext))).toJS;
}
