// The additions the UI layer needed: the bluetooth filter, the session
// facts, the clock.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controller_rig.dart';

void main() {
  late ControllerRig rig;
  setUp(() => rig = ControllerRig());
  tearDown(() => rig.dispose());

  test('the bluetooth filter keeps only bluetooth events', () async {
    rig.log.event(DevEventKind.bluetooth, 'connect ok');
    rig.log.event(DevEventKind.info, 'hello');
    await rig.pump();
    rig.controller.setFilter(DevLogFilter.bluetooth);
    final shown = rig.controller.view.value.entries.cast<AppEvent>();
    expect(shown.map((e) => e.message), ['connect ok']);
    expect(rig.controller.view.value.isNarrowed, isTrue);
  });

  test('the backend URL is masked until the reveal switch is on', () {
    final c = rig.controller;
    expect(c.session.appName, 'Example');
    expect(c.backendUrl, isNot(contains('abcdef123456')));
    expect(c.backendUrl, isNot(contains('pw@')));
    c.revealSecrets.value = true;
    expect(c.backendUrl, contains('abcdef123456'));
  });

  test('now() is the controller clock', () {
    expect(rig.controller.now(), DateTime(2026, 12, 8, 14, 3, 22));
  });
}
