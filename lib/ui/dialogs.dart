import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/state/vault_controller.dart';

Future<String?> promptText({
  required BuildContext context,
  required String title,
  required String label,
  bool obscure = true,
  String confirmLabel = 'Continue',
  int minLength = 1,
  String? note,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _PromptDialog(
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
  final String confirmLabel;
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
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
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
            Text(widget.note!, style: const TextStyle(fontSize: 12)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

Future<ImportBatch?> pickImport(
  BuildContext context,
  VaultController controller,
) async {
  final bytes = await controller.pickFile();
  if (bytes == null || !context.mounted) return null;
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
  } on BackupPasswordRequired {
    if (!context.mounted) return null;
    final password = await promptText(
      context: context,
      title: 'Backup password',
      label: 'Password',
      minLength: 8,
    );
    if (password == null || !context.mounted) return null;
    try {
      return await controller.readImport(bytes, password: password);
    } on ImportException catch (error) {
      if (context.mounted) _toast(context, error.message);
      return null;
    }
  } on ImportException catch (error) {
    if (context.mounted) _toast(context, error.message);
    return null;
  } on FormatException {
    if (context.mounted) _toast(context, 'That file could not be read');
    return null;
  }
}

Future<void> commitImport(
  BuildContext context,
  VaultController controller,
  ImportBatch batch,
) async {
  final replace = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('${batch.accounts.length} accounts'),
      content: const Text(
        'Add them to the vault, or replace every account already stored.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Add'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Replace'),
        ),
      ],
    ),
  );
  if (replace == null || !context.mounted) return;
  await controller.commitImport(batch.accounts, replace: replace);
  if (!context.mounted) return;
  final extra = batch.notes.isEmpty ? '' : ' ${batch.notes.first}';
  _toast(context, 'Import finished.$extra');
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

VaultController vaultOf(BuildContext context) =>
    context.read<VaultController>();
