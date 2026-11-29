import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/root_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.restore = false});

  final bool restore;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _factor = 'pin';
  String _pin = '';
  String? _firstPin;
  String? _error;
  List<Account> _pending = const [];

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool skip}) async {
    final controller = context.read<VaultController>();
    String? passphrase;
    String factor = 'none';
    if (!skip) {
      if (_factor == 'pin') {
        if (_firstPin == null) {
          if (!RegExp(r'^\d{4,12}$').hasMatch(_pin)) {
            setState(() => _error = 'PIN must be 4 to 12 digits');
            return;
          }
          setState(() {
            _firstPin = _pin;
            _pin = '';
            _error = null;
          });
          return;
        }
        if (_pin != _firstPin) {
          setState(() {
            _error = 'PINs did not match';
            _firstPin = null;
            _pin = '';
          });
          return;
        }
        passphrase = _pin;
        factor = 'pin';
      } else {
        if (_password.text != _confirm.text) {
          setState(() => _error = 'Passwords did not match');
          return;
        }
        passphrase = _password.text;
        factor = 'password';
      }
    }
    final error = await controller.create(passphrase: passphrase, factor: factor, accounts: _pending);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _import() async {
    final controller = context.read<VaultController>();
    final batch = await pickImport(context, controller);
    if (batch == null || !mounted) return;
    setState(() {
      _pending = batch.accounts;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final pinMode = _factor == 'pin';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const Center(child: BrandMark()),
            const SizedBox(height: 18),
            Text('Sigilbox', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'Codes stay on this device. A passphrase wraps the vault key with Argon2id.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pin', label: Text('PIN')),
                ButtonSegment(value: 'password', label: Text('Password')),
              ],
              selected: {_factor},
              onSelectionChanged: (value) => setState(() {
                _factor = value.first;
                _error = null;
                _firstPin = null;
                _pin = '';
              }),
            ),
            const SizedBox(height: 20),
            if (pinMode) ...[
              Text(
                _firstPin == null ? 'Choose a PIN' : 'Enter the PIN again',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mist),
              ),
              const SizedBox(height: 16),
              PinDots(length: _pin.length),
              const SizedBox(height: 16),
              PinPad(
                enabled: !controller.busy,
                onDigit: (digit) {
                  if (_pin.length >= 12) return;
                  setState(() => _pin += digit);
                },
                onBackspace: () {
                  if (_pin.isEmpty) return;
                  setState(() => _pin = _pin.substring(0, _pin.length - 1));
                },
                onSubmit: () => _submit(skip: false),
              ),
            ] else ...[
              TextField(
                controller: _password,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirm,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Confirm password'),
                onSubmitted: (_) => _submit(skip: false),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: controller.busy ? null : () => _submit(skip: false),
                child: controller.busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Create vault'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger)),
            ],
            if (_pending.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('${_pending.length} accounts ready to import', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.mist)),
            ],
            const SizedBox(height: 8),
            TextButton(onPressed: controller.busy ? null : _import, child: const Text('Import a backup or export')),
            if (!controller.webNeedsPassphrase)
              TextButton(onPressed: controller.busy ? null : () => _submit(skip: true), child: const Text('Skip for now')),
          ],
        ),
      ),
    );
  }
}
