import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/service_icons.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/layout.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/l10n/l10n.dart';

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
          ? Icon(service!.glyph, color: _ink(color), size: radius * 1.1)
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
  if (isWide(context)) {
    return showAppDialog<String>(
      context: context,
      maxWidth: 560,
      maxHeight: 640,
      child: SizedBox(
        width: 560,
        height: 640,
        child: IconPickerContent(current: current, columns: 6),
      ),
    );
  }
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.chooseIcon)),
        body: SafeArea(child: IconPickerContent(current: current, columns: 4)),
      ),
    ),
  );
}

class IconPickerContent extends StatefulWidget {
  const IconPickerContent({super.key, required this.current, this.columns = 4});

  final String? current;
  final int columns;

  @override
  State<IconPickerContent> createState() => _IconPickerContentState();
}

class _IconPickerContentState extends State<IconPickerContent> {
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _query,
            autofocus: true,
            decoration: InputDecoration(
              hintText: context.l10n.searchIcons,
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.columns,
              childAspectRatio: 0.78,
            ),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: unique.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) {
                return _choice(
                  context,
                  null,
                  context.l10n.iconAuto,
                  widget.current == null,
                );
              }
              if (i == 1) {
                return _choice(
                  context,
                  'generic',
                  context.l10n.iconLetter,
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
    );
  }

  Widget _choice(
    BuildContext context,
    String? id,
    String label,
    bool selected,
  ) {
    final palette = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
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
              color: selected ? palette.accent : palette.paper,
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
  return color.computeLuminance() > 0.45
      ? const Color(0xFF121214)
      : const Color(0xFFFAFAFA);
}
