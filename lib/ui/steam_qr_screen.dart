import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/scan_screen.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';

class SteamQrScreen extends StatefulWidget {
  const SteamQrScreen({super.key, required this.accountId});

  final String accountId;

  @override
  State<SteamQrScreen> createState() => _SteamQrScreenState();
}

class _SteamQrScreenState extends State<SteamQrScreen> {
  final _api = SteamApi();
  final _link = TextEditingController();
  SteamQrLogin? _login;
  bool _busy = false;
  bool? _result;
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Account? get _account =>
      context.read<VaultController>().accountById(widget.accountId);

  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (raw == null || !mounted) return;
    await _lookup(raw);
  }

  Future<void> _lookup(String raw) async {
    final account = _account;
    if (account == null) return;
    if ((account.accessToken ?? '').isEmpty ||
        (account.steamId ?? '').isEmpty) {
      setState(() {
        _error = 'Sign in once so Sigilbox can approve this sign-in.';
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _login = null;
      _result = null;
    });
    try {
      final login = await _api.describeQrLogin(
        accessToken: account.accessToken!,
        steamId: account.steamId!,
        challenge: raw,
        refreshToken: account.refreshToken,
      );
      if (!mounted) return;
      await _keepToken(account, login.accessToken);
      if (!mounted) return;
      setState(() => _login = login);
    } on SteamException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Steam could not be reached');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decide(bool allow) async {
    final account = _account;
    final login = _login;
    if (account == null || login == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await _api.decideQrLogin(
        accessToken: login.accessToken,
        steamId: account.steamId!,
        sharedSecret: account.secretBytes,
        version: login.version,
        clientId: login.clientId,
        confirm: allow,
        persistence: login.details.persistence,
        refreshToken: account.refreshToken,
      );
      if (!mounted) return;
      await _keepToken(account, token);
      if (!mounted) return;
      setState(() {
        _result = allow;
        _login = null;
      });
    } on SteamException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on FormatException {
      if (!mounted) return;
      setState(() => _error = 'Shared secret is missing');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Steam could not be reached');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _keepToken(Account account, String token) async {
    if (token == account.accessToken) return;
    await context.read<VaultController>().saveAccount(
      account.copyWith(accessToken: token),
    );
  }

  Future<void> _signIn() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SteamFlowScreen(accountId: widget.accountId),
      ),
    );
    if (ok == true && mounted) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<VaultController>().accountById(
      widget.accountId,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Approve a sign-in')),
      body: PageFrame(
        maxWidth: 480,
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
          'The browser cannot call Steam. Open Sigilbox on a phone or desktop to approve a QR sign-in. Codes still work here.',
        ),
      ];
    }
    final signedIn =
        (account.accessToken ?? '').isNotEmpty &&
        (account.steamId ?? '').isNotEmpty;
    final done = _result != null && _login == null && !_busy;
    return [
      Text(
        signedIn
            ? 'Scan the QR code Steam shows on the other device. This signs ${account.name} in there. Check the place before you allow it.'
            : 'Sign in once so Sigilbox can approve a QR sign-in for ${account.name}. The password is sent to Steam and is not stored.',
      ),
      const SizedBox(height: 20),
      if (!signedIn)
        FilledButton(onPressed: _signIn, child: const Text('Sign in')),
      if (signedIn && _login == null && !done) ...[
        if (PlatformGuard.supportsCamera)
          FilledButton(
            onPressed: _busy ? null : _scan,
            child: const Text('Scan QR'),
          ),
        const SizedBox(height: 16),
        TextField(
          controller: _link,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(labelText: 'Sign-in link'),
          onSubmitted: (_) => _busy ? null : _lookup(_link.text),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy ? null : () => _lookup(_link.text),
          child: const Text('Look up sign-in'),
        ),
      ],
      if (_busy) ...[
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
      if (_login != null) ...[const SizedBox(height: 16), _review(_login!)],
      if (done) ...[
        Text(
          _result == true
              ? 'Steam can finish signing in on that device.'
              : 'That sign-in was denied.',
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => setState(() {
            _result = null;
            _link.clear();
          }),
          child: const Text('Approve another'),
        ),
      ],
    ];
  }

  Widget _review(SteamQrLogin login) {
    final palette = context.palette;
    final details = login.details;
    final place = [
      details.city,
      details.state,
      details.country,
    ].where((part) => part.isNotEmpty).join(', ');
    final warnings = <String>[
      if (details.locationMismatch)
        'The sign-in location does not match this device.',
      if (details.highUsage)
        'Steam has seen a lot of sign-in attempts on this request.',
      if (details.history == 2) 'This network has not signed in before.',
    ];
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
            details.device.isEmpty ? 'Steam sign-in' : details.device,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(_platform(details.platform)),
          if (place.isNotEmpty) Text(place),
          if (details.ip.isNotEmpty)
            Text(details.ip, style: TextStyle(color: palette.mist)),
          if (details.history == 1)
            Text(
              'This network has signed in before.',
              style: TextStyle(color: palette.mist),
            ),
          for (final warning in warnings) ...[
            const SizedBox(height: 8),
            Text(warning, style: TextStyle(color: palette.danger)),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _decide(true),
                  child: const Text('Allow'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _decide(false),
                  child: const Text('Deny'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _platform(int platform) {
    return switch (platform) {
      1 => 'Steam client',
      2 => 'Browser',
      3 => 'Mobile app',
      _ => 'Unknown device',
    };
  }
}
