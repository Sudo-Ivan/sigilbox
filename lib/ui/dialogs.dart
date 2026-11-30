import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/import/formats.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

Future<String?> promptText({
  required BuildContext context,
  required String title,
  required String label,
  bool obscure = true,
  String? confirmLabel,
  int minLength = 1,
  String? note,
}) {
  return showAppDialog<String>(
    context: context,
    child: _PromptDialog(
      title: title,
      label: label,
      obscure: obscure,
      confirmLabel: confirmLabel,
      minLength: minLength,
      note: note,
    ),
  );
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.label,
    required this.obscure,
    required this.confirmLabel,
    required this.minLength,
    this.note,
  });

  final String title;
  final String label;
  final bool obscure;
  final String? confirmLabel;
  final int minLength;
  final String? note;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.length >= widget.minLength) Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppDialogFrame(
      title: widget.title,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel ?? context.l10n.continueButton),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              obscureText: widget.obscure,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(labelText: widget.label),
              onSubmitted: (_) => _submit(),
            ),
            if (widget.note != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.note!,
                style: TextStyle(fontSize: 12, color: palette.mist),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> _confirmImport(BuildContext context) async {
  final palette = context.palette;
  final go = await showAppDialog<bool>(
    context: context,
    child: AppDialogFrame(
      title: context.l10n.importAccountsTitle,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.l10n.chooseFile),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.importPickFileBody,
              style: TextStyle(color: palette.mist),
            ),
            const SizedBox(height: 8),
            ExpansionTile(
              title: Text(context.l10n.supportedFormats),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              children: [
                for (final line in supportedImportApps(context.l10n))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('  •  ', style: TextStyle(color: palette.mist)),
                        Expanded(
                          child: Text(
                            line,
                            style: TextStyle(color: palette.mist, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return go == true;
}

Future<ImportBatch?> pickImport(
  BuildContext context,
  VaultController controller, {
  bool imageOnly = false,
}) async {
  if (!await _confirmImport(context)) return null;
  if (!context.mounted) return null;
  final bytes = await controller.pickFile(imageOnly: imageOnly);
  if (bytes == null) {
    final error = controller.fileError;
    controller.fileError = null;
    if (error != null && context.mounted) {
      _toast(context, error.resolve(context.l10n));
    }
    return null;
  }
  if (!context.mounted) return null;
  return _parse(context, controller, bytes);
}

Future<ImportBatch?> parsePasted(
  BuildContext context,
  VaultController controller,
  String text,
) {
  return _parse(
    context,
    controller,
    Uint8List.fromList(utf8.encode(text.trim())),
  );
}

Future<ImportBatch?> _parse(
  BuildContext context,
  VaultController controller,
  Uint8List bytes,
) async {
  try {
    return await controller.readImport(bytes);
  } on BackupPasswordRequired catch (needed) {
    if (!context.mounted) return null;
    final password = await promptText(
      context: context,
      title: needed.app != null
          ? context.l10n.enterBackupPasswordFor(needed.app!)
          : context.l10n.backupPassword,
      label: context.l10n.password,
      minLength: 1,
    );
    if (password == null || !context.mounted) return null;
    try {
      return await controller.readImport(bytes, password: password);
    } on ImportException catch (error) {
      if (context.mounted) _toast(context, error.message.resolve(context.l10n));
      return null;
    }
  } on ImportException catch (error) {
    if (context.mounted) _toast(context, error.message.resolve(context.l10n));
    return null;
  } on FormatException {
    if (context.mounted) _toast(context, context.l10n.importFileUnreadable);
    return null;
  } catch (_) {
    if (context.mounted) _toast(context, context.l10n.importFileUnreadable);
    return null;
  }
}

Future<void> commitImport(
  BuildContext context,
  VaultController controller,
  ImportBatch batch,
) async {
  final palette = context.palette;
  final replace = await showAppDialog<bool>(
    context: context,
    child: AppDialogFrame(
      title: context.l10n.accountsCount(batch.accounts.length),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.add),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.l10n.replace),
        ),
      ],
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Text(
          context.l10n.importAccountsBody,
          style: TextStyle(color: palette.mist),
        ),
      ),
    ),
  );
  if (replace == null || !context.mounted) return;
  await controller.commitImport(batch.accounts, replace: replace);
  if (!context.mounted) return;
  if (batch.notes.isEmpty) {
    _toast(context, context.l10n.importFinished);
  } else {
    _toast(context, context.l10n.importFinishedWithSkipped(batch.notes.length));
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

VaultController vaultOf(BuildContext context) =>
    context.read<VaultController>();
