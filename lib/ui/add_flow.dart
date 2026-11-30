import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/account_form_screen.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/layout.dart';
import 'package:sigilbox/ui/scan_screen.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';
import 'package:sigilbox/ui/widgets/option_card.dart';
import 'package:sigilbox/ui/widgets/popup.dart';

class AddChoice {
  const AddChoice(this.value, this.icon, this.title, this.line);

  final String value;
  final IconData icon;
  final String title;
  final String line;
}

List<AddChoice> addChoices() => [
  if (PlatformGuard.supportsCamera)
    const AddChoice(
      'scan',
      Icons.qr_code_scanner,
      'Scan QR',
      'Point the camera at a setup code',
    ),
  const AddChoice(
    'paste',
    Icons.content_paste,
    'Paste a link',
    'Use an otpauth link from the clipboard',
  ),
  const AddChoice(
    'manual',
    Icons.edit_outlined,
    'Enter manually',
    'Type the secret and details yourself',
  ),
  const AddChoice(
    'file',
    Icons.file_open_outlined,
    'Import a file',
    'Bring accounts in from another app',
  ),
  const AddChoice(
    'qrimage',
    Icons.image_outlined,
    'Import a QR image',
    'Read setup codes from a screenshot or photo',
  ),
  const AddChoice(
    'steam',
    Icons.shield_outlined,
    'Set up Steam Guard',
    'Move a Steam authenticator here',
  ),
];

List<PopupEntry> addPopupEntries() => [
  for (final choice in addChoices())
    PopupEntry(value: choice.value, label: choice.title, icon: choice.icon),
];

Future<void> runAddChoice(BuildContext context, String choice) async {
  final controller = context.read<VaultController>();
  if (choice == 'steam') {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SteamFlowScreen()),
    );
    return;
  }
  if (choice == 'manual') {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountFormScreen()),
    );
    return;
  }
  if (choice == 'scan') {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (raw == null || !context.mounted) return;
    final batch = await parsePasted(context, controller, raw);
    if (batch == null || !context.mounted) return;
    await commitImport(context, controller, batch);
    return;
  }
  if (choice == 'paste') {
    final text = await promptText(
      context: context,
      title: 'Paste a link',
      label: 'otpauth link',
      obscure: false,
    );
    if (text == null || !context.mounted) return;
    final batch = await parsePasted(context, controller, text);
    if (batch == null || !context.mounted) return;
    await commitImport(context, controller, batch);
    return;
  }
  final batch = await pickImport(
    context,
    controller,
    imageOnly: choice == 'qrimage',
  );
  if (batch == null || !context.mounted) return;
  await commitImport(context, controller, batch);
}

Future<void> openAddFlow(BuildContext context) async {
  if (isWide(context)) {
    final choice = await showAnchoredPopup<String>(context, addPopupEntries());
    if (choice == null || !context.mounted) return;
    await runAddChoice(context, choice);
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AddAccountPage()),
  );
}

class AddAccountPage extends StatelessWidget {
  const AddAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            for (final choice in addChoices())
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OptionCard(
                  icon: choice.icon,
                  title: choice.title,
                  line: choice.line,
                  onTap: () async {
                    Navigator.pop(context);
                    await runAddChoice(context, choice.value);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
