import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/controller_rig.dart';

/// A masked credential and what it stands for, as the store keeps them.
const mask = '«redacted · 11 chars · #ab12»';
const raw = 'raw-secret1';

/// The app a tester runs, with the log's host in `MaterialApp.builder`.
class UiRig {
  UiRig() : rig = ControllerRig();

  final ControllerRig rig;
  final nav = GlobalKey<NavigatorState>();
  final shownAt = DateTime(2026, 12, 8, 14, 3, 10);

  DevLogController get controller => rig.controller;

  /// The words of [language] ('en' or 'ar').
  DevLogStrings strings(String language) =>
      language == 'ar' ? DevLogStrings.ar : DevLogStrings.en;

  void dispose() => rig.dispose();

  Widget app({
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double scale = 1,
    DevLogStrings? strings,
    DevLogTheme? theme,
    ColorScheme? scheme,
    List<ThemeExtension<dynamic>> extensions = const [],
    Widget home = const Scaffold(body: Center(child: Text('the app'))),
  }) => MaterialApp(
    navigatorKey: nav,
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      extensions: extensions,
      colorScheme:
          scheme ??
          ColorScheme.fromSeed(
            seedColor: const Color(0xFF1565C0),
            brightness: brightness,
          ),
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: DevLogHost(
        navigator: nav,
        controller: controller,
        strings: strings,
        theme: theme,
        child: child!,
      ),
    ),
    home: home,
  );

  /// A call at [shownAt] plus [secondsLater]. The secret sits in a header,
  /// the URL's query and both bodies.
  int addCall({
    int? status = 200,
    String method = 'POST',
    String path = '/v1/auth/otp/verify',
    CallPhase phase = CallPhase.done,
    int secondsLater = 0,
    DevCallOutcome? outcome,
    bool withSecret = false,
    String? body,
    bool cancelled = false,
    String? errorType,
    String? error,
  }) => rig.store.add(
    (id) => ApiCall(
      id: id,
      at: shownAt.add(Duration(seconds: secondsLater)),
      method: method,
      origin: 'https://api.example.com',
      path: path,
      query: withSecret ? 'token=$mask&page=2' : '',
      operation: 'verifyOtp',
      requestId: 'req-$id',
      phase: phase,
      cancelled: cancelled,
      errorType: errorType,
      error: error,
      status: status,
      statusMessage: status == null ? null : 'OK',
      requestHeaders: [
        (name: 'Accept', value: 'application/json'),
        if (withSecret) (name: 'Authorization', value: 'Bearer $mask'),
      ],
      responseHeaders: [(name: 'Content-Type', value: 'application/json')],
      requestBody: withSecret
          ? const CapturedBody(
              kind: BodyKind.json,
              text: '{"password": "$mask"}',
              bytes: 30,
            )
          : null,
      responseBody: CapturedBody(
        kind: BodyKind.json,
        text:
            body ??
            '{\n  "ok": true,\n  "secret": "${withSecret ? mask : 'x'}"\n}',
        bytes: 40,
      ),
      duration: const Duration(milliseconds: 212),
      outcome: outcome,
    ),
    secrets: withSecret ? {mask: raw} : null,
  );

  int addEvent(
    DevEventKind kind,
    String message, {
    String? detail,
    int secondsLater = 0,
    int repeats = 1,
  }) => rig.store.add(
    (id) => AppEvent(
      id: id,
      at: shownAt.add(Duration(seconds: secondsLater)),
      kind: kind,
      message: message,
      detail: detail,
      repeats: repeats,
    ),
    secrets: {mask: raw},
  );

  /// Fills the log with one of everything the screens draw.
  void addVariety() {
    addCall(status: 200);
    addCall(status: 101, path: '/v1/socket');
    addCall(status: 302, path: '/v1/redirect');
    addCall(status: 404, path: '/v1/profile/9', withSecret: true);
    addCall(
      status: 500,
      path: '/v1/items/export/a/very/long/path/that/never/ends/and/must/wrap',
      outcome: const DevCallOutcome.failed(type: 'ApiFailure', code: 'SERVER'),
    );
    addCall(
      status: null,
      phase: CallPhase.failed,
      path: '/v1/timeout',
      errorType: 'connectionError',
      error: 'The connection errored: Failed host lookup',
    );
    addCall(status: null, phase: CallPhase.sent, path: '/v1/waiting');
    addCall(status: null, cancelled: true, path: '/v1/cancelled');
    addEvent(DevEventKind.navigation, '/home');
    addEvent(DevEventKind.session, 'guest -> signedIn token=$mask');
    addEvent(DevEventKind.bluetooth, 'connect ok');
    addEvent(
      DevEventKind.error,
      'Bad state: no element',
      detail: '#0  main (package:app/main.dart:10)\n#1  run (dart:async)',
      repeats: 3,
    );
    addEvent(DevEventKind.failure, 'getItem: UnexpectedFailure');
  }

  /// Lets the store's notification reach the controller and the frames run.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(rig.pump);
    await tester.pumpAndSettle();
  }
}

/// A phone of [width] x 800 dp for this test.
void usePhone(WidgetTester tester, double width, {double height = 800}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const bubbleKey = ValueKey('dev-log-bubble');
const badgeKey = ValueKey('dev-log-badge');

/// The text a screen shows, joined, for `contains` checks.
String allText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
    .join('\n');

/// Silences `debugPrint` noise some tests would otherwise carry.
void quiet() => debugPrint = (String? message, {int? wrapWidth}) {};

/// Everything put on the clipboard during this test, in order.
List<String> captureClipboard(WidgetTester tester) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

/// Opens entry [id] from the list.
Future<void> openEntry(WidgetTester tester, int id) async {
  final row = find.byKey(ValueKey(id));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: row, matching: find.byType(InkWell)).first,
  );
  await tester.pumpAndSettle();
}

/// Taps the bubble and waits for the log to be open.
Future<void> openLog(WidgetTester tester) async {
  await tester.tap(find.byKey(bubbleKey));
  await tester.pumpAndSettle();
}
