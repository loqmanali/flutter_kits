import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:force_update_gate/force_update_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Launcher extends UrlLauncherPlatform {
  bool result = true;
  Object? error;
  final List<String> launched = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    final failure = error;
    if (failure != null) throw failure;
    return result;
  }
}

class _Service extends Mock implements ForceUpdateService {}

class _InApp extends Mock implements InAppUpdateHelper {}

void main() {
  late _Launcher launcher;
  late _InApp inApp;
  late List<String> unavailable;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    registerFallbackValue(AndroidInAppUpdateMode.immediate);
    UrlLauncherPlatform.instance = launcher = _Launcher();
    unavailable = [];
    inApp = _InApp();
    when(
      () => inApp.start(
        mode: any(named: 'mode'),
        debugLogging: any(named: 'debugLogging'),
      ),
    ).thenAnswer((_) async => InAppUpdateResult.notHandled);
  });

  ForceUpdateConfig config() =>
      ForceUpdateConfig(onStoreUnavailable: (p) => unavailable.add(p.storeUrl));

  _Service service(String url) {
    final service = _Service();
    when(() => service.resolvePolicy()).thenAnswer(
      (_) async => ForceUpdatePolicy(
        updateRequired: true,
        currentVersion: '1.0.0',
        latestVersion: '2.0.0',
        storeUrl: url,
      ),
    );
    return service;
  }

  Future<void> tapUpdate(WidgetTester tester, Widget app) async {
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
  }

  Widget gate(String url) => MaterialApp(
    home: ForceUpdateGate(
      service: service(url),
      inAppUpdateHelper: inApp,
      config: config(),
      child: const Text('home'),
    ),
  );

  final failures = <String, (String, bool, Object?)>{
    'an empty url': ('', true, null),
    'an unparseable url': (':::', true, null),
    'a refused launch': ('https://example.com/s', false, null),
    'a thrown launch': (
      'https://example.com/s',
      true,
      PlatformException(code: 'ACTIVITY_NOT_FOUND'),
    ),
  };

  for (final MapEntry(key: name, value: (url, result, error))
      in failures.entries) {
    testWidgets('gate reports $name', (tester) async {
      launcher
        ..result = result
        ..error = error;
      await tapUpdate(tester, gate(url));
      expect(unavailable, [url]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a store that opens is not reported', (tester) async {
    await tapUpdate(tester, gate('https://example.com/s'));
    expect(launcher.launched, ['https://example.com/s']);
    expect(unavailable, isEmpty);
  });

  testWidgets('the banner reports an empty url', (tester) async {
    await tapUpdate(
      tester,
      MaterialApp(
        home: Scaffold(
          body: ForceUpdateBanner(
            service: service(''),
            inAppUpdateHelper: inApp,
            config: config(),
            child: const Text('home'),
          ),
        ),
      ),
    );
    expect(unavailable, ['']);
  });

  testWidgets('the dialog reports a refused launch and stays open', (
    tester,
  ) async {
    launcher.result = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showForceUpdateDialog(
              context: context,
              service: service('https://example.com/s'),
              inAppUpdateHelper: inApp,
              config: config(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(unavailable, ['https://example.com/s']);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  test('copyWith keeps onStoreUnavailable', () {
    final original = config();
    expect(original.copyWith().onStoreUnavailable, original.onStoreUnavailable);
  });
}
