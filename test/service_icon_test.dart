import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/service_icons.dart';

void main() {
  test('icons follow the name and a manual choice', () {
    expect(detectService('GitHub')?.id, 'github');
    expect(detectService('work@gmail.com')?.id, 'google');
    expect(detectService('xbox live')?.id, 'microsoft');
    expect(detectService('Office')?.id, isNull);
    expect(detectService('Microsoft Office')?.id, 'microsoft');
    expect(detectService('ea')?.id, 'ea');
    expect(detectService('steam community')?.id, 'steam');
    expect(detectService(''), isNull);
    expect(
      iconFor(issuer: 'GitHub', name: 'ivan', steam: false, choice: null)?.id,
      'github',
    );
    expect(
      iconFor(issuer: 'GitHub', name: 'ivan', steam: false, choice: 'generic'),
      isNull,
    );
    expect(
      iconFor(issuer: 'Mail', name: 'ivan', steam: true, choice: null)?.id,
      'steam',
    );
    expect(storedIcon('nope'), isNull);
    expect(storedIcon('generic'), 'generic');
    final account = normalizeDraft(
      issuer: 'GitHub',
      name: 'ivan',
      secret: 'JBSWY3DPEHPK3PXP',
      kind: OtpKind.totp,
      algorithm: OtpAlgorithm.sha1,
      digits: 6,
      period: 30,
      counter: 0,
      group: '',
      sort: 0,
      note: '',
      icon: 'discord',
    );
    expect(account.icon, 'discord');
    expect(Account.fromJson(account.toJson()).icon, 'discord');
  });
}
