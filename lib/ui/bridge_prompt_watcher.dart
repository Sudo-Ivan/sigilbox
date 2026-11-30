import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/l10n/l10n.dart';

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
      title: link ? context.l10n.brLinkWebsiteQ : context.l10n.brSendCodeQ,
      actions: [
        TextButton(onPressed: _decline, child: Text(context.l10n.brsDecline)),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _approve,
          child: Text(
            link ? context.l10n.brLinkAction : context.l10n.brSendOnce,
          ),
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
