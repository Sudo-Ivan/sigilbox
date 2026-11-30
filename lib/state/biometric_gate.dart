import 'dart:async';

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:sigilbox/services/platform_guard.dart';

/// Wraps the platform biometric prompt so probe and authenticate share the
/// same timeout and error handling.
class BiometricGate {
  BiometricGate({
    LocalAuthentication? auth,
    this.authTimeout = const Duration(seconds: 60),
  }) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;
  final Duration authTimeout;

  Future<bool> probe() async {
    if (!PlatformGuard.supportsBiometric) return false;
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth
          .authenticate(
            localizedReason: localizedReason,
            options: const AuthenticationOptions(
              biometricOnly: true,
              stickyAuth: true,
            ),
          )
          .timeout(authTimeout);
    } on PlatformException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}
