// The view settings: defaults, what a bad store gives, that they survive a
// new controller, and that "show secrets" is never written.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controller_rig.dart';

void main() {
  const d = DevLogViewSettings();

  test('the defaults', () {
    expect(d.facts, {
      DevLogCallFact.status,
      DevLogCallFact.duration,
      DevLogCallFact.size,
    });
    expect((d.openResponse, d.headersOpen, d.wrap), (true, false, true));
    expect((d.jsonDepth, d.textSize), (3, 13));
    expect(d.palette, DevLogCodePalette.navy);
  });

  test('a missing, broken or odd store gives the defaults', () {
    for (final stored in [
      null,
      '',
      '{',
      '[1]',
      '"x"',
      '{"facts": 3, "jsonDepth": 9, "textSize": "13", "wrap": "no"}',
    ]) {
      expect(
        DevLogViewSettings.decode(stored).encode(),
        d.encode(),
        reason: '$stored',
      );
    }
  });

  test('kept across controllers; the reveal switch is not', () async {
    final store = InMemoryDevLogPersistence();
    final first = ControllerRig();
    final log = first.controller.log;
    DevLogController make() => DevLogController(
      log: log,
      sessionInfo: () => first.controller.session,
      persistence: store,
    );
    final one = make();
    one.revealSecrets.value = true;
    one.updateSettings(
      const DevLogViewSettings(
        facts: {DevLogCallFact.url},
        openResponse: false,
        headersOpen: true,
        jsonDepth: DevLogViewSettings.allLevels,
        textSize: 15,
        wrap: false,
        palette: DevLogCodePalette.black,
      ),
    );
    final saved = store.get(DevLogPersistence.viewKey)!;
    expect(saved.toLowerCase(), isNot(contains('reveal')));
    expect(saved.toLowerCase(), isNot(contains('secret')));
    final two = make();
    expect(two.settings.value.encode(), one.settings.value.encode());
    expect(two.settings.value.facts, {DevLogCallFact.url});
    expect(two.revealSecrets.value, isFalse);
    one.dispose();
    two.dispose();
    first.dispose();
  });
}
