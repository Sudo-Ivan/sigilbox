import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/frame.dart';

class SteamFlowScreen extends StatefulWidget {
  const SteamFlowScreen({super.key, this.accountId, this.finish = false});

  final String? accountId;
  final bool finish;

  @override
  State<SteamFlowScreen> createState() => _SteamFlowScreenState();
}

enum _Step { login, code, wait, sms, done }

class _SteamFlowScreenState extends State<SteamFlowScreen> {
  final _api = SteamApi();
  final _session = SteamSession();
  final _user = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _sms = TextEditingController();
  _Step _step = _Step.login;
  SteamGuardKind _guard = SteamGuardKind.none;
  SteamMaterial? _material;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  int _ticket = 0;

  bool get _enroll => widget.accountId == null;

  @override
  void initState() {
    super.initState();
    if (widget.finish) {
      _step = _Step.sms;
      return;
    }
    final id = widget.accountId;
    if (id == null) return;
    final account = context.read<VaultController>().accountById(id);
    if (account != null) _user.text = account.name;
  }

  @override
  void dispose() {
    _ticket += 1;
    _user.dispose();
    _password.dispose();
    _code.dispose();
    _sms.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final password = _password.text;
    _password.clear();
    await _run(() async {
      _guard = await _session.start(_api, _user.text, password);
      if (!mounted) return;
      if (_guard == SteamGuardKind.email || _guard == SteamGuardKind.device) {
        setState(() => _step = _Step.code);
        return;
      }
      setState(() => _step = _Step.wait);
      await _finishLogin();
    });
  }

  Future<void> _submitCode() async {
    await _run(() async {
      await _session.submit(_api, _code.text);
      _code.clear();
      if (!mounted) return;
      setState(() => _step = _Step.wait);
      await _finishLogin();
    });
  }

  Future<void> _finishLogin() async {
    await _session.wait(_api);
    final tokens = _session.tokens;
    if (tokens == null) {
      throw const SteamException('Steam did not finish the sign-in');
    }
    if (!_enroll) {
      await _storeSession(tokens);
      if (mounted) Navigator.pop(context, true);
      return;
    }
    final begun = _session.beginResult;
    if (begun == null) {
      throw const SteamException('Steam did not finish the sign-in');
    }
    final material = await _api.addAuthenticator(
      accessToken: tokens.access,
      refreshToken: tokens.refresh,
      steamId: begun.steamId.toString(),
      accountName: _session.accountName,
    );
    await _storeMaterial(material);
    if (!mounted) return;
    setState(() {
      _material = material;
      _step = _Step.sms;
    });
  }

  Future<void> _finalize() async {
    final material = _material;
    final pending = widget.finish
        ? context.read<VaultController>().accountById(widget.accountId ?? '')
        : null;
    final access = material?.accessToken ?? pending?.accessToken;
    final refresh = material?.refreshToken ?? pending?.refreshToken;
    final steamId = material?.steamId ?? pending?.steamId;
    final shared = material?.sharedSecret ?? pending?.secretBytes;
    if (access == null ||
        access.isEmpty ||
        steamId == null ||
        steamId.isEmpty ||
        shared == null) {
      setState(() => _error = 'The Steam setup is no longer in the vault');
      return;
    }
    final sms = _sms.text;
    _sms.clear();
    await _run(() async {
      final token = await _api.finalize(
        accessToken: access,
        refreshToken: refresh,
        steamId: steamId,
        sharedSecret: shared,
        sms: sms,
      );
      await _markReady(pending, token);
      if (!mounted) return;
      setState(() => _step = _Step.done);
    });
  }

  Future<void> _markReady(Account? pending, String accessToken) async {
    final controller = context.read<VaultController>();
    final account =
        pending ??
        controller.accounts
            .where(
              (item) =>
                  item.kind == OtpKind.steam &&
                  item.name.toLowerCase() ==
                      (_material?.name.toLowerCase() ?? ''),
            )
            .firstOrNull;
    if (account == null) return;
    await controller.saveAccount(
      account.copyWith(activationPending: false, accessToken: accessToken),
    );
  }

  Future<void> _storeSession(SteamTokens tokens) async {
    final controller = context.read<VaultController>();
    final account = controller.accountById(widget.accountId!);
    if (account == null) {
      throw const SteamException(
        'That Steam account is no longer in the vault',
      );
    }
    final begun = _session.beginResult;
    await controller.saveAccount(
      account.copyWith(
        accessToken: tokens.access,
        refreshToken: tokens.refresh.isEmpty
            ? account.refreshToken
            : tokens.refresh,
        steamId: begun == null ? account.steamId : begun.steamId.toString(),
        sessionId: account.sessionId ?? newSteamSessionId(),
      ),
    );
  }

  Future<void> _storeMaterial(SteamMaterial material) async {
    final controller = context.read<VaultController>();
    final matches = controller.accounts
        .where(
          (account) =>
              account.kind == OtpKind.steam &&
              account.name.toLowerCase() == material.name.toLowerCase(),
        )
        .toList();
    final prior = matches.length == 1 ? matches.single : null;
    final account = normalizeDraft(
      id: prior?.id,
      issuer: 'Steam',
      name: material.name,
      secret: base64Encode(material.sharedSecret),
      kind: OtpKind.steam,
      algorithm: OtpAlgorithm.sha1,
      digits: 5,
      period: 30,
      counter: 0,
      group: prior?.group ?? '',
      sort: prior?.sort ?? controller.accounts.length,
      note: prior?.note ?? '',
      favorite: prior?.favorite ?? false,
      steamId: material.steamId,
      revocationCode: material.revocationCode,
      identitySecret: base64Encode(material.identitySecret),
      deviceId: material.deviceId,
      serial: material.serial,
      accessToken: material.accessToken,
      refreshToken: material.refreshToken,
      sessionId: newSteamSessionId(),
      activationPending: true,
    );
    await controller.saveAccount(account);
  }

  Future<void> _run(Future<void> Function() body) async {
    final ticket = ++_ticket;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await body();
    } catch (error) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _error = error is SteamException
            ? error.message
            : 'Steam could not be reached';
      });
    } finally {
      if (mounted && ticket == _ticket) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final title = switch (_step) {
      _Step.login => _enroll ? 'Set up Steam Guard' : 'Sign in to Steam',
      _Step.code => 'Steam Guard code',
      _Step.wait => 'Waiting for Steam',
      _Step.sms => 'Confirm by SMS',
      _Step.done => 'Steam Guard is on',
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PageFrame(
        maxWidth: 480,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (kIsWeb) ...[
              const Text(
                'The browser cannot call Steam. Use the phone or desktop app to enroll Steam Guard and to allow confirmations. Codes already in the vault still work here.',
              ),
            ] else ...[
              ..._body(),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: palette.danger)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _body() {
    return switch (_step) {
      _Step.login => [
        Text(
          _enroll
              ? 'This moves Steam Guard onto this device. Steam may ask for an email code, a code from the current authenticator, or an approval in the Steam app. The password is sent to Steam and is not stored.'
              : 'Sign in to load confirmations for this account. The password is sent to Steam and is not stored.',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _user,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Account name'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: !_showPassword,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: (_) => _busy ? null : _start(),
          decoration: InputDecoration(
            labelText: 'Password',
            suffixIcon: IconButton(
              tooltip: _showPassword ? 'Hide password' : 'Show password',
              onPressed: () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _action('Continue', _start),
      ],
      _Step.code => [
        Text(
          _guard == SteamGuardKind.email
              ? 'Enter the code Steam emailed you.'
              : 'Enter the code from the authenticator that is active now.',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _code,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => _busy ? null : _submitCode(),
          decoration: const InputDecoration(labelText: 'Code'),
        ),
        const SizedBox(height: 20),
        _action('Continue', _submitCode),
      ],
      _Step.wait => [
        const Text(
          'If Steam asked you to approve this sign-in, accept it in the Steam app. Sigilbox waits here until Steam answers.',
        ),
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
      ],
      _Step.sms => [
        const Text(
          'Write down the revocation code before you enter the SMS code. Steam uses it if you lose this device. The authenticator is already saved in the vault.',
        ),
        const SizedBox(height: 16),
        _revocation(_revocationCode()),
        const SizedBox(height: 20),
        TextField(
          controller: _sms,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'SMS code'),
          onSubmitted: (_) => _busy ? null : _finalize(),
        ),
        const SizedBox(height: 20),
        _action('Finish setup', _finalize),
      ],
      _Step.done => [
        const Text(
          'Steam Guard now lives in Sigilbox. The previous authenticator will stop making codes. Keep the revocation code somewhere else.',
        ),
        const SizedBox(height: 16),
        _revocation(_revocationCode()),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    };
  }

  String _revocationCode() {
    final fromMaterial = _material?.revocationCode ?? '';
    if (fromMaterial.isNotEmpty) return fromMaterial;
    if (!widget.finish) return '';
    return context
            .read<VaultController>()
            .accountById(widget.accountId ?? '')
            ?.revocationCode ??
        '';
  }

  Widget _revocation(String code) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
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
            'Revocation code',
            style: TextStyle(color: palette.mist),
          ),
          const SizedBox(height: 6),
          SelectableText(
            code.isEmpty ? 'Steam did not return a code' : code,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          if (code.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () async {
                  await context.read<VaultController>().copyText(code);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Revocation code copied')),
                  );
                },
                child: const Text('Copy'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _action(String label, Future<void> Function() onPressed) {
    return FilledButton(
      onPressed: _busy ? null : onPressed,
      child: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
