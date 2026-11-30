import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/root_screen.dart';
import 'package:sigilbox/ui/widgets/sigil_art.dart';

class _IntroPage {
  const _IntroPage({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;
}

const _intro = <_IntroPage>[
  _IntroPage(
    title: 'Codes stay here',
    body: 'Sigilbox generates TOTP, HOTP, and Steam Guard codes on this device. Codes stay here. Steam enrollment, confirmations, and QR sign-in contact Steam only when you start them.',
    icon: Icons.phonelink_lock_outlined,
  ),
  _IntroPage(
    title: 'Add an account your way',
    body: 'Scan a QR code, paste an otpauth link, type a secret, import a backup, or enroll Steam Guard on the phone or desktop app.',
    icon: Icons.qr_code_2,
  ),
  _IntroPage(
    title: 'The vault is sealed',
    body: 'Secrets sit in an AES-256-GCM vault. A PIN or password wraps the key with Argon2id, and a YubiKey can be required as well. Android blocks screenshots, and copied codes can clear themselves.',
    icon: Icons.enhanced_encryption_outlined,
  ),
];

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.restore = false});

  final bool restore;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  int _step = 0;
  String _factor = 'pin';
  String _pin = '';
  String? _firstPin;
  String? _error;
  List<Account> _pending = const [];

  int get _introCount => widget.restore ? 0 : _intro.length;

  bool get _locking => _step >= _introCount;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() {
      _step = step;
      _error = null;
    });
  }

  Future<void> _submit({required bool skip}) async {
    final controller = context.read<VaultController>();
    String? passphrase;
    String factor = 'none';
    if (!skip) {
      if (_factor == 'pin') {
        if (_firstPin == null) {
          if (!RegExp(r'^\d{6,12}$').hasMatch(_pin)) {
            setState(() => _error = 'PIN must be 6 to 12 digits');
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
    final error = await controller.create(
      passphrase: passphrase,
      factor: factor,
      accounts: _pending,
    );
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
    return Scaffold(
      body: SafeArea(
        child: PageFrame(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      const Positioned(
                        top: -40,
                        left: 0,
                        right: 0,
                        child: Center(child: HeroGlow(size: 360)),
                      ),
                      _locking ? _lock(controller) : _story(),
                    ],
                  ),
                ),
                if (!widget.restore) ...[
                  const SizedBox(height: 12),
                  _Dots(
                    count: _introCount + 1,
                    index: _step.clamp(0, _introCount),
                  ),
                ],
                if (!_locking) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _go(_step + 1),
                      child: const Text('Next'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _go(_introCount),
                    child: const Text('Set a lock'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _story() {
    final palette = context.palette;
    final page = _intro[_step];
    return ListView(
      children: [
        if (_step > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _go(_step - 1),
              child: const Text('Back'),
            ),
          )
        else
          const SizedBox(height: 48),
        const SizedBox(height: 12),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SigilArt(size: 96, glow: false),
                Icon(page.icon, size: 34, color: palette.accent),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          page.title,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Text(page.body),
      ],
    );
  }

  Widget _lock(VaultController controller) {
    final palette = context.palette;
    final pinMode = _factor == 'pin';
    return ListView(
      children: [
        if (!widget.restore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: controller.busy ? null : () => _go(_introCount - 1),
              child: const Text('Back'),
            ),
          )
        else
          const SizedBox(height: 28),
        const Center(child: BrandMark()),
        const SizedBox(height: 18),
        Text(
          widget.restore ? 'Start again' : 'Choose a lock',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.restore
              ? 'Import a backup or a seed file, then choose a new lock. This device no longer has a readable vault.'
              : 'A PIN is 6 to 12 digits. A password is at least 8 characters. You can skip this on a phone or desktop. A browser vault always needs a passphrase.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'pin', label: Text('PIN')),
            ButtonSegment(value: 'password', label: Text('Password')),
          ],
          selected: {_factor},
          onSelectionChanged: controller.busy
              ? null
              : (value) => setState(() {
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
            style: TextStyle(color: palette.mist),
          ),
          const SizedBox(height: 8),
          Text(
            'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.mist, fontSize: 12),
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
            onClear: () => setState(() => _pin = ''),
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
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create vault'),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.danger),
          ),
        ],
        if (_pending.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            '${_pending.length} accounts ready to import',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.mist),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: controller.busy ? null : _import,
          child: const Text('Import a backup or export'),
        ),
        if (!controller.webNeedsPassphrase)
          TextButton(
            onPressed: controller.busy ? null : () => _submit(skip: true),
            child: const Text('Skip for now'),
          ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: i == index ? 18 : 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: i == index ? palette.accent : palette.line,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}
