import 'dart:async';

import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/account_form_screen.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/layout.dart';
import 'package:sigilbox/ui/dialogs.dart' show promptText;
import 'package:sigilbox/ui/steam_confirm_screen.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';
import 'package:sigilbox/ui/steam_qr_screen.dart';
import 'package:sigilbox/ui/widgets/app_card.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/ui/widgets/code_text.dart';
import 'package:sigilbox/ui/widgets/countdown_ring.dart';
import 'package:sigilbox/ui/share_qr_screen.dart';
import 'package:sigilbox/ui/widgets/popup.dart';
import 'package:sigilbox/l10n/l10n.dart';

class AccountTile extends StatefulWidget {
  const AccountTile({
    super.key,
    required this.account,
    required this.index,
    this.reorderable = false,
  });

  final Account account;
  final int index;
  final bool reorderable;

  @override
  State<AccountTile> createState() => _AccountTileState();
}

class _AccountTileState extends State<AccountTile> {
  bool _copied = false;
  Timer? _copiedTimer;
  bool _hover = false;

  Account get account => widget.account;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(VaultController controller) async {
    final hidden =
        controller.settings.hideCodes && controller.revealedId != account.id;
    if (hidden) {
      controller.reveal(account.id);
      return;
    }
    await controller.copyCode(account.id);
    if (!mounted) return;
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.watch<VaultController>();
    final code = controller.codeFor(account.id) ?? '';
    final hidden =
        controller.settings.hideCodes && controller.revealedId != account.id;
    final left = controller.secondsLeft(account);
    final progress = account.kind == OtpKind.hotp ? 1.0 : left / account.period;
    final isHotp = account.kind == OtpKind.hotp;
    final shown = hidden ? '' : formatCode(code);
    final tile = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onSecondaryTapDown: (details) => _menu(context),
        child: AppCard(
          copperEdge: account.favorite,
          padding: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _copy(controller),
            onLongPress: () => _menu(context),
            child: Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    (event.logicalKey == LogicalKeyboardKey.enter ||
                        event.logicalKey == LogicalKeyboardKey.space)) {
                  _copy(controller);
                  return KeyEventResult.handled;
                }
                if (event is KeyDownEvent) {
                  final direction = {
                    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
                    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
                    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
                    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
                  }[event.logicalKey];
                  if (direction != null) {
                    FocusScope.of(context).focusInDirection(direction);
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: LayoutBuilder(
                builder: (focusContext, constraints) {
                  final narrow = constraints.maxWidth < 340;
                  final focused = Focus.of(focusContext).hasFocus;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: focused
                          ? Border.all(color: palette.accent, width: 1.5)
                          : null,
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                    child: Row(
                      children: [
                        CountdownRing(
                          progress: progress,
                          urgent: !isHotp && left <= 5,
                          static: isHotp,
                          epoch: shown.hashCode,
                          child: AccountMark(
                            issuer: account.issuer,
                            name: account.name,
                            kind: account.kind,
                            icon: account.icon,
                            radius: 19,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      account.issuer.isEmpty
                                          ? account.name
                                          : account.issuer,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (account.favorite)
                                    Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        start: 4,
                                      ),
                                      child: Icon(
                                        Icons.star,
                                        size: 13,
                                        color: palette.accent,
                                      ),
                                    ),
                                ],
                              ),
                              if (account.name.isNotEmpty &&
                                  account.issuer.isNotEmpty)
                                Text(
                                  account.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.mist,
                                    fontSize: 12,
                                  ),
                                ),
                              const SizedBox(height: 3),
                              _copied
                                  ? Text(
                                      context.l10n.copied,
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                        color: palette.accent,
                                      ),
                                    )
                                  : CodeText(shown, hidden: hidden, size: 22),
                            ],
                          ),
                        ),
                        if (account.kind == OtpKind.steam)
                          _steamActions(context, narrow),
                        if (isHotp)
                          IconButton(
                            tooltip: context.l10n.nextCode,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => controller.advanceHotp(account.id),
                            icon: const Icon(Icons.skip_next, size: 22),
                          ),
                        if (widget.reorderable && (_hover || !isWide(context)))
                          Draggable<int>(
                            data: widget.index,
                            feedback: Icon(
                              Icons.drag_indicator,
                              color: palette.accent,
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.drag_indicator,
                                size: 18,
                                color: palette.mist,
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: context.l10n.moreActions,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _menu(context),
                          icon: const Icon(Icons.more_vert, size: 20),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.reorderable) return tile;
    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        final target = widget.index;
        final from = details.data;
        if (from == target) return;
        final to = from < target ? target : target;
        context.read<VaultController>().reorder(from, to);
      },
      builder: (context, candidates, rejected) => tile,
    );
  }

  Widget _steamActions(BuildContext context, bool narrow) {
    final waiting =
        context.watch<VaultController>().confirmCounts[account.id] ?? 0;
    final confirmations = Badge(
      isLabelVisible: waiting > 0,
      label: Text(waiting > 9 ? '9+' : '$waiting'),
      child: IconButton(
        tooltip: context.l10n.confirmations,
        visualDensity: VisualDensity.compact,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SteamConfirmScreen(accountId: account.id),
          ),
        ),
        icon: const Icon(Icons.verified_user_outlined, size: 20),
      ),
    );
    if (narrow) return confirmations;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!account.activationPending)
          IconButton(
            tooltip: context.l10n.signInWithQr,
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SteamQrScreen(accountId: account.id),
              ),
            ),
            icon: const Icon(Icons.qr_code_2, size: 20),
          )
        else
          IconButton(
            tooltip: context.l10n.finishSteamSetup,
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SteamFlowScreen(accountId: account.id, finish: true),
              ),
            ),
            icon: const Icon(Icons.sms_outlined, size: 20),
          ),
        confirmations,
      ],
    );
  }

  Future<void> _menu(BuildContext context) async {
    final controller = context.read<VaultController>();
    final entries = <PopupEntry>[
      PopupEntry(
        value: 'copy',
        label: context.l10n.copy,
        icon: Icons.copy_outlined,
      ),
      if (account.kind == OtpKind.hotp)
        PopupEntry(
          value: 'next',
          label: context.l10n.nextCode,
          icon: Icons.skip_next,
        ),
      PopupEntry(
        value: 'pin',
        label: account.favorite ? context.l10n.unpin : context.l10n.pinToTop,
        icon: Icons.push_pin_outlined,
      ),
      PopupEntry(
        value: 'edit',
        label: context.l10n.edit,
        icon: Icons.edit_outlined,
      ),
      PopupEntry(
        value: 'share',
        label: context.l10n.showQrCode,
        icon: Icons.qr_code_2,
      ),
      if (account.domains.isNotEmpty)
        PopupEntry(
          value: 'websites',
          label: context.l10n.linkedWebsites,
          icon: Icons.language,
        ),
      if (account.activationPending)
        PopupEntry(
          value: 'finish',
          label: context.l10n.finishSteamSetup,
          icon: Icons.sms_outlined,
        ),
      if (account.kind == OtpKind.steam && !account.activationPending)
        PopupEntry(
          value: 'qr',
          label: context.l10n.approveSignIn,
          icon: Icons.qr_code_scanner,
        ),
      if (account.kind == OtpKind.steam)
        PopupEntry(
          value: 'confirm',
          label: context.l10n.confirmations,
          icon: Icons.verified_user_outlined,
        ),
      PopupEntry(
        value: 'delete',
        label: context.l10n.delete,
        icon: Icons.delete_outline,
        danger: true,
      ),
    ];
    final choice = await showAnchoredPopup<String>(context, entries);
    if (choice == null || !context.mounted) return;
    if (choice == 'copy') {
      await _copy(controller);
      return;
    }
    if (choice == 'next') {
      await controller.advanceHotp(account.id);
      return;
    }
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
    if (choice == 'share') {
      await _shareQr(context, controller);
      return;
    }
    if (choice == 'websites') {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.linkedWebsites),
          content: Text(
            context.l10n.browserDomainsBody(account.domains.join('\n')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.close),
            ),
          ],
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
    final yes = await confirmDialog(
      context,
      title: context.l10n.deleteAccount,
      body: context.l10n.deleteAccountBody,
    );
    if (yes == true) await controller.deleteAccount(account.id);
  }

  Future<void> _shareQr(
    BuildContext context,
    VaultController controller,
  ) async {
    var allowed = false;
    if (controller.hasPassphrase) {
      final secret = await promptText(
        context: context,
        title: context.l10n.confirmPassphrase,
        label: context.l10n.passphrase,
      );
      if (secret == null || !context.mounted) return;
      allowed = await controller.confirmPassphrase(secret);
    } else if (controller.settings.biometric && controller.biometricAvailable) {
      allowed = await controller.confirmBiometric();
    } else {
      final yes = await confirmDialog(
        context,
        title: context.l10n.shareAccount,
        body: context.l10n.shareQrBody,
      );
      allowed = yes == true;
    }
    if (!allowed || !context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ShareQrScreen(accountId: account.id)),
    );
  }
}
