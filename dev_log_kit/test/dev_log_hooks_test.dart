// Chained global hooks.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  late FlutterExceptionHandler? savedFlutter;
  late bool Function(Object, StackTrace)? savedDispatcher;

  setUp(() {
    savedFlutter = FlutterError.onError;
    savedDispatcher = PlatformDispatcher.instance.onError;
  });
  tearDown(() {
    FlutterError.onError = savedFlutter;
    PlatformDispatcher.instance.onError = savedDispatcher;
  });

  test('the previous handlers still run, and answer, after the log', () {
    final log = InAppDevLog(redactor: redactor);
    final order = <String>[];
    FlutterError.onError = (d) => order.add('flutter:${d.exception}');
    PlatformDispatcher.instance.onError = (e, s) {
      order.add('dispatcher:$e');
      return true;
    };
    final uninstall = DevLogHooks.install(log);

    FlutterError.onError!(const FlutterErrorDetails(exception: 'widget broke'));
    final handled = PlatformDispatcher.instance.onError!(
      'async broke',
      StackTrace.empty,
    );

    expect(order, ['flutter:widget broke', 'dispatcher:async broke']);
    expect(handled, isTrue);
    expect(log.store.snapshot().whereType<AppEvent>().map((e) => e.message), [
      'widget broke (Flutter framework)',
      'async broke',
    ]);
    uninstall();
  });

  test('with no previous dispatcher the answer is "not handled"', () {
    final log = InAppDevLog(redactor: redactor);
    PlatformDispatcher.instance.onError = null;
    final uninstall = DevLogHooks.install(log);
    expect(
      PlatformDispatcher.instance.onError!('x', StackTrace.empty),
      isFalse,
    );
    uninstall();
  });

  test('uninstall puts the previous handlers back', () {
    final log = InAppDevLog(redactor: redactor);
    void mine(FlutterErrorDetails d) {}
    bool theirs(Object e, StackTrace s) => true;
    FlutterError.onError = mine;
    PlatformDispatcher.instance.onError = theirs;
    final uninstall = DevLogHooks.install(log);
    expect(identical(FlutterError.onError, mine), isFalse);
    uninstall();
    expect(identical(FlutterError.onError, mine), isTrue);
    expect(identical(PlatformDispatcher.instance.onError, theirs), isTrue);
  });

  test('uninstall leaves a handler installed over ours alone', () {
    final log = InAppDevLog(redactor: redactor);
    final uninstall = DevLogHooks.install(log);
    void later(FlutterErrorDetails d) {}
    FlutterError.onError = later;
    uninstall();
    expect(identical(FlutterError.onError, later), isTrue);
  });

  test('DevLog.create and installErrorHooks are the one-line wiring', () {
    final log = DevLog.create(apiHost: 'api.example.com');
    final uninstall = log.installErrorHooks();
    FlutterError.onError!(const FlutterErrorDetails(exception: 'x'));
    expect(log.store.length, 1);
    uninstall();
  });
}
