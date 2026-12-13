import 'dart:async';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final log = DevLog.create(apiHost: 'example.com');
  log.installErrorHooks();
  final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
  dio.httpClientAdapter = log.record(dio.httpClientAdapter);
  final controller = DevLogController(
    log: log,
    sessionInfo: () => const LogSessionInfo(
      appName: 'Example',
      version: '0.1.0',
      build: '1',
      platform: 'example',
      apiBaseUrl: 'https://example.com',
    ),
  );
  final navigator = GlobalKey<NavigatorState>();
  runApp(
    MaterialApp(
      navigatorKey: navigator,
      builder: (context, child) => DevLogHost(
        navigator: navigator,
        controller: controller,
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () => unawaited(_send(dio)),
            child: const Text('Send a request'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _send(Dio dio) async {
  try {
    await dio.post<Object?>(
      '/login',
      data: {'email': 'user@example.com', 'password': 'not-a-real-password'},
    );
  } on DioException {
    // The log has it.
  }
}
