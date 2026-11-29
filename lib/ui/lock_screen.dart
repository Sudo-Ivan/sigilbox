import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/root_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _password = TextEditingController();
  String _pin = '';
  String? _error;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _password.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    final controller = context.read<VaultController>();
    if (!controller.settings.biometric ||
        !controller.biometricAvailable ||
        controller.hasHardware) {
      return;
    }
    final result = await controller.unlockBiometric();
    if (!mounted || result == UnlockResult.ok) return;
    if (result == UnlockResult.failed && controller.factor == 'none') {
      setState(() => _error = 'Biometrics did not unlock the vault');
    }
  }

  Future<void> _submit() async {
    final controller = context.read<VaultController>();
    final secret = controller.factor == 'password' ? _password.text : _pin;
    var result = await controller.unlock(secret);
    if (!mounted) return;
    if (result == UnlockResult.needsHardware) {
      setState(() => _error = 'Hold the key on the phone or plug it in');
      result = await controller.unlock(secret, touchHardware: true);
      if (!mounted) return;
    }
    if (result == UnlockResult.ok || result == UnlockResult.duress) return;
    setState(() {
      _pin = '';
      _password.clear();
      _error = switch (result) {
        UnlockResult.throttled =>
          'Try again in ${controller.lockoutSeconds} seconds',
        UnlockResult.hardwareUnread => 'Hardware key was not read',
        _ => 'Passphrase did not match',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final lockedOut = controller.lockoutSeconds > 0;
    final pinMode = controller.factor == 'pin' || controller.factor == 'none';
    final biometricOnly = !controller.hasPassphrase;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            const Center(child: BrandMark()),
            const SizedBox(height: 18),
            const Text(
              'Sigilbox',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              lockedOut
                  ? 'Try again in ${controller.lockoutSeconds} seconds'
                  : biometricOnly
                  ? 'Use biometrics to unlock'
                  : 'Enter your passphrase',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mist),
            ),
            const SizedBox(height: 24),
            if (biometricOnly)
              const SizedBox.shrink()
            else if (pinMode) ...[
              PinDots(length: _pin.length),
              const SizedBox(height: 16),
              PinPad(
                enabled: !controller.busy && !lockedOut,
                onDigit: (digit) {
                  if (_pin.length >= 12) return;
                  setState(() => _pin += digit);
                },
                onBackspace: () {
                  if (_pin.isEmpty) return;
                  setState(() => _pin = _pin.substring(0, _pin.length - 1));
                },
                onSubmit: _submit,
              ),
            ] else ...[
              TextField(
                controller: _password,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Password'),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: controller.busy || lockedOut ? null : _submit,
                child: controller.busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Unlock'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.danger),
              ),
            ],
            if (controller.settings.biometric &&
                controller.biometricAvailable &&
                !controller.hasHardware)
              TextButton(
                onPressed: controller.busy ? null : _tryBiometric,
                child: const Text('Use biometrics'),
              ),
          ],
        ),
      ),
    );
  }
}
