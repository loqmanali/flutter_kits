import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config.dart';
import 'policy.dart';

/// Internal: opens the store page of [policy]. When it cannot, reports it
/// through [ForceUpdateConfig.onStoreUnavailable] and returns false.
Future<bool> openStorePage(
  ForceUpdatePolicy policy,
  ForceUpdateConfig config,
) async {
  final url = policy.storeUrl;
  final uri = url.isEmpty ? null : Uri.tryParse(url);
  if (uri != null) {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } on Object catch (error) {
      // A device with no store or browser throws instead of returning false.
      if (config.debugLogging) {
        debugPrint('force_update_gate: could not open the store: $error');
      }
    }
  }
  config.onStoreUnavailable?.call(policy);
  return false;
}
