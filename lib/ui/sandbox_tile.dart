import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/services/sandbox_status.dart';
import 'package:sigilbox/l10n/l10n.dart';

class SandboxTile extends StatefulWidget {
  const SandboxTile({super.key});

  @override
  State<SandboxTile> createState() => SandboxTileState();
}

class SandboxTileState extends State<SandboxTile> {
  SandboxStatus? _status;

  @override
  void initState() {
    super.initState();
    readSandboxStatus().then((status) {
      if (mounted) setState(() => _status = status);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return ListTile(
      title: Text(context.l10n.processSandbox),
      subtitle: Text(
        status == null ? context.l10n.checking : status.describe(),
      ),
    );
  }
}
