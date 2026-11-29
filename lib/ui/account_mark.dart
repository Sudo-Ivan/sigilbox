import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/service_icons.dart';
import 'package:sigilbox/theme.dart';

class AccountMark extends StatelessWidget {
  const AccountMark({
    super.key,
    required this.issuer,
    required this.name,
    required this.kind,
    this.icon,
    this.radius = 20,
  });

  final String issuer;
  final String name;
  final OtpKind kind;
  final String? icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final service = iconFor(
      issuer: issuer,
      name: name,
      steam: kind == OtpKind.steam,
      choice: icon,
    );
    final color = service == null
        ? issuerColor(issuer.isEmpty ? name : issuer)
        : Color(service.color);
    final mark = service?.mark ?? _letter(issuer.isEmpty ? name : issuer);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: service?.glyph != null
          ? Icon(service!.glyph, color: _ink(color), size: radius * 1.05)
          : Text(
              mark,
              style: TextStyle(
                color: _ink(color),
                fontWeight: FontWeight.w700,
                fontSize: mark.length > 1 ? radius * 0.62 : radius * 0.78,
              ),
            ),
    );
  }
}

Future<String?> pickServiceIcon(BuildContext context, String? current) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.raised,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (context) => _IconSheet(current: current),
  );
}

class _IconSheet extends StatefulWidget {
  const _IconSheet({required this.current});

  final String? current;

  @override
  State<_IconSheet> createState() => _IconSheetState();
}

class _IconSheetState extends State<_IconSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim().toLowerCase();
    final icons = serviceIcons.where((icon) {
      if (query.isEmpty) return true;
      if (icon.label.toLowerCase().contains(query)) return true;
      return icon.aliases.any((alias) => alias.toLowerCase().contains(query));
    }).toList();
    final seen = <String>{};
    final unique = [
      for (final icon in icons)
        if (seen.add(icon.id)) icon,
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: 460,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search icons',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.78,
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: unique.length + 2,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _choice(
                        context,
                        null,
                        'Auto',
                        widget.current == null,
                      );
                    }
                    if (i == 1) {
                      return _choice(
                        context,
                        'generic',
                        'Letter',
                        widget.current == 'generic',
                      );
                    }
                    final icon = unique[i - 2];
                    return _choice(
                      context,
                      icon.id,
                      icon.label,
                      widget.current == icon.id,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choice(
    BuildContext context,
    String? id,
    String label,
    bool selected,
  ) {
    return InkWell(
      onTap: () => Navigator.pop(context, id ?? 'auto'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AccountMark(
            issuer: label,
            name: '',
            kind: OtpKind.totp,
            icon: id ?? 'generic',
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: selected ? AppColors.copper : AppColors.paper,
            ),
          ),
        ],
      ),
    );
  }
}

String _letter(String source) {
  if (source.isEmpty) return '?';
  return source.substring(0, 1).toUpperCase();
}

Color _ink(Color color) {
  return color.computeLuminance() > 0.45 ? AppColors.ink : AppColors.paper;
}
