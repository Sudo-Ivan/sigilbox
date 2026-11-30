import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/bridge/bridge_policy.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/service_icons.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/frame.dart';

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({super.key, this.accountId});

  final String? accountId;

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _issuer = TextEditingController();
  final _name = TextEditingController();
  final _secret = TextEditingController();
  final _group = TextEditingController();
  final _note = TextEditingController();
  final _steamId = TextEditingController();
  final _revocation = TextEditingController();
  final _identity = TextEditingController();
  final _device = TextEditingController();
  final _counter = TextEditingController(text: '0');
  final _website = TextEditingController();
  final List<String> _domains = [];
  String? _websiteError;
  OtpKind _kind = OtpKind.totp;
  OtpAlgorithm _algorithm = OtpAlgorithm.sha1;
  int _digits = 6;
  int _period = 30;
  bool _reveal = false;
  String? _error;
  String? _id;
  String? _serial;
  String? _access;
  String? _refresh;
  String? _session;
  bool _activationPending = false;
  int _sort = 0;
  bool _favorite = false;
  String? _icon;

  @override
  void initState() {
    super.initState();
    _issuer.addListener(_paint);
    _name.addListener(_paint);
    final existing = widget.accountId == null
        ? null
        : context.read<VaultController>().accountById(widget.accountId!);
    if (existing == null) return;
    _id = existing.id;
    _sort = existing.sort;
    _favorite = existing.favorite;
    _issuer.text = existing.issuer;
    _name.text = existing.name;
    _secret.text = existing.secret;
    _group.text = existing.group;
    _note.text = existing.note;
    _steamId.text = existing.steamId ?? '';
    _revocation.text = existing.revocationCode ?? '';
    _identity.text = existing.identitySecret ?? '';
    _device.text = existing.deviceId ?? '';
    _serial = existing.serial;
    _access = existing.accessToken;
    _refresh = existing.refreshToken;
    _session = existing.sessionId;
    _activationPending = existing.activationPending;
    _counter.text = '${existing.counter}';
    _domains.addAll(existing.domains);
    _kind = existing.kind;
    _algorithm = existing.algorithm;
    _digits = existing.digits;
    _period = existing.period;
    _icon = existing.icon;
  }

  void _paint() {
    if (mounted) setState(() {});
  }

  Future<void> _pickIcon() async {
    final picked = await pickServiceIcon(context, _icon);
    if (picked == null || !mounted) return;
    setState(() => _icon = picked == 'auto' ? null : picked);
  }

  String _iconLabel() {
    if (_icon == 'generic') return 'Letter';
    final service = iconFor(
      issuer: _issuer.text,
      name: _name.text,
      steam: _kind == OtpKind.steam,
      choice: _icon,
    );
    if (_icon == null) {
      return service == null ? 'Auto, letter' : 'Auto, ${service.label}';
    }
    return service?.label ?? 'Letter';
  }

  @override
  void dispose() {
    _issuer.removeListener(_paint);
    _name.removeListener(_paint);
    _issuer.dispose();
    _name.dispose();
    _secret.dispose();
    _group.dispose();
    _note.dispose();
    _steamId.dispose();
    _revocation.dispose();
    _identity.dispose();
    _device.dispose();
    _counter.dispose();
    _website.dispose();
    super.dispose();
  }

  void _addWebsite() {
    final raw = hostToAscii(_website.text);
    final host = raw.isEmpty ? '' : normalizeHost(raw);
    if (!isValidLinkedHost(host)) {
      setState(() => _websiteError = 'That is not a valid host name');
      return;
    }
    if (_domains.contains(host)) {
      setState(() => _websiteError = 'Already listed');
      return;
    }
    if (_domains.length >= 5) {
      setState(() => _websiteError = 'At most 5 websites per account');
      return;
    }
    setState(() {
      _websiteError = null;
      _domains.add(host);
      _website.clear();
    });
  }

  Future<void> _save() async {
    final counter = int.tryParse(_counter.text.trim()) ?? 0;
    final error = validateDraft(
      issuer: _issuer.text,
      name: _name.text,
      secret: _secret.text,
      kind: _kind,
      digits: _digits,
      period: _period,
      counter: counter,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final Account account;
    try {
      account = normalizeDraft(
        id: _id,
        issuer: _issuer.text,
        name: _name.text,
        secret: _secret.text,
        kind: _kind,
        algorithm: _algorithm,
        digits: _digits,
        period: _period,
        counter: counter,
        group: _group.text,
        sort: _sort,
        note: _note.text,
        favorite: _favorite,
        icon: _icon,
        steamId: _steamId.text,
        revocationCode: _revocation.text,
        identitySecret: _identity.text,
        deviceId: _device.text,
        serial: _serial,
        accessToken: _access,
        refreshToken: _refresh,
        sessionId: _session,
        activationPending: _kind == OtpKind.steam && _activationPending,
        domains: _domains,
      );
    } on FormatException catch (error) {
      setState(() => _error = error.message);
      return;
    }
    await context.read<VaultController>().saveAccount(account);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final steam = _kind == OtpKind.steam;
    return Scaffold(
      appBar: AppBar(title: Text(_id == null ? 'Add account' : 'Edit account')),
      body: PageFrame(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            DropdownButtonFormField<OtpKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: OtpKind.totp, child: Text('TOTP')),
                DropdownMenuItem(value: OtpKind.hotp, child: Text('HOTP')),
                DropdownMenuItem(
                  value: OtpKind.steam,
                  child: Text('Steam Guard'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _kind = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _issuer,
              decoration: const InputDecoration(labelText: 'Issuer'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Account'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AccountMark(
                issuer: _issuer.text,
                name: _name.text,
                kind: _kind,
                icon: _icon,
              ),
              title: Text(_iconLabel()),
              subtitle: const Text('Matched from the name, or choose a letter'),
              trailing: const Icon(Icons.expand_more),
              onTap: _pickIcon,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _secret,
              obscureText: !_reveal,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: steam ? 'Shared secret' : 'Secret',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _reveal = !_reveal),
                  icon: Icon(_reveal ? Icons.visibility_off : Icons.visibility),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!steam) ...[
              DropdownButtonFormField<OtpAlgorithm>(
                initialValue: _algorithm,
                decoration: const InputDecoration(labelText: 'Algorithm'),
                items: const [
                  DropdownMenuItem(
                    value: OtpAlgorithm.sha1,
                    child: Text('SHA1'),
                  ),
                  DropdownMenuItem(
                    value: OtpAlgorithm.sha256,
                    child: Text('SHA256'),
                  ),
                  DropdownMenuItem(
                    value: OtpAlgorithm.sha512,
                    child: Text('SHA512'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _algorithm = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _digits,
                decoration: const InputDecoration(labelText: 'Digits'),
                items: const [
                  DropdownMenuItem(value: 6, child: Text('6')),
                  DropdownMenuItem(value: 7, child: Text('7')),
                  DropdownMenuItem(value: 8, child: Text('8')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _digits = value);
                },
              ),
              const SizedBox(height: 12),
            ],
            if (_kind == OtpKind.totp) ...[
              DropdownButtonFormField<int>(
                initialValue: _period,
                decoration: const InputDecoration(labelText: 'Period'),
                items: const [
                  DropdownMenuItem(value: 15, child: Text('15 seconds')),
                  DropdownMenuItem(value: 30, child: Text('30 seconds')),
                  DropdownMenuItem(value: 60, child: Text('60 seconds')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _period = value);
                },
              ),
              const SizedBox(height: 12),
            ],
            if (_kind == OtpKind.hotp) ...[
              TextField(
                controller: _counter,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Counter'),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _group,
              decoration: const InputDecoration(labelText: 'Group'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note'),
              maxLines: 2,
            ),
            if (steam) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _steamId,
                decoration: const InputDecoration(labelText: 'Steam ID'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _revocation,
                obscureText: !_reveal,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Revocation code'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _identity,
                obscureText: !_reveal,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Identity secret',
                  helperText: 'Needed for confirmations',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _device,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Device id',
                  helperText: 'Looks like android: and a UUID',
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _website,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Websites',
                      helperText:
                          'Hosts a paired browser may use, like example.com',
                      errorText: _websiteError,
                    ),
                    onSubmitted: (_) => _addWebsite(),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: IconButton(
                    onPressed: _addWebsite,
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Add website',
                  ),
                ),
              ],
            ),
            if (_domains.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final domain in _domains)
                      InputChip(
                        label: Text(domain),
                        onDeleted: () {
                          setState(() => _domains.remove(domain));
                        },
                      ),
                  ],
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
