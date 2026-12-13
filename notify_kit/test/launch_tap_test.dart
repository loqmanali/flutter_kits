import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notify_kit/notify_kit.dart';
import 'package:notify_kit/src/local_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  const android = AndroidChannelConfig(id: 'c1', name: 'C', icon: 'ic');

  late bool launchedByTap;
  late List<String> calls;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'initialize') return true;
          if (call.method == 'getNotificationAppLaunchDetails') {
            return <String, Object?>{
              'notificationLaunchedApp': launchedByTap,
              'notificationResponse': <String, Object?>{
                'notificationId': 1,
                'notificationResponseType': 0,
                'payload': '{"route":"/orders"}',
              },
            };
          }
          return null;
        });
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<List<(Object?, NotifyTapSource)>> initAndCollect() async {
    final taps = <(Object?, NotifyTapSource)>[];
    await LocalService().init(
      android,
      (message, source) => taps.add((message.data['route'], source)),
    );
    return taps;
  }

  test('a tap that launched the app is routed once', () async {
    launchedByTap = true;
    expect(await initAndCollect(), [('/orders', NotifyTapSource.local)]);
    expect(calls, contains('createNotificationChannel'));
  });

  test('an ordinary launch routes nothing', () async {
    launchedByTap = false;
    expect(await initAndCollect(), isEmpty);
  });
}
