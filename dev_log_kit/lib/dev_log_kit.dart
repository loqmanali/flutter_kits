/// The non-UI core of the tester log: record, mask, store, filter, export.
///
/// Wire it like this (the UI layer adds the screens on top):
///
/// ```dart
/// final log = InAppDevLog(redactor: Redactor(apiHost: 'api.example.com'));
/// dio.httpClientAdapter = log.record(dio.httpClientAdapter);
/// final uninstall = DevLogHooks.install(log);
/// final controller = DevLogController(log: log, sessionInfo: () => info);
/// // in MaterialApp.builder:
/// // DevLogHost(navigator: key, controller: controller, child: child!)
/// ```
library;

export 'src/controller/curl_command.dart';
export 'src/controller/dev_log_controller.dart';
export 'src/controller/dev_log_export_result.dart';
export 'src/controller/dev_log_filter.dart';
export 'src/controller/dev_log_view.dart';
export 'src/controller/dev_log_view_settings.dart';
export 'src/controller/log_exporter.dart' show LogExporter;
export 'src/controller/log_format.dart';
export 'src/controller/log_session_info.dart';
export 'src/controller/log_text.dart';
export 'src/data/dev_log.dart';
export 'src/data/dev_log_hooks.dart';
export 'src/data/dev_log_persistence.dart';
export 'src/data/dev_log_sharer.dart';
export 'src/data/in_app_dev_log.dart';
export 'src/data/in_memory_dev_log_persistence.dart';
export 'src/data/recording_http_adapter.dart';
export 'src/data/system_dev_log_sharer.dart';
export 'src/domain/body_kind.dart';
export 'src/domain/call_phase.dart';
export 'src/domain/captured_body.dart';
export 'src/domain/dev_call_outcome.dart';
export 'src/domain/dev_event_kind.dart';
export 'src/domain/dev_log_extra.dart';
export 'src/domain/header_line.dart';
export 'src/domain/log_entry.dart';
export 'src/domain/log_store.dart';
export 'src/presentation/host/dev_log_host.dart';
export 'src/presentation/strings/dev_log_strings.dart';
export 'src/presentation/theme/dev_log_theme.dart';
export 'src/redaction/body_side.dart';
export 'src/redaction/key_classifier.dart';
export 'src/redaction/redactor.dart';
export 'src/redaction/scrubber.dart';
export 'src/redaction/secret_masks.dart';
export 'src/redaction/sensitivity.dart';
