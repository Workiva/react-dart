// ignore_for_file: deprecated_member_use_from_same_package
library react_client.event_helpers;

import 'package:web/web.dart' as web;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:react/src/react_client/synthetic_data_transfer.dart';
import 'package:react/src/react_client/synthetic_event_wrappers.dart';

/// Helper util that wraps a native [KeyboardEvent] in a [SyntheticKeyboardEvent].
///
/// Used where a native [KeyboardEvent] is given and a [SyntheticKeyboardEvent] is needed.
SyntheticKeyboardEvent wrapNativeKeyboardEvent(Object nativeEvent) {
  nativeEvent as web.KeyboardEvent;

  return {
    // SyntheticEvent fields
    'bubbles': nativeEvent.bubbles,
    'cancelable': nativeEvent.cancelable,
    'currentTarget': nativeEvent.currentTarget,
    'defaultPrevented': nativeEvent.defaultPrevented,
    'eventPhase': nativeEvent.eventPhase,
    'isTrusted': nativeEvent.isTrusted,
    'nativeEvent': nativeEvent,
    'target': nativeEvent.target,
    'timeStamp': nativeEvent.timeStamp,
    'type': nativeEvent.type,
    // SyntheticEvent methods
    // Wrapped since external interop members can't be torn off.
    'stopPropagation': () {
      nativeEvent.stopPropagation();
    }.toJS,
    'preventDefault': () {
      nativeEvent.preventDefault();
    }.toJS,
    'persist': _noop.toJS,
    'isPersistent': _returnTrue.toJS,
    // SyntheticKeyboardEvent fields
    'altKey': nativeEvent.altKey,
    'char': String.fromCharCode(nativeEvent.charCode),
    'ctrlKey': nativeEvent.ctrlKey,
    'locale': '',
    'location': nativeEvent.location,
    'key': nativeEvent.key,
    'metaKey': nativeEvent.metaKey,
    'repeat': nativeEvent.repeat,
    'shiftKey': nativeEvent.shiftKey,
    'keyCode': nativeEvent.keyCode,
    'charCode': nativeEvent.charCode,
  }.jsify() as SyntheticKeyboardEvent;
}

/// Helper util that wraps a native [MouseEvent] in a [SyntheticMouseEvent].
///
/// Used where a native [MouseEvent] is given and a [SyntheticMouseEvent] is needed.
SyntheticMouseEvent wrapNativeMouseEvent(Object nativeEvent) {
  nativeEvent as web.MouseEvent;

  return {
    // SyntheticEvent fields
    'bubbles': nativeEvent.bubbles,
    'cancelable': nativeEvent.cancelable,
    'currentTarget': nativeEvent.currentTarget,
    'defaultPrevented': nativeEvent.defaultPrevented,
    'eventPhase': nativeEvent.eventPhase,
    'isTrusted': nativeEvent.isTrusted,
    'nativeEvent': nativeEvent,
    'target': nativeEvent.target,
    'timeStamp': nativeEvent.timeStamp,
    'type': nativeEvent.type,
    // SyntheticEvent methods
    // Wrapped since external interop members can't be torn off.
    'stopPropagation': () {
      nativeEvent.stopPropagation();
    }.toJS,
    'preventDefault': () {
      nativeEvent.preventDefault();
    }.toJS,
    'persist': _noop.toJS,
    'isPersistent': _returnTrue.toJS,
    // SyntheticMouseEvent fields
    'altKey': nativeEvent.altKey,
    'button': nativeEvent.button,
    'buttons': nativeEvent.buttons,
    'clientX': nativeEvent.clientX,
    'clientY': nativeEvent.clientY,
    'ctrlKey': nativeEvent.ctrlKey,
    'dataTransfer': nativeEvent['dataTransfer'],
    'metaKey': nativeEvent.metaKey,
    'pageX': nativeEvent.pageX,
    'pageY': nativeEvent.pageY,
    'relatedTarget': nativeEvent.relatedTarget,
    'screenX': nativeEvent.screenX,
    'screenY': nativeEvent.screenY,
    'shiftKey': nativeEvent.shiftKey,
  }.jsify() as SyntheticMouseEvent;
}

/// If the consumer specifies a callback like `onChange` on one of our custom form components that are not *actually*
/// form elements - we still need a valid [SyntheticFormEvent] to pass as the expected parameter to that callback.
///
/// This helper method generates a "fake" [SyntheticFormEvent], with nothing but the `target` set to [element],
/// `type` set to [type] and `timeStamp` set to the current time. All other arguments are `noop`, `false` or `null`.
SyntheticFormEvent fakeSyntheticFormEvent(Object element, String type) {
  return {
    // SyntheticEvent fields
    'bubbles': false,
    'cancelable': false,
    'currentTarget': element,
    'defaultPrevented': false,
    'eventPhase': web.Event.AT_TARGET,
    'isTrusted': false,
    'nativeEvent': null,
    'target': element,
    'timeStamp': DateTime.now().millisecondsSinceEpoch,
    'type': type,
    // SyntheticEvent methods
    'stopPropagation': _noop.toJS,
    'preventDefault': _noop.toJS,
    'persist': _noop.toJS,
    'isPersistent': _returnTrue.toJS,
  }.jsify() as SyntheticFormEvent;
}

void _noop() {}

bool _returnTrue() => true;

Map<String, dynamic> _wrapBaseEventPropertiesInMap({
  SyntheticEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
}) {
  return {
    'bubbles': bubbles ?? baseEvent?.bubbles ?? false,
    'cancelable': cancelable ?? baseEvent?.cancelable ?? true,
    'currentTarget': currentTarget ?? baseEvent?.currentTarget,
    'defaultPrevented': defaultPrevented ?? baseEvent?.defaultPrevented ?? false,
    'preventDefault': (preventDefault ?? baseEvent?.preventDefault ?? _noop).toJS,
    // The base event's `stopPropagation` is already a JS function, so it's copied as-is.
    'stopPropagation': stopPropagation?.toJS ?? baseEvent?.stopPropagation ?? _noop.toJS,
    'eventPhase': eventPhase ?? baseEvent?.eventPhase ?? web.Event.AT_TARGET,
    'isTrusted': isTrusted ?? baseEvent?.isTrusted ?? false,
    'nativeEvent': nativeEvent ?? baseEvent?.nativeEvent,
    'target': target ?? baseEvent?.target,
    'timeStamp': timeStamp ?? baseEvent?.timeStamp ?? 0,
    'type': type ?? baseEvent?.type ?? 'empty event',
  };
}

/// Returns a newly constructed [SyntheticEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticEvent createSyntheticEvent({
  SyntheticEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
}) {
  return _wrapBaseEventPropertiesInMap(
    baseEvent: baseEvent,
    bubbles: bubbles,
    cancelable: cancelable,
    currentTarget: currentTarget,
    defaultPrevented: defaultPrevented,
    preventDefault: preventDefault,
    stopPropagation: stopPropagation,
    eventPhase: eventPhase,
    isTrusted: isTrusted,
    nativeEvent: nativeEvent,
    target: target,
    timeStamp: timeStamp,
    type: type,
  ).jsify() as SyntheticEvent;
}

/// Returns a newly constructed [SyntheticClipboardEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticClipboardEvent createSyntheticClipboardEvent({
  SyntheticClipboardEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  Object? clipboardData,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'clipboardData': clipboardData ?? baseEvent?.clipboardData,
  }.jsify() as SyntheticClipboardEvent;
}

/// Returns a newly constructed [SyntheticKeyboardEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticKeyboardEvent createSyntheticKeyboardEvent({
  SyntheticKeyboardEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  bool? altKey,
  String? char,
  bool? ctrlKey,
  String? locale,
  num? location,
  String? key,
  bool? metaKey,
  bool? repeat,
  bool? shiftKey,
  num? keyCode,
  num? charCode,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'altKey': altKey ?? baseEvent?.altKey ?? false,
    'char': char ?? baseEvent?.char ?? '',
    'charCode': charCode ?? baseEvent?.charCode ?? 0,
    'ctrlKey': ctrlKey ?? baseEvent?.ctrlKey ?? false,
    'locale': locale ?? baseEvent?.locale ?? '',
    'location': location ?? baseEvent?.location ?? 0,
    'key': key ?? baseEvent?.key ?? '',
    'keyCode': keyCode ?? baseEvent?.keyCode ?? 0,
    'metaKey': metaKey ?? baseEvent?.metaKey ?? false,
    'repeat': repeat ?? baseEvent?.repeat ?? false,
    'shiftKey': shiftKey ?? baseEvent?.shiftKey ?? false,
  }.jsify() as SyntheticKeyboardEvent;
}

/// Returns a newly constructed [SyntheticCompositionEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticCompositionEvent createSyntheticCompositionEvent({
  SyntheticCompositionEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  String? data,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'data': data ?? baseEvent?.data ?? '',
  }.jsify() as SyntheticCompositionEvent;
}

/// Returns a newly constructed [SyntheticFocusEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticFocusEvent createSyntheticFocusEvent({
  SyntheticFocusEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  /*DOMEventTarget*/ Object? relatedTarget,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'relatedTarget': relatedTarget ?? baseEvent?.relatedTarget,
  }.jsify() as SyntheticFocusEvent;
}

/// Returns a newly constructed [SyntheticFormEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticFormEvent createSyntheticFormEvent({
  SyntheticFormEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
  }.jsify() as SyntheticFormEvent;
}

/// Returns a newly constructed [SyntheticMouseEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticMouseEvent createSyntheticMouseEvent({
  SyntheticMouseEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  bool? altKey,
  num? button,
  num? buttons,
  num? clientX,
  num? clientY,
  bool? ctrlKey,
  Object? dataTransfer,
  bool? metaKey,
  num? pageX,
  num? pageY,
  /*DOMEventTarget*/ Object? relatedTarget,
  num? screenX,
  num? screenY,
  bool? shiftKey,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'altKey': altKey ?? baseEvent?.altKey ?? false,
    'button': button ?? baseEvent?.button ?? 0,
    'buttons': buttons ?? baseEvent?.buttons ?? 0,
    'clientX': clientX ?? baseEvent?.clientX ?? 0,
    'clientY': clientY ?? baseEvent?.clientY ?? 0,
    'ctrlKey': ctrlKey ?? baseEvent?.ctrlKey ?? false,
    'dataTransfer': dataTransfer ?? baseEvent?.dataTransfer,
    'metaKey': metaKey ?? baseEvent?.metaKey ?? false,
    'pageX': pageX ?? baseEvent?.pageX ?? 0,
    'pageY': pageY ?? baseEvent?.pageY ?? 0,
    'relatedTarget': relatedTarget ?? baseEvent?.relatedTarget,
    'screenX': screenX ?? baseEvent?.screenX ?? 0,
    'screenY': screenY ?? baseEvent?.screenY ?? 0,
    'shiftKey': shiftKey ?? baseEvent?.shiftKey ?? false,
  }.jsify() as SyntheticMouseEvent;
}

/// Returns a newly constructed [SyntheticPointerEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticPointerEvent createSyntheticPointerEvent({
  SyntheticPointerEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  num? pointerId,
  num? width,
  num? height,
  num? pressure,
  num? tangentialPressure,
  num? tiltX,
  num? tiltY,
  num? twist,
  String? pointerType,
  bool? isPrimary,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'pointerId': pointerId ?? baseEvent?.pointerId ?? 0,
    'width': width ?? baseEvent?.width ?? 0,
    'height': height ?? baseEvent?.height ?? 0,
    'pressure': pressure ?? baseEvent?.pressure ?? 0,
    'tangentialPressure': tangentialPressure ?? baseEvent?.tangentialPressure ?? 0,
    'tiltX': tiltX ?? baseEvent?.tiltX ?? 0,
    'tiltY': tiltY ?? baseEvent?.tiltY ?? 0,
    'twist': twist ?? baseEvent?.twist ?? 0,
    'pointerType': pointerType ?? baseEvent?.pointerType ?? '',
    'isPrimary': isPrimary ?? baseEvent?.isPrimary ?? false,
  }.jsify() as SyntheticPointerEvent;
}

/// Returns a newly constructed [SyntheticTouchEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticTouchEvent createSyntheticTouchEvent({
  SyntheticTouchEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  bool? altKey,
  /*DOMTouchList*/ Object? changedTouches,
  bool? ctrlKey,
  bool? metaKey,
  bool? shiftKey,
  /*DOMTouchList*/ Object? targetTouches,
  /*DOMTouchList*/ Object? touches,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'altKey': altKey ?? baseEvent?.altKey ?? false,
    'changedTouches': changedTouches ?? baseEvent?.changedTouches,
    'ctrlKey': ctrlKey ?? baseEvent?.ctrlKey ?? false,
    'metaKey': metaKey ?? baseEvent?.metaKey ?? false,
    'shiftKey': shiftKey ?? baseEvent?.shiftKey ?? false,
    'targetTouches': targetTouches ?? baseEvent?.targetTouches,
    'touches': touches ?? baseEvent?.touches,
  }.jsify() as SyntheticTouchEvent;
}

/// Returns a newly constructed [SyntheticTransitionEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticTransitionEvent createSyntheticTransitionEvent({
  SyntheticTransitionEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  String? propertyName,
  num? elapsedTime,
  String? pseudoElement,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'propertyName': propertyName ?? baseEvent?.propertyName ?? '',
    'elapsedTime': elapsedTime ?? baseEvent?.elapsedTime ?? 0,
    'pseudoElement': pseudoElement ?? baseEvent?.pseudoElement ?? '',
  }.jsify() as SyntheticTransitionEvent;
}

/// Returns a newly constructed [SyntheticAnimationEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticAnimationEvent createSyntheticAnimationEvent({
  SyntheticAnimationEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  String? animationName,
  num? elapsedTime,
  String? pseudoElement,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'animationName': animationName ?? baseEvent?.animationName ?? '',
    'elapsedTime': elapsedTime ?? baseEvent?.elapsedTime ?? 0,
    'pseudoElement': pseudoElement ?? baseEvent?.pseudoElement ?? '',
  }.jsify() as SyntheticAnimationEvent;
}

/// Returns a newly constructed [SyntheticUIEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticUIEvent createSyntheticUIEvent({
  SyntheticUIEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  num? detail,
  /*DOMAbstractView*/ Object? view,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'detail': detail ?? baseEvent?.detail ?? 0,
    'view': view ?? baseEvent?.view,
  }.jsify() as SyntheticUIEvent;
}

/// Returns a newly constructed [SyntheticWheelEvent] instance.
///
/// In addition to creating empty instances (by invoking without any parameters) or completely custom instances
/// by using the named parameters, this function will merge previously existing [baseEvent]s with the named parameters provided.
/// The named parameters takes precedence, and therefore can be used to override specific fields on the [baseEvent].
SyntheticWheelEvent createSyntheticWheelEvent({
  SyntheticWheelEvent? baseEvent,
  bool? bubbles,
  bool? cancelable,
  Object? currentTarget,
  bool? defaultPrevented,
  void Function()? preventDefault,
  void Function()? stopPropagation,
  num? eventPhase,
  bool? isTrusted,
  Object? nativeEvent,
  Object? target,
  num? timeStamp,
  String? type,
  num? deltaX,
  num? deltaMode,
  num? deltaY,
  num? deltaZ,
}) {
  return {
    ..._wrapBaseEventPropertiesInMap(
      baseEvent: baseEvent,
      bubbles: bubbles,
      cancelable: cancelable,
      currentTarget: currentTarget,
      defaultPrevented: defaultPrevented,
      preventDefault: preventDefault,
      stopPropagation: stopPropagation,
      eventPhase: eventPhase,
      isTrusted: isTrusted,
      nativeEvent: nativeEvent,
      target: target,
      timeStamp: timeStamp,
      type: type,
    ),
    'deltaX': deltaX ?? baseEvent?.deltaX ?? 0,
    'deltaMode': deltaMode ?? baseEvent?.deltaMode ?? 0,
    'deltaY': deltaY ?? baseEvent?.deltaY ?? 0,
    'deltaZ': deltaZ ?? baseEvent?.deltaZ ?? 0,
  }.jsify() as SyntheticWheelEvent;
}

extension SyntheticEventTypeHelpers on SyntheticEvent {
  // Access `type` in a try-catch since, although statically we may be dealing with a SyntheticEvent,
  // this could be an object with a `null` `type` which would cause a type error since `type` is non-nullable.
  //
  // Cases where this could occur:
  // - non-event JS object cast to SyntheticEvent
  // - a mock class that hasn't mocked `type`
  //
  // We could use `getProperty(this, 'type')` to handle the JS object case, but for mock classes it would bypass the
  // `type` getter and not behave as expected.
  bool _checkEventType(List<String> types) {
    String? type;
    try {
      // This is typed as null statically, but if it's not, it will probably throw (depending on the compiler).
      type = this.type;
    } catch (_) {}

    return type != null && types.any(type.contains);
  }

  bool _hasProperty(String propertyName) => has(propertyName);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticClipboardEvent].
  bool get isClipboardEvent => _hasProperty('clipboardData') || _checkEventType(const ['copy', 'paste', 'cut']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticKeyboardEvent].
  bool get isKeyboardEvent => _hasProperty('key') || _checkEventType(const ['key']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticCompositionEvent].
  bool get isCompositionEvent => _hasProperty('data') || _checkEventType(const ['composition']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticFocusEvent].
  bool get isFocusEvent =>
      (_hasProperty('relatedTarget') && !_hasProperty('button')) || _checkEventType(const ['focus', 'blur']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticMouseEvent].
  bool get isMouseEvent =>
      _hasProperty('button') || _checkEventType(const ['mouse', 'click', 'drag', 'drop', 'contextmenu']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticPointerEvent].
  bool get isPointerEvent => _hasProperty('pointerId') || _checkEventType(const ['pointer']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticTouchEvent].
  bool get isTouchEvent => _hasProperty('targetTouches') || _checkEventType(const ['touch']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticTransitionEvent].
  bool get isTransitionEvent => _hasProperty('propertyName') || _checkEventType(const ['transition']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticAnimationEvent].
  bool get isAnimationEvent => _hasProperty('animationName') || _checkEventType(const ['animation']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticUIEvent].
  bool get isUiEvent => _hasProperty('detail') || _checkEventType(const ['scroll']);

  /// Uses Duck Typing to detect if the event instance is a [SyntheticWheelEvent].
  bool get isWheelEvent => _hasProperty('deltaX') || _checkEventType(const ['wheel']);
}

extension DataTransferHelper on SyntheticMouseEvent {
  /// The data that is transferred during a drag and drop interaction.
  ///
  /// See <https://developer.mozilla.org/en-US/docs/Web/API/DragEvent/dataTransfer>
  SyntheticDataTransfer? get dataTransfer => syntheticDataTransferFactory(this['dataTransfer']);
}

extension on Map {
  /// Tighten return type on [NullableObjectUtilExtension.jsify].
  JSObject jsify() => NullableObjectUtilExtension(this).jsify()! as JSObject;
}
