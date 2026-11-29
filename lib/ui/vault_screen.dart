import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/account_form_screen.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/root_screen.dart';
import 'package:sigilbox/ui/scan_screen.dart';
import 'package:sigilbox/ui/settings_screen.dart';
import 'package:sigilbox/ui/steam_confirm_screen.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';
import 'package:sigilbox/ui/steam_qr_screen.dart';

class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final items = controller.visible;
    final canReorder =
        controller.settings.sort == SortMode.manual &&
        controller.query.isEmpty &&
        controller.groupFilter.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sigilbox'),
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: BrandMark(size: 32),
        ),
        actions: [
          IconButton(
            tooltip: controller.canLock
                ? 'Lock'
                : 'Lock is available after a PIN is set',
            onPressed: controller.canLock ? controller.lock : null,
            icon: const Icon(Icons.lock_outline),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add account',
        backgroundColor: AppColors.copper,
        foregroundColor: AppColors.copperDeep,
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      body: PageFrame(
        maxWidth: 840,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: controller.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            if (controller.groups.isNotEmpty)
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: controller.groupFilter.isEmpty,
                        onSelected: (_) => controller.setGroup(''),
                      ),
                    ),
                    for (final group in controller.groups)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(group),
                          selected: controller.groupFilter == group,
                          onSelected: (_) => controller.setGroup(group),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: items.isEmpty
                  ? const _Empty()
                  : canReorder
                  ? ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: items.length,
                      onReorderItem: controller.reorder,
                      itemBuilder: (context, index) =>
                          _tile(context, controller, items[index]),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: items.length,
                      itemBuilder: (context, index) =>
                          _tile(context, controller, items[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    VaultController controller,
    Account account,
  ) {
    return Padding(
      key: ValueKey(account.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: AccountTile(account: account),
    );
  }

  Future<void> _add(BuildContext context) async {
    final controller = context.read<VaultController>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.raised,
      constraints: sheetConstraints,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (PlatformGuard.supportsCamera)
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Scan QR'),
                onTap: () => Navigator.pop(context, 'scan'),
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Enter a key'),
              onTap: () => Navigator.pop(context, 'manual'),
            ),
            ListTile(
              leading: const Icon(Icons.content_paste),
              title: const Text('Paste a link'),
              onTap: () => Navigator.pop(context, 'paste'),
            ),
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: const Text('Import a file'),
              onTap: () => Navigator.pop(context, 'file'),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Set up Steam Guard'),
              onTap: () => Navigator.pop(context, 'steam'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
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
    final batch = await pickImport(context, controller);
    if (batch == null || !context.mounted) return;
    await commitImport(context, controller, batch);
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: 84),
            SizedBox(height: 16),
            Text(
              'No accounts yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Add a TOTP, HOTP, or Steam Guard account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mist),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountTile extends StatelessWidget {
  const AccountTile({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final code = controller.codeFor(account.id) ?? '';
    final hidden =
        controller.settings.hideCodes && controller.revealedId != account.id;
    final left = controller.secondsLeft(account);
    final progress = account.kind == OtpKind.hotp ? 1.0 : left / account.period;
    return RepaintBoundary(
      child: Material(
        color: AppColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            if (hidden) {
              controller.reveal(account.id);
              return;
            }
            await controller.copyCode(account.id);
            if (!context.mounted) return;
            final clear = controller.settings.clipboardDuration;
            final detail = clear == null
                ? 'Copied'
                : 'Copied. Clipboard clears in ${clear.inSeconds} seconds';
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(detail)));
          },
          onLongPress: () => _menu(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                AccountMark(
                  issuer: account.issuer,
                  name: account.name,
                  kind: account.kind,
                  icon: account.icon,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.issuer.isEmpty ? account.name : account.issuer,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (account.name.isNotEmpty && account.issuer.isNotEmpty)
                        Text(
                          account.name,
                          style: const TextStyle(
                            color: AppColors.mist,
                            fontSize: 13,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        hidden ? '••••••' : formatCode(code),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (!hidden && account.kind != OtpKind.hotp && left <= 5)
                        Text(
                          'Next ${formatCode(codeForAccount(account, unixSeconds: DateTime.now().millisecondsSinceEpoch ~/ 1000 + account.period))}',
                          style: const TextStyle(
                            color: AppColors.mist,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
                if (account.kind == OtpKind.steam) _steamActions(context),
                if (account.kind == OtpKind.hotp)
                  IconButton(
                    tooltip: 'Next code',
                    onPressed: () => controller.advanceHotp(account.id),
                    icon: const Icon(Icons.skip_next),
                  )
                else
                  _Ring(progress: progress, urgent: left <= 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _steamActions(BuildContext context) {
    final waiting =
        context.watch<VaultController>().confirmCounts[account.id] ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!account.activationPending)
          IconButton(
            tooltip: 'Sign in with QR',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SteamQrScreen(accountId: account.id),
              ),
            ),
            icon: const Icon(Icons.qr_code_2),
          )
        else
          IconButton(
            tooltip: 'Finish Steam setup',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SteamFlowScreen(accountId: account.id, finish: true),
              ),
            ),
            icon: const Icon(Icons.sms_outlined),
          ),
        Badge(
          isLabelVisible: waiting > 0,
          label: Text(waiting > 9 ? '9+' : '$waiting'),
          child: IconButton(
            tooltip: 'Confirmations',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SteamConfirmScreen(accountId: account.id),
              ),
            ),
            icon: const Icon(Icons.verified_user_outlined),
          ),
        ),
      ],
    );
  }

  Future<void> _menu(BuildContext context) async {
    final controller = context.read<VaultController>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.raised,
      constraints: sheetConstraints,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(account.favorite ? 'Unpin' : 'Pin to top'),
              onTap: () => Navigator.pop(context, 'pin'),
            ),
            if (account.activationPending)
              ListTile(
                leading: const Icon(Icons.sms_outlined),
                title: const Text('Finish Steam setup'),
                onTap: () => Navigator.pop(context, 'finish'),
              ),
            if (account.kind == OtpKind.steam && !account.activationPending)
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Approve a sign-in'),
                onTap: () => Navigator.pop(context, 'qr'),
              ),
            if (account.kind == OtpKind.steam)
              ListTile(
                leading: const Icon(Icons.verified_user_outlined),
                title: const Text('Confirmations'),
                onTap: () => Navigator.pop(context, 'confirm'),
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.danger,
              ),
              title: const Text('Delete'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'pin') {
      await controller.saveAccount(
        account.copyWith(favorite: !account.favorite),
      );
      return;
    }
    if (choice == 'finish') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SteamFlowScreen(accountId: account.id, finish: true),
        ),
      );
      return;
    }
    if (choice == 'qr') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SteamQrScreen(accountId: account.id)),
      );
      return;
    }
    if (choice == 'confirm') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SteamConfirmScreen(accountId: account.id),
        ),
      );
      return;
    }
    if (choice == 'edit') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AccountFormScreen(accountId: account.id),
        ),
      );
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account'),
        content: const Text('This removes the secret from the vault.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) await controller.deleteAccount(account.id);
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.urgent});

  final double progress;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: CircularProgressIndicator(
        value: progress.clamp(0, 1),
        strokeWidth: 3,
        backgroundColor: AppColors.line,
        color: urgent ? AppColors.danger : AppColors.copper,
      ),
    );
  }
}

extension on VaultController {
  bool get canLock => hasPassphrase || settings.biometric;
}
