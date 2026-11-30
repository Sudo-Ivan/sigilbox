import 'package:sigilbox/l10n/l10n.dart';

/// A typed user-facing message produced by non-UI code. The UI renders it
/// through [describeUiMessage] so no English text lives outside the
/// presentation layer.
class UiMessage {
  const UiMessage(this.code, [this.params = const <String, Object>{}]);

  final String code;
  final Map<String, Object> params;

  @override
  String toString() => 'UiMessage($code, $params)';

  @override
  bool operator ==(Object other) =>
      other is UiMessage &&
      other.code == code &&
      other.params.length == params.length;

  @override
  int get hashCode => Object.hash(code, params.length);
}

String describeUiMessage(AppLocalizations l10n, UiMessage message) {
  switch (message.code) {
    case 'vaultFileUnreadable':
      return l10n.vaultFileUnreadable;
    case 'passphraseRequiredBrowser':
      return l10n.passphraseRequiredBrowser;
    case 'vaultCreateFailed':
      return l10n.vaultCreateFailed;
    case 'fileOpenFailed':
      return l10n.fileOpenFailed;
    case 'fileSaveFailed':
      return l10n.fileSaveFailed;
    case 'unlockFirst':
      return l10n.unlockFirst;
    case 'setPinOrPasswordFirst':
      return l10n.setPinOrPasswordFirst;
    case 'deviceNoHardwareKey':
      return l10n.deviceNoHardwareKey;
    case 'touchCurrentHardwareKey':
      return l10n.touchCurrentHardwareKey;
    case 'passphraseMismatch':
      return l10n.passphraseMismatch;
    case 'hardwareKeyNotRead':
      return l10n.hardwareKeyNotRead;
    case 'hardwareKeyTouch':
      return l10n.hardwareKeyTouch;
    case 'noHardwareEnrolled':
      return l10n.noHardwareEnrolled;
    case 'typeEraseConfirm':
      return l10n.typeEraseConfirm;
    case 'vaultMissing':
      return l10n.vaultMissing;
    case 'currentPassphraseMismatch':
      return l10n.currentPassphraseMismatch;
    case 'browserVaultNeedsPassphrase':
      return l10n.browserVaultNeedsPassphrase;
    case 'noPassphraseSet':
      return l10n.noPassphraseSet;
    case 'removeHardwareFirst':
      return l10n.removeHardwareFirst;
    case 'setVaultPinFirst':
      return l10n.setVaultPinFirst;
    case 'duressPinLength':
      return l10n.duressPinLength;
    case 'duressPinDifferent':
      return l10n.duressPinDifferent;
    case 'duressPinAlreadySet':
      return l10n.duressPinAlreadySet;
    case 'setPinBeforeDisguise':
      return l10n.setPinBeforeDisguise;
    case 'calculatorNeedsNumericPin':
      return l10n.calculatorNeedsNumericPin;
    case 'pinLength':
      return l10n.setupPinLength;
    case 'passwordLengthError':
      return l10n.passwordLengthError;
    case 'saveFailedKeepsMemory':
      return l10n.saveFailedKeepsMemory;
    case 'vaultKeyMissing':
      return l10n.vaultKeyMissing;
    case 'vaultUnreadableRestore':
      return l10n.vaultUnreadableRestore;
    case 'importTooMany':
      return l10n.importTooMany;
    case 'importUnreadable':
      return l10n.importUnreadable;
    case 'importFileTooLarge':
      return l10n.importFileTooLarge;
    case 'importNeedsHardwareKey':
      return l10n.importNeedsHardwareKey;
    case 'importWrongPassword':
      return l10n.importWrongPassword;
    case 'importFileEmpty':
      return l10n.importFileEmpty;
    case 'importImageTooLarge':
      return l10n.importImageTooLarge;
    case 'importNoQr':
      return l10n.importNoQr;
    case 'importQrNotAccount':
      return l10n.importQrNotAccount;
    case 'importBackupNoAccounts':
      return l10n.importBackupNoAccounts;
    case 'importFormatUnsupported':
      return l10n.importFormatUnsupported;
    case 'importNoLinks':
      return l10n.importNoLinks;
    case 'importNoAccounts':
      return l10n.importNoAccounts;
    case 'importMigrationNoData':
      return l10n.importMigrationNoData;
    case 'importNotOtpauth':
      return l10n.importNotOtpauth;
    case 'importNoSecret':
      return l10n.importNoSecret;
    case 'importMigrationNoAccounts':
      return l10n.importMigrationNoAccounts;
    case 'importMigrationNoSecret':
      return l10n.importMigrationNoSecret;
    case 'importAegisIncomplete':
      return l10n.importAegisIncomplete;
    case 'importAegisNoSlot':
      return l10n.importAegisNoSlot;
    case 'importAegisUnsupported':
      return l10n.importAegisUnsupported;
    case 'importAegisNoAccounts':
      return l10n.importAegisNoAccounts;
    case 'importTwofasIncomplete':
      return l10n.importTwofasIncomplete;
    case 'importTwofasNoAccounts':
      return l10n.importTwofasNoAccounts;
    case 'importBitwardenLocked':
      return l10n.importBitwardenLocked;
    case 'importBitwardenUnsupported':
      return l10n.importBitwardenUnsupported;
    case 'importBitwardenUnknownKdf':
      return l10n.importBitwardenUnknownKdf;
    case 'importBitwardenIncomplete':
      return l10n.importBitwardenIncomplete;
    case 'importBitwardenNoCodes':
      return l10n.importBitwardenNoCodes;
    case 'importBitwardenEncType':
      return l10n.importBitwardenEncType;
    case 'importTruncated':
      return l10n.importTruncated;
    case 'importProtonNoAccounts':
      return l10n.importProtonNoAccounts;
    case 'importProtonIncomplete':
      return l10n.importProtonIncomplete;
    case 'importProtonVersion':
      return l10n.importProtonVersion;
    case 'importLinkSkipped':
      return l10n.importLinkSkipped;
  }
  return message.code;
}

extension UiMessageResolve on UiMessage {
  String resolve(AppLocalizations l10n) => describeUiMessage(l10n, this);
}
