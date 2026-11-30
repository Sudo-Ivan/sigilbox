import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/ui/widgets/pick_option.dart';
import 'package:sigilbox/ui/widgets/section_card.dart';

String comfortLabel(Comfort comfort) {
  switch (comfort) {
    case Comfort.ask:
      return 'Ask every time';
    case Comfort.active:
      return 'Only while Sigilbox is open and active';
    case Comfort.unlocked:
      return 'Whenever the vault is unlocked';
  }
}

String comfortSubtitle(Comfort comfort) {
  switch (comfort) {
    case Comfort.ask:
      return 'Every code request shows an approval prompt here';
    case Comfort.active:
      return 'Linked sites are answered automatically while the app is in front';
    case Comfort.unlocked:
      return 'Linked sites are answered even in the background. Only use this for a browser you fully trust';
  }
}

class BridgeScreen extends StatelessWidget {
  const BridgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Browser extension')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'The browser bridge needs a local server, which the web build cannot run. Use the desktop or mobile app.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final controller = context.watch<VaultController>();
    final service = controller.bridgeService;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) =>
          _BridgeBody(controller: controller, service: service),
    );
  }
}

class _BridgeBody extends StatelessWidget {
  const _BridgeBody({required this.controller, required this.service});

  final VaultController controller;
  final BridgeService service;

  Future<void> _toggleEnabled(BuildContext context, bool value) async {
    if (value) {
      final sure = await confirmDialog(
        context,
        title: 'Turn on the browser bridge?',
        body: 'A paired browser extension can then ask this app for codes of accounts you link to a website. Only a code for a linked site ever leaves the app, to a browser you paired, inside an encrypted channel. Nothing else is shared.',
        confirm: 'Turn on',
      );
      if (sure != true) return;
    }
    final config = controller.bridgeConfig;
    await controller.updateBridgeConfig(config.copyWith(enabled: value));
    if (value) unawaited(service.start());
  }

  Future<void> _editPort(BuildContext context) async {
    final config = controller.bridgeConfig;
    final field = TextEditingController(text: '${config.port}');
    final result = await showAppDialog<int>(
      context: context,
      maxWidth: 400,
      child: AppDialogFrame(
        title: 'Port',
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final port = int.tryParse(field.text.trim()) ?? 0;
              Navigator.pop(context, port);
            },
            child: const Text('Save'),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: field,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '1024 to 65535, default 47892',
            ),
            autofocus: true,
          ),
        ),
      ),
    );
    if (result == null) return;
    if (result < 1024 || result > 65535) return;
    await controller.updateBridgeConfig(config.copyWith(port: result));
  }

  Future<void> _editRelayUrl(BuildContext context) async {
    final config = controller.bridgeConfig;
    final field = TextEditingController(text: config.relayUrl);
    String? error;
    final result = await showAppDialog<String>(
      context: context,
      maxWidth: 440,
      child: StatefulBuilder(
        builder: (context, setState) => AppDialogFrame(
          title: 'Relay address',
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final problem = validateRelayUrl(field.text);
                if (problem != null) {
                  setState(() => error = problem);
                  return;
                }
                Navigator.pop(context, field.text.trim());
              },
              child: const Text('Save'),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: field,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'wss://relay.example.com',
                errorText: error,
              ),
              autofocus: true,
            ),
          ),
        ),
      ),
    );
    if (result == null) return;
    await controller.updateBridgeConfig(config.copyWith(relayUrl: result));
  }

  Future<void> _pair(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const BridgePairingScreen()),
    );
  }

  Future<void> _pickComfort(BuildContext context, PairedBrowser browser) async {
    final picked = await pickOption<Comfort>(
      context: context,
      title: 'When may ${browser.name} get codes?',
      values: Comfort.values,
      current: browser.comfort,
      label: comfortLabel,
      subtitle: comfortSubtitle,
    );
    if (picked == null) return;
    await service.setComfort(browser.id, picked);
  }

  Future<void> _forget(BuildContext context, PairedBrowser browser) async {
    final sure = await confirmDialog(
      context,
      title: 'Forget ${browser.name}?',
      body: 'The browser is unpaired immediately and must pair again to ask for codes.',
      confirm: 'Forget',
    );
    if (sure == true) await service.forgetBrowser(browser.id);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final config = controller.bridgeConfig;
    return Scaffold(
      appBar: AppBar(title: const Text('Browser extension')),
      body: PageFrame(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: 'Browser extension',
              icon: Icons.extension_outlined,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'The Sigilbox browser extension can ask this app for the current code of an account you linked to a website. Only a code for a linked site ever leaves the app, only to a browser you paired, inside an encrypted channel. Secrets, accounts and websites are never sent.',
                    style: TextStyle(color: palette.mist, fontSize: 13),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Browser bridge'),
                  subtitle: Text(config.enabled ? 'On' : 'Off'),
                  value: config.enabled,
                  onChanged: (value) => _toggleEnabled(context, value),
                ),
              ],
            ),
            if (config.enabled) ...[
              const SizedBox(height: 14),
              SectionCard(
                title: 'Transports',
                icon: Icons.settings_input_antenna_outlined,
                children: [
                  SwitchListTile(
                    title: const Text('Local'),
                    subtitle: const Text(
                      'Browsers on this device reach the app at 127.0.0.1',
                    ),
                    value: config.local,
                    onChanged: (value) => controller.updateBridgeConfig(
                      config.copyWith(local: value),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Trusted networks'),
                    subtitle: const Text(
                      'Browsers on your trusted sync networks can reach the app. Never on cellular or VPN',
                    ),
                    value: config.lan,
                    onChanged: (value) => controller.updateBridgeConfig(
                      config.copyWith(lan: value),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Relay'),
                    subtitle: Text(
                      config.relayUrl.isEmpty
                          ? 'Through a relay server you host. Set the address first'
                          : 'Through ${config.relayUrl}',
                    ),
                    value: config.relay,
                    onChanged: config.relayUrl.isEmpty && !config.relay
                        ? null
                        : (value) => controller.updateBridgeConfig(
                            config.copyWith(relay: value),
                          ),
                  ),
                  ListTile(
                    title: const Text('Relay address'),
                    subtitle: Text(
                      config.relayUrl.isEmpty ? 'Not set' : config.relayUrl,
                    ),
                    onTap: () => _editRelayUrl(context),
                  ),
                  ListTile(
                    title: const Text('Port'),
                    subtitle: Text('${config.port}'),
                    onTap: () => _editPort(context),
                  ),
                  if (service.lastError.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        service.lastError,
                        style: TextStyle(color: palette.danger),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: 'Paired browsers',
                icon: Icons.phonelink_outlined,
                children: [
                  ListTile(
                    leading: const Icon(Icons.add_link),
                    title: const Text('Pair a browser'),
                    subtitle: const Text('Six words or a QR code, works once'),
                    onTap: service.pairing == null
                        ? () => _pair(context)
                        : null,
                  ),
                  for (final browser in config.browsers)
                    ListTile(
                      leading: Icon(
                        browser.browser == 'firefox'
                            ? Icons.language
                            : Icons.public,
                      ),
                      title: Text(
                        browser.name.isEmpty ? 'Browser' : browser.name,
                      ),
                      subtitle: Text(comfortLabel(browser.comfort)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Forget',
                        onPressed: () => _forget(context, browser),
                      ),
                      onTap: () => _pickComfort(context, browser),
                    ),
                  if (config.browsers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        'No browsers paired yet',
                        style: TextStyle(color: palette.mist, fontSize: 13),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: 'Recent requests',
                icon: Icons.history,
                children: [
                  if (service.audit.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        'Nothing yet. Requests show here while the app runs.',
                        style: TextStyle(color: palette.mist, fontSize: 13),
                      ),
                    ),
                  for (final entry in service.audit)
                    ListTile(
                      dense: true,
                      title: Text('${entry.host} · ${entry.result}'),
                      subtitle: Text(
                        '${entry.browserName} · ${_auditTime(entry.time)}',
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _auditTime(int time) {
    final at = DateTime.fromMillisecondsSinceEpoch(time);
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class BridgePairingScreen extends StatefulWidget {
  const BridgePairingScreen({super.key});

  @override
  State<BridgePairingScreen> createState() => _BridgePairingScreenState();
}

class _BridgePairingScreenState extends State<BridgePairingScreen> {
  BridgePairingOffer? _handle;
  StreamSubscription<BridgePairingEvent>? _sub;
  String _stage = 'show';
  Timer? _ticker;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_begin());
  }

  Future<void> _begin() async {
    final service = context.read<VaultController>().bridgeService;
    try {
      final handle = await service.hostPairing();
      if (!mounted) {
        unawaited(handle.cancel());
        return;
      }
      _handle = handle;
      _secondsLeft =
          ((handle.expiresAt - DateTime.now().millisecondsSinceEpoch) / 1000)
              .ceil();
      _sub = handle.events.listen((event) {
        if (!mounted) return;
        setState(() {
          switch (event.type) {
            case BridgePairingEventType.connected:
              _stage = 'confirm';
            case BridgePairingEventType.succeeded:
              _stage = 'done';
              unawaited(_closeSoon());
            case BridgePairingEventType.failed:
            case BridgePairingEventType.expired:
              _stage = 'error';
          }
        });
      });
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _secondsLeft =
              ((handle.expiresAt - DateTime.now().millisecondsSinceEpoch) /
                      1000)
                  .ceil();
        });
      });
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _stage = 'error');
    }
  }

  Future<void> _closeSoon() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_sub?.cancel());
    if (_stage != 'done') unawaited(_handle?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final handle = _handle;
    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pair a browser')),
        body: PageFrame(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (_stage == 'show' && handle != null) ...[
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.paper,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: palette.line),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: QrImageView(data: handle.qrPayload, size: 220),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < handle.words.length; i++)
                      Semantics(
                        label: 'word ${i + 1}',
                        child: Chip(label: Text(handle.words[i])),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Enter these in the extension. Expires in ${_secondsLeft}s. The code works once.',
                    style: TextStyle(color: palette.mist),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else if (_stage == 'show')
                const Center(child: CircularProgressIndicator()),
              if (_stage == 'confirm') ...[
                Center(
                  child: Text(
                    'Does this number match in the extension?',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    handle?.confirmationNumber ?? '----',
                    style: const TextStyle(fontSize: 48, letterSpacing: 8),
                  ),
                ),
                if ((handle?.peerName ?? '').isNotEmpty)
                  Center(child: Text('with ${handle!.peerName}')),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => handle?.confirm(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => handle?.confirm(true),
                      child: const Text('Numbers match'),
                    ),
                  ],
                ),
              ],
              if (_stage == 'done')
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Paired. The browser can now ask for codes.'),
                  ),
                ),
              if (_stage == 'error')
                Center(
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Pairing did not finish. Try again.'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Watches the bridge service and shows approval prompts from anywhere in
// the app. Lives in the root stack next to RootScreen.
class BridgePromptWatcher extends StatefulWidget {
  const BridgePromptWatcher({super.key});

  @override
  State<BridgePromptWatcher> createState() => _BridgePromptWatcherState();
}

class _BridgePromptWatcherState extends State<BridgePromptWatcher> {
  BridgeService? _service;
  BridgePrompt? _shown;
  bool _dialogOpen = false;

  void _attach(VaultController controller) {
    final service = controller.bridgeServiceOrNull;
    if (service == _service) return;
    _service?.removeListener(_onChange);
    _service = service;
    _service?.addListener(_onChange);
  }

  void _onChange() {
    final prompt = _service?.pendingPrompt;
    if (prompt != null && prompt != _shown && mounted) {
      _shown = prompt;
      _dialogOpen = true;
      unawaited(_showDialog(prompt));
    } else if (prompt == null && _dialogOpen && mounted) {
      _dialogOpen = false;
      Navigator.of(context, rootNavigator: true).maybePop();
    }
  }

  Future<void> _showDialog(BridgePrompt prompt) async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    await showAppDialog<void>(
      context: context,
      maxWidth: 480,
      child: _PromptDialog(prompt: prompt),
    );
    if (mounted) {
      _dialogOpen = false;
      if (_shown == prompt) _shown = null;
    }
  }

  @override
  void dispose() {
    _service?.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    _attach(controller);
    return const SizedBox.shrink();
  }
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({required this.prompt});

  final BridgePrompt prompt;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late String _accountId = widget.prompt.accountId;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prompt = widget.prompt;
    final link = prompt.kind == BridgePromptKind.link;
    return AppDialogFrame(
      title: link ? 'Link a website?' : 'Send a code?',
      actions: [
        TextButton(
          onPressed: () {
            prompt.decline();
            Navigator.pop(context);
          },
          child: const Text('Decline'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () {
            prompt.approve(_accountId);
            Navigator.pop(context);
          },
          child: Text(link ? 'Link' : 'Send once'),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              link
                  ? '${prompt.browserName} wants to link this account to:'
                  : '${prompt.browserName} asks for the current code for use on:',
              style: TextStyle(color: palette.mist),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.raised,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.line),
              ),
              child: Text(
                prompt.host,
                style: const TextStyle(fontSize: 16, letterSpacing: 0.4),
              ),
            ),
            if (prompt.lookalike)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'This host name is shown as punycode because it contains characters that can imitate other letters. Check it carefully.',
                  style: TextStyle(color: palette.danger, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            if (link && prompt.candidates.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                decoration: const InputDecoration(labelText: 'Account'),
                items: [
                  for (final candidate in prompt.candidates)
                    DropdownMenuItem(
                      value: candidate.id,
                      child: Text(
                        candidate.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _accountId = value);
                },
              )
            else
              Text('Account: ${prompt.accountLabel}'),
            if (!link) ...[
              const SizedBox(height: 8),
              Text(
                'Only the current code is sent, inside the encrypted channel. The secret never leaves the vault.',
                style: TextStyle(color: palette.mist, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
