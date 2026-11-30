import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/add_flow.dart';
import 'package:sigilbox/ui/widgets/sigil_art.dart';
import 'package:sigilbox/l10n/l10n.dart';

class AppearOnce extends StatefulWidget {
  const AppearOnce({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<AppearOnce> createState() => _AppearOnceState();
}

class _AppearOnceState extends State<AppearOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  @override
  void initState() {
    super.initState();
    final reduced =
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations ||
        widget.index >= 8;
    if (reduced) {
      _controller.value = 1;
    } else {
      Future.delayed(Duration(milliseconds: 20 * widget.index), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _controller.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _controller.value) * 8),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

class EmptyVault extends StatelessWidget {
  const EmptyVault({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    final filtered =
        controller.query.isNotEmpty || controller.groupFilter.isNotEmpty;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SigilArt(size: 150),
              const SizedBox(height: 18),
              Text(
                filtered
                    ? context.l10n.vaultNoMatch
                    : context.l10n.vaultEmptyTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                filtered
                    ? context.l10n.vaultNoMatchHint
                    : context.l10n.vaultEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.mist),
              ),
              if (!filtered) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: 220,
                  child: FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(context.l10n.addAccountTitle),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 220,
                  child: OutlinedButton.icon(
                    onPressed: () => openAddFlow(context),
                    icon: const Icon(Icons.file_open_outlined, size: 20),
                    label: Text(context.l10n.import),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
