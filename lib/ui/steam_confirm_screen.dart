import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';

class SteamConfirmScreen extends StatefulWidget {
  const SteamConfirmScreen({super.key, required this.accountId});

  final String accountId;

  @override
  State<SteamConfirmScreen> createState() => _SteamConfirmScreenState();
}

class _SteamConfirmScreenState extends State<SteamConfirmScreen> {
  final _api = SteamApi();
  List<SteamConfirmation> _items = const [];
  bool _loading = false;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Account? get _account =>
      context.read<VaultController>().accountById(widget.accountId);

  Future<void> _load() async {
    final account = _account;
    if (account == null || !account.canConfirm) return;
    if ((account.accessToken ?? '').isEmpty) {
      setState(() => _items = const []);
      return;
    }
    var current = account;
    if ((current.sessionId ?? '').isEmpty) {
      current = current.copyWith(sessionId: newSteamSessionId());
      await context.read<VaultController>().saveAccount(current);
      if (!mounted) return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _fetch(current);
      if (!mounted) return;
      setState(() => _items = items);
    } on SteamException catch (error) {
      final refreshed = await _refresh(current);
      if (!mounted) return;
      if (refreshed == null) {
        setState(() => _error = error.message);
      } else {
        try {
          final items = await _fetch(refreshed);
          if (!mounted) return;
          setState(() => _items = items);
        } on SteamException catch (again) {
          if (!mounted) return;
          setState(() => _error = again.message);
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Steam could not be reached');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<SteamConfirmation>> _fetch(Account account) {
    return _api.confirmations(
      steamId: account.steamId!,
      deviceId: account.deviceId!,
      accessToken: account.accessToken!,
      sessionId: account.sessionId ?? newSteamSessionId(),
      identitySecret: _identity(account),
    );
  }

  Future<Account?> _refresh(Account account) async {
    final token = account.refreshToken;
    if (token == null || token.isEmpty) return null;
    final controller = context.read<VaultController>();
    try {
      final access = await _api.refreshAccess(
        refreshToken: token,
        steamId: account.steamId!,
      );
      if (!mounted) return null;
      final session = account.sessionId ?? newSteamSessionId();
      final updated = account.copyWith(accessToken: access, sessionId: session);
      await controller.saveAccount(updated);
      return updated;
    } on SteamException {
      return null;
    }
  }

  Future<void> _decide(SteamConfirmation item, bool allow) async {
    final account = _account;
    if (account == null || !account.canConfirm) return;
    setState(() => _busyId = item.id);
    try {
      await _api.decide(
        steamId: account.steamId!,
        deviceId: account.deviceId!,
        accessToken: account.accessToken!,
        sessionId: account.sessionId ?? newSteamSessionId(),
        identitySecret: _identity(account),
        id: item.id,
        nonce: item.nonce,
        allow: allow,
      );
      if (!mounted) return;
      setState(() {
        _items = _items.where((entry) => entry.id != item.id).toList();
        _error = null;
      });
    } on SteamException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Steam could not be reached');
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _signIn() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SteamFlowScreen(accountId: widget.accountId),
      ),
    );
    if (ok == true) await _load();
  }

  List<int> _identity(Account account) =>
      decodeSteamSecret(account.identitySecret!);

  @override
  Widget build(BuildContext context) {
    final account = context.watch<VaultController>().accountById(
      widget.accountId,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmations'),
        actions: [
          if (!kIsWeb && account != null && account.canConfirm)
            IconButton(
              tooltip: 'Refresh',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: PageFrame(
        maxWidth: 640,
        child: account == null
            ? const Center(
                child: Text('That account is no longer in the vault'),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: _children(account),
              ),
      ),
    );
  }

  List<Widget> _children(Account account) {
    final palette = context.palette;
    if (kIsWeb) {
      return const [
        Text(
          'The browser cannot call Steam. Open Sigilbox on a phone or desktop to allow or deny confirmations. Codes still work here.',
        ),
      ];
    }
    if (account.activationPending) {
      return [
        const Text(
          'Steam still needs the SMS code before this authenticator is finished. The revocation code is on the setup screen.',
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  SteamFlowScreen(accountId: account.id, finish: true),
            ),
          ),
          child: const Text('Finish setup'),
        ),
      ];
    }
    if (!account.canConfirm) {
      return [
        Text(
          account.kind == OtpKind.steam
              ? 'This account can make codes, and it cannot confirm trades yet. Enroll Steam Guard, or import a maFile that includes the identity secret and device id.'
              : 'Confirmations are for Steam Guard accounts.',
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SteamFlowScreen()),
          ),
          child: const Text('Set up Steam Guard'),
        ),
      ];
    }
    final signedIn = (account.accessToken ?? '').isNotEmpty;
    return [
      Text(
        signedIn
            ? 'Allow or deny what Steam is waiting on for ${account.name}.'
            : 'Sign in once so Sigilbox can ask Steam what is waiting. The session stays in the vault.',
      ),
      const SizedBox(height: 16),
      if (!signedIn)
        FilledButton(onPressed: _signIn, child: const Text('Sign in')),
      if (_loading) ...[
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
      ],
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(_error!, style: TextStyle(color: palette.danger)),
        if (signedIn) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: _signIn, child: const Text('Sign in again')),
        ],
      ],
      if (!_loading && signedIn && _items.isEmpty && _error == null) ...[
        const SizedBox(height: 16),
        Text(
          'Nothing is waiting.',
          style: TextStyle(color: palette.mist),
        ),
      ],
      for (final item in _items) ...[const SizedBox(height: 12), _card(item)],
    ];
  }

  Widget _card(SteamConfirmation item) {
    final palette = context.palette;
    final busy = _busyId == item.id;
    final title = item.headline.isEmpty ? item.typeName : item.headline;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.isEmpty ? 'Confirmation' : title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (item.typeName.isNotEmpty && item.typeName != title) ...[
            const SizedBox(height: 4),
            Text(item.typeName, style: TextStyle(color: palette.mist)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : () => _decide(item, true),
                  child: const Text('Allow'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : () => _decide(item, false),
                  child: const Text('Deny'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
