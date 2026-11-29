import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/yubikey_linux.dart';

void main() {
  test('matches a yubico vendor in HID_ID', () {
    const uevent =
        'DRIVER=hid-generic\n'
        'HID_ID=0003:00001050:00000407\n'
        'HID_NAME=Yubico YubiKey OTP+FIDO+CCID\n';
    expect(hidUeventIsYubico(uevent), isTrue);
  });

  test('rejects other vendors', () {
    const uevent = 'HID_ID=0003:0000046D:0000C52B\n';
    expect(hidUeventIsYubico(uevent), isFalse);
  });

  test('rejects a product id that merely contains the digits', () {
    const uevent = 'HID_ID=0003:0000AAAA:00001050\n';
    expect(hidUeventIsYubico(uevent), isFalse);
  });

  test('rejects junk without a HID_ID line', () {
    expect(hidUeventIsYubico('DRIVER=hidraw\n'), isFalse);
    expect(hidUeventIsYubico(''), isFalse);
  });
}
