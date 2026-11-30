import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/bridge/bridge_policy.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/service_icons.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/l10n/l10n.dart';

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
    if (_icon == 'generic') return context.l10n.iconLetterShort;
    final service = iconFor(
      issuer: _issuer.text,
      name: _name.text,
      steam: _kind == OtpKind.steam,
      choice: _icon,
    );
    if (_icon == null) {
      return service == null
          ? context.l10n.formAutoLetter
          : context.l10n.formAutoService(service.label);
    }
    return service?.label ?? context.l10n.iconLetterShort;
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
      setState(() => _websiteError = context.l10n.formInvalidHost);
      return;
    }
    if (_domains.contains(host)) {
      setState(() => _websiteError = context.l10n.formAlreadyListed);
      return;
    }
    if (_domains.length >= 5) {
      setState(() => _websiteError = context.l10n.formMaxWebsites);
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
      appBar: AppBar(
        title: Text(
          _id == null
              ? context.l10n.addAccountTitle
              : context.l10n.formEditTitle,
        ),
      ),
      body: PageFrame(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            DropdownButtonFormField<OtpKind>(
              initialValue: _kind,
              decoration: InputDecoration(labelText: context.l10n.formType),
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
              decoration: InputDecoration(labelText: context.l10n.formIssuer),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: context.l10n.formAccount),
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
              subtitle: Text(context.l10n.formIconHint),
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
                labelText: steam
                    ? context.l10n.formSharedSecret
                    : context.l10n.formSecret,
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
                decoration: InputDecoration(
                  labelText: context.l10n.formAlgorithm,
                ),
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
                decoration: InputDecoration(labelText: context.l10n.formDigits),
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
                decoration: InputDecoration(labelText: context.l10n.formPeriod),
                items: [
                  DropdownMenuItem(
                    value: 15,
                    child: Text(context.l10n.durationSeconds(15)),
                  ),
                  DropdownMenuItem(
                    value: 30,
                    child: Text(context.l10n.durationSeconds(30)),
                  ),
                  DropdownMenuItem(
                    value: 60,
                    child: Text(context.l10n.durationSeconds(60)),
                  ),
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
                decoration: InputDecoration(
                  labelText: context.l10n.formCounter,
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _group,
              decoration: InputDecoration(labelText: context.l10n.formGroup),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: context.l10n.formNote),
              maxLines: 2,
            ),
            if (steam) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _steamId,
                decoration: InputDecoration(
                  labelText: context.l10n.formSteamId,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _revocation,
                obscureText: !_reveal,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: context.l10n.formRevocationCode,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _identity,
                obscureText: !_reveal,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: context.l10n.formIdentitySecret,
                  helperText: context.l10n.formNeededForConfirmations,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _device,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: context.l10n.formDeviceId,
                  helperText: context.l10n.formDeviceIdHint,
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
                      labelText: context.l10n.formWebsites,
                      helperText: context.l10n.formWebsitesHint,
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
                    tooltip: context.l10n.formAddWebsite,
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
            FilledButton(onPressed: _save, child: Text(context.l10n.save)),
          ],
        ),
      ),
    );
  }
}
