import 'dart:async';

import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/alerts.dart';
import 'package:sigilbox/state/vault_controller.dart';

class VaultBridgeHost implements BridgeHost {
  VaultBridgeHost(this.controller);
  final VaultController controller;

  @override
  bool get isUnlocked => controller.session == Session.unlocked;

  // Flutter exposes the app lifecycle but not desktop window focus without a
  // platform plugin, so 'active' comfort treats a resumed app as active even
  // if its window is buried behind others. Documented in docs/bridge.md.
  @override
  bool get appActive => controller.appActive;

  @override
  BridgeConfig get bridgeConfig => controller.bridgeConfig;

  @override
  Future<void> updateBridgeConfig(BridgeConfig config) =>
      controller.updateBridgeConfig(config);

  @override
  Account? bridgeAccount(String id) {
    for (final account in controller.accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  @override
  List<Account> accountsForBridge() => List.unmodifiable(controller.accounts);

  @override
  String? bridgeCodeFor(String id) {
    final account = bridgeAccount(id);
    if (account == null) return null;
    try {
      return codeForAccount(
        account,
        unixSeconds: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  int bridgeValidFor(String id) {
    final account = bridgeAccount(id);
    if (account == null || account.kind == OtpKind.hotp) return 0;
    return remainingSeconds(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      account.period,
    );
  }

  @override
  Future<void> advanceBridgeHotp(String id) => controller.advanceHotp(id);

  @override
  Future<void> saveBridgeAccount(Account account) async {
    await controller.saveAccount(account);
  }

  @override
  bool lanNetworkTrusted(String fingerprint) {
    return controller.syncConfig.networks.any((n) => n.fp == fingerprint);
  }

  @override
  void bridgePromptAlert() {
    if (controller.appActive) return;
    unawaited(
      showAlert(title: 'Sigilbox', body: controller.l10n.browserApprovalAlert),
    );
  }
}
