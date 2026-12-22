@TestOn('browser')
@JS()
library react.react_lazy_test;

import 'dart:async';
import 'dart:html';
import 'dart:js_util';

import 'package:js/js.dart';
import 'package:react/hooks.dart';
import 'package:react/react.dart' as react;
import 'package:react/react_dom.dart' as react_dom;
import 'package:react/react_test_utils.dart' as rtu;
import 'package:react/react_client/component_factory.dart';
import 'package:react/react_client/react_interop.dart';
import 'package:react/src/react_client/private_utils.dart' show DartValueWrapper;
import 'package:test/test.dart';

import 'factory/common_factory_tests.dart';

main() {
  group('lazy', () {
    // Event more lazy behavior is tested in `react_suspense_test.dart`

    test('correctly throws errors from within load function to the closest error boundary', () async {
      const errorString = 'intentional future error';
      final errors = [];
      final errorCompleter = Completer();
      final ThrowingLazyTest = react.lazy(() async {
        throw Exception(errorString);
      });
      onError(error, info) {
        errors.add([error, info]);
        errorCompleter.complete();
      }

      expect(
          () => rtu.renderIntoDocument(_ErrorBoundary(
              {'onComponentDidCatch': onError}, react.Suspense({'fallback': 'Loading...'}, ThrowingLazyTest({})))),
          returnsNormally);
      await expectLater(errorCompleter.future, completes);
      expect(errors, hasLength(1));
      expect(errors.first.first, isA<Exception>().having((e) => e.toString(), 'message', contains(errorString)));
      expect(errors.first.last, isA<ReactErrorInfo>());
    });

    group('Dart component', () {
      final LazyTest = react.lazy(() async => react.forwardRef2((props, ref) {
            useImperativeHandle(ref, () => TestImperativeHandle());
            useContext(onDartRenderContext)?.call(props);
            return react.div({...props});
          }));

      setUpAll(() => _loadLazyComponent(LazyTest));

      group('- common factory behavior -', () {
        commonFactoryTests(
          LazyTest,
          // ignore: invalid_use_of_protected_member
          dartComponentVersion: ReactDartComponentVersion.component2,
          renderWrapper: (child) => react.Suspense({'fallback': 'Loading...'}, child),
        );
      });

      group('- dom event handler wrapping -', () {
        domEventHandlerWrappingTests(LazyTest);
      });

      group('- refs -', () {
        refTests<TestImperativeHandle>(
          LazyTest,
          verifyRefValue: (ref) {
            expect(ref, isA<TestImperativeHandle>());
          },
          // Dart handles are boxed when stored in JS ref objects.
          verifyJsRefValue: (ref) {
            expect(DartValueWrapper.unwrapIfNeeded(ref), isA<TestImperativeHandle>());
          },
        );
      });
    });

    group('JS component', () {
      final LazyJsTest = react.lazy(() async => ReactJsComponentFactoryProxy(_JsFoo));

      setUpAll(() => _loadLazyComponent(LazyJsTest));

      group('- common factory behavior -', () {
        commonFactoryTests(
          LazyJsTest,
          // ignore: invalid_use_of_protected_member
          dartComponentVersion: ReactDartComponentVersion.component2,
          // This isn't a Dart component, but it's detected as one by tests due to the factory's dartComponentVersion
          isNonDartComponentWithDartWrapper: true,
          renderWrapper: (child) => react.Suspense({'fallback': 'Loading...'}, child),
        );
      });

      group('- dom event handler wrapping -', () {
        domEventHandlerWrappingTests(
          LazyJsTest,
          // This isn't a Dart component, but it's detected as one by tests due to the factory's dartComponentVersion
          isNonDartComponentWithDartWrapper: true,
        );
      });

      group('- refs -', () {
        refTests<ReactComponent>(LazyJsTest, verifyRefValue: (ref) {
          expect(getProperty(ref as Object, 'constructor'), same(_JsFoo));
        });
      });
    });
  });
}

/// Renders [lazyFactory] within a Suspense boundary and waits for it to load.
///
/// Many shared tests render without a Suspense boundary, which throws if the component hasn't loaded yet,
/// so this keeps them from depending on whether an earlier test happened to load it.
Future<void> _loadLazyComponent(react.ReactComponentFactoryProxy lazyFactory) async {
  final mounted = Completer<void>();
  final mountNode = DivElement();
  react_dom.render(
      react.Suspense(
        {'fallback': 'Loading...'},
        lazyFactory({
          'ref': (_) {
            if (!mounted.isCompleted) mounted.complete();
          },
        }),
      ),
      mountNode);
  await mounted.future;
  react_dom.unmountComponentAtNode(mountNode);
}

class TestImperativeHandle {}

@JS()
external ReactClass get _JsFoo;

final _ErrorBoundary = react.registerComponent2(() => _ErrorBoundaryComponent(), skipMethods: []);

class _ErrorBoundaryComponent extends react.Component2 {
  @override
  get initialState => {'hasError': false};

  @override
  getDerivedStateFromError(dynamic error) => {'hasError': true};

  @override
  componentDidCatch(dynamic error, ReactErrorInfo info) {
    props['onComponentDidCatch'](error, info);
  }

  @override
  render() {
    return (state['hasError'] as bool) ? null : props['children'];
  }
}
