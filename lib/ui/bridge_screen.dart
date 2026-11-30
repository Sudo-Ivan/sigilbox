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
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

String comfortLabel(AppLocalizations l10n, Comfort comfort) {
  switch (comfort) {
    case Comfort.ask:
      return l10n.comfortAsk;
    case Comfort.active:
      return l10n.comfortActive;
    case Comfort.unlocked:
      return l10n.comfortUnlocked;
  }
}

String comfortSubtitle(AppLocalizations l10n, Comfort comfort) {
  switch (comfort) {
    case Comfort.ask:
      return l10n.comfortAskSub;
    case Comfort.active:
      return l10n.comfortActiveSub;
    case Comfort.unlocked:
      return l10n.comfortUnlockedSub;
  }
}

/// Maps an audit result code to its localized display text.
String bridgeAuditText(AppLocalizations l10n, String code) {
  switch (code) {
    case 'codeServed':
      return l10n.brAuditCodeServed;
    case 'linkDenied':
      return l10n.brAuditLinkDenied;
    case 'linked':
      return l10n.brAuditLinked;
    case 'denied.locked':
      return l10n.brAuditDeniedLocked;
    case 'denied.declined':
      return l10n.brAuditDeniedDeclined;
    case 'denied.inactive':
      return l10n.brAuditDeniedInactive;
    case 'denied.unlinked':
      return l10n.brAuditDeniedUnlinked;
    case 'denied.rate':
      return l10n.brAuditDeniedRate;
    case 'denied.unsupported':
      return l10n.brAuditDeniedUnsupported;
  }
  return code;
}

class BridgeScreen extends StatelessWidget {
  const BridgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.brsBrowserExtension)),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              context.l10n.brsTheBrowserBridgeNeedsA,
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
        title: context.l10n.brTurnOnBridge,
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
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final port = int.tryParse(field.text.trim()) ?? 0;
              Navigator.pop(context, port);
            },
            child: Text(context.l10n.save),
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
          title: context.l10n.brRelayAddress,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancel),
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
              child: Text(context.l10n.save),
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
      label: (c) => comfortLabel(context.l10n, c),
      subtitle: (c) => comfortSubtitle(context.l10n, c),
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
      appBar: AppBar(title: Text(context.l10n.brsBrowserExtension)),
      body: PageFrame(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: context.l10n.brsBrowserExtension,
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
                  title: Text(context.l10n.brsBrowserBridge),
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
                    title: Text(context.l10n.brsLocal),
                    subtitle: Text(context.l10n.brsBrowsersOnThisDeviceReach),
                    value: config.local,
                    onChanged: (value) => controller.updateBridgeConfig(
                      config.copyWith(local: value),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.brsTrustedNetworks),
                    subtitle: Text(context.l10n.brsBrowsersOnYourTrustedSync),
                    value: config.lan,
                    onChanged: (value) => controller.updateBridgeConfig(
                      config.copyWith(lan: value),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.brsRelay),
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
                    title: Text(context.l10n.brsRelayAddress),
                    subtitle: Text(
                      config.relayUrl.isEmpty ? 'Not set' : config.relayUrl,
                    ),
                    onTap: () => _editRelayUrl(context),
                  ),
                  ListTile(
                    title: Text(context.l10n.brsPort),
                    subtitle: Text('${config.port}'),
                    onTap: () => _editPort(context),
                  ),
                  if (service.lastError != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        service.lastError!.resolve(context.l10n),
                        style: TextStyle(color: palette.danger),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: context.l10n.brPairedBrowsers,
                icon: Icons.phonelink_outlined,
                children: [
                  ListTile(
                    leading: const Icon(Icons.add_link),
                    title: Text(context.l10n.brsPairABrowser),
                    subtitle: Text(context.l10n.brsSixWordsOrAQr),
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
                      subtitle: Text(
                        comfortLabel(context.l10n, browser.comfort),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.l10n.brsForget,
                        onPressed: () => _forget(context, browser),
                      ),
                      onTap: () => _pickComfort(context, browser),
                    ),
                  if (config.browsers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        context.l10n.brsNoBrowsersPairedYet,
                        style: TextStyle(color: palette.mist, fontSize: 13),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: context.l10n.brRecentRequests,
                icon: Icons.history,
                children: [
                  if (service.audit.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        context.l10n.brsNothingYetRequestsShowHere,
                        style: TextStyle(color: palette.mist, fontSize: 13),
                      ),
                    ),
                  for (final entry in service.audit)
                    ListTile(
                      dense: true,
                      title: Text(
                        context.l10n.brAuditLine(
                          entry.host,
                          bridgeAuditText(context.l10n, entry.result),
                        ),
                      ),
                      subtitle: Text(
                        context.l10n.brAuditSub(
                          entry.browserName,
                          _auditTime(entry.time),
                        ),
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
        appBar: AppBar(title: Text(context.l10n.brsPairABrowser)),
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
                        label: context.l10n.wordNumber(i + 1),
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
                    context.l10n.brsDoesThisNumberMatchIn,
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
                  Center(
                    child: Text(
                      context.l10n.pairingWith(handle!.peerName ?? ''),
                    ),
                  ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => handle?.confirm(false),
                      child: Text(context.l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => handle?.confirm(true),
                      child: Text(context.l10n.synNumbersMatch),
                    ),
                  ],
                ),
              ],
              if (_stage == 'done')
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(context.l10n.brsPairedTheBrowserCanNow),
                  ),
                ),
              if (_stage == 'error')
                Center(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(context.l10n.brsPairingDidNotFinishTry),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l10n.close),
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
      unawaited(_showDialog(prompt));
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
    if (_service?.pendingPrompt == prompt) prompt.decline();
    if (mounted && _shown == prompt) _shown = null;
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
  bool _acted = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      widget.prompt.decision.then((_) {
        if (!mounted || _acted) return;
        Navigator.pop(context);
      }),
    );
  }

  void _approve() {
    _acted = true;
    widget.prompt.approve(_accountId);
    Navigator.pop(context);
  }

  void _decline() {
    _acted = true;
    widget.prompt.decline();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prompt = widget.prompt;
    final link = prompt.kind == BridgePromptKind.link;
    return AppDialogFrame(
      title: link ? 'Link a website?' : 'Send a code?',
      actions: [
        TextButton(onPressed: _decline, child: Text(context.l10n.brsDecline)),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _approve,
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
                  ? context.l10n.brWantsLink(prompt.browserName)
                  : context.l10n.brAsksCode(prompt.browserName),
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
                  context.l10n.brsThisHostNameIsShown,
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
              Text(context.l10n.promptAccount(prompt.accountLabel)),
            if (!link) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.brsOnlyTheCurrentCodeIs,
                style: TextStyle(color: palette.mist, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
