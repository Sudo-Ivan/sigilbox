import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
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

import 'package:sigilbox/ui/bridge_pairing_screen.dart';
export 'package:sigilbox/ui/bridge_pairing_screen.dart';
export 'package:sigilbox/ui/bridge_prompt_watcher.dart';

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
        body: context.l10n.brTurnOnBody,
        confirm: context.l10n.synTurnOn,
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
            decoration: InputDecoration(labelText: context.l10n.brPortHint),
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
      title: context.l10n.brWhenMayGetCodes(browser.name),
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
      title: context.l10n.brForgetBrowserQ(browser.name),
      body: context.l10n.brBrowserUnpairedBody,
      confirm: context.l10n.brsForget,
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
                    context.l10n.brBridgeIntroBody,
                    style: TextStyle(color: palette.mist, fontSize: 13),
                  ),
                ),
                SwitchListTile(
                  title: Text(context.l10n.brsBrowserBridge),
                  subtitle: Text(
                    config.enabled ? context.l10n.on : context.l10n.off,
                  ),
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
                          ? context.l10n.brRelaySetAddressFirst
                          : context.l10n.brThroughRelayUrl(config.relayUrl),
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
                      config.relayUrl.isEmpty
                          ? context.l10n.brNotSet
                          : config.relayUrl,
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
