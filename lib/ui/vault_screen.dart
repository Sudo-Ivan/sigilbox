import 'dart:async';

import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/account_form_screen.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/add_flow.dart';
import 'package:sigilbox/ui/layout.dart';
import 'package:sigilbox/ui/root_screen.dart';
import 'package:sigilbox/ui/settings_screen.dart';
import 'package:sigilbox/ui/dialogs.dart' show promptText;
import 'package:sigilbox/ui/steam_confirm_screen.dart';
import 'package:sigilbox/ui/steam_flow_screen.dart';
import 'package:sigilbox/ui/steam_qr_screen.dart';
import 'package:sigilbox/ui/sync_screen.dart';
import 'package:sigilbox/ui/widgets/app_card.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/ui/widgets/code_text.dart';
import 'package:sigilbox/ui/widgets/countdown_ring.dart';
import 'package:sigilbox/ui/share_qr_screen.dart';
import 'package:sigilbox/ui/widgets/popup.dart';
import 'package:sigilbox/ui/widgets/sigil_art.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final FocusNode _keys = FocusNode();

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _keys.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final wide = isWide(context);
    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
          _searchFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
          _searchFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
          _addFromKeys(),
      const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () =>
          _addFromKeys(),
      const SingleActivator(LogicalKeyboardKey.keyL, control: true): () {
        if (controller.canLock) controller.lock();
      },
      const SingleActivator(LogicalKeyboardKey.keyL, meta: true): () {
        if (controller.canLock) controller.lock();
      },
    };
    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        focusNode: _keys,
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            return _escape() ? KeyEventResult.handled : KeyEventResult.ignored;
          }
          return KeyEventResult.ignored;
        },
        child: wide
            ? _desktop(context, controller)
            : _mobile(context, controller),
      ),
    );
  }

  bool _escape() {
    final controller = context.read<VaultController>();
    if (_search.text.isNotEmpty) {
      _search.clear();
      controller.setQuery('');
      return true;
    }
    if (_searchFocus.hasFocus) {
      _searchFocus.unfocus();
      return true;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return true;
    }
    return false;
  }

  void _addFromKeys() {
    openAddFlow(context);
  }

  Widget _searchField(VaultController controller) {
    return TextField(
      controller: _search,
      focusNode: _searchFocus,
      onChanged: controller.setQuery,
      decoration: InputDecoration(
        hintText: isWide(context)
            ? context.l10n.searchShortcut
            : context.l10n.search,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.l10n.clearSearch,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _search.clear();
                  controller.setQuery('');
                },
              ),
      ),
    );
  }

  Widget _mobile(BuildContext context, VaultController controller) {
    final palette = context.palette;
    final items = controller.visible;
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: FloatingActionButton.extended(
          tooltip: context.l10n.addAccountTitle,
          heroTag: 'add-account',
          backgroundColor: palette.accent,
          foregroundColor: palette.accentDeep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          onPressed: () => openAddFlow(context),
          icon: const Icon(Icons.add),
          label: Text(
            context.l10n.addAccountTitle,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  const BrandMark(size: 30),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Sigilbox',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: controller.canLock
                        ? context.l10n.lock
                        : context.l10n.lockNeedsPin,
                    onPressed: controller.canLock ? controller.lock : null,
                    icon: const Icon(Icons.lock_outline),
                  ),
                  IconButton(
                    tooltip: context.l10n.settings,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
            ),
            if (controller.saveFailed) const SaveFailedBanner(),
            const BackupFailedBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _searchField(controller),
            ),
            if (controller.groups.isNotEmpty) _chips(controller),
            Expanded(
              child: items.isEmpty
                  ? EmptyVault(onAdd: () => openAddFlow(context))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                      itemCount: items.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppearOnce(
                          index: index,
                          child: AccountTile(
                            key: ValueKey(items[index].id),
                            account: items[index],
                            index: index,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(VaultController controller) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: controller.groupFilter.isEmpty,
              onSelected: (_) => controller.setGroup(''),
            ),
          ),
          for (final group in controller.groups)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(group),
                selected: controller.groupFilter == group,
                onSelected: (_) => controller.setGroup(group),
              ),
            ),
        ],
      ),
    );
  }

  Widget _desktop(BuildContext context, VaultController controller) {
    final palette = context.palette;
    final items = controller.visible;
    final favorites = items.where((a) => a.favorite).length;
    final manual =
        controller.settings.sort == SortMode.manual &&
        controller.query.isEmpty &&
        controller.groupFilter.isEmpty;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 264,
            decoration: BoxDecoration(
              color: palette.raised,
              border: Border(right: BorderSide(color: palette.line)),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 16, 18, 12),
                    child: Row(
                      children: [
                        BrandMark(size: 30),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sigilbox',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: _searchField(controller),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: [
                        _navItem(
                          controller,
                          icon: Icons.apps,
                          label: 'All',
                          count: items.length,
                          selected: controller.groupFilter.isEmpty,
                          onTap: () => controller.setGroup(''),
                        ),
                        _navItem(
                          controller,
                          icon: Icons.star_outline,
                          label: context.l10n.vaultFavorites,
                          count: favorites,
                          selected: controller.groupFilter == '\u0000fav',
                          onTap: () => controller.setGroup('\u0000fav'),
                          dimmed: true,
                        ),
                        if (controller.groups.isNotEmpty) ...[
                          Padding(
                            padding: EdgeInsets.fromLTRB(12, 14, 12, 6),
                            child: Text(
                              context.l10n.vaultGroups,
                              style: TextStyle(
                                color: palette.mist,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          for (final group in controller.groups)
                            _navItem(
                              controller,
                              icon: Icons.label_outline,
                              label: group,
                              count: items
                                  .where((a) => a.group == group)
                                  .length,
                              selected: controller.groupFilter == group,
                              onTap: () => controller.setGroup(group),
                            ),
                        ],
                        const SizedBox(height: 10),
                        const Divider(indent: 8, endIndent: 8),
                        _navItem(
                          controller,
                          icon: Icons.sync,
                          label: context.l10n.sync,
                          labelTrailing: Padding(
                            padding: EdgeInsetsDirectional.only(start: 8),
                            child: _SyncDot(controller: controller),
                          ),
                          trailing: Text(
                            controller.syncConfig.enabled ? 'On' : 'Off',
                            style: TextStyle(color: palette.mist, fontSize: 12),
                          ),
                          selected: false,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SyncScreen(),
                            ),
                          ),
                        ),
                        _navItem(
                          controller,
                          icon: Icons.settings_outlined,
                          label: context.l10n.settings,
                          selected: false,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Tooltip(
                      message: context.l10n.lockShortcut,
                      child: _navItem(
                        controller,
                        icon: Icons.lock_outline,
                        label: context.l10n.lock,
                        selected: false,
                        onTap: controller.canLock ? controller.lock : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _sectionTitle(controller),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Builder(
                          builder: (buttonContext) => Tooltip(
                            message: context.l10n.addAccountShortcut,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 44),
                              ),
                              onPressed: () => openAddFlow(buttonContext),
                              icon: const Icon(Icons.add, size: 20),
                              label: Text(context.l10n.addAccountTitle),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.saveFailed) const SaveFailedBanner(),
                  const BackupFailedBanner(),
                  Expanded(
                    child: items.isEmpty
                        ? EmptyVault(onAdd: () => openAddFlow(context))
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                            gridDelegate:
                                SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 380,
                                  childAspectRatio:
                                      2.6 / clampScale(context, 1.0),
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                ),
                            itemCount: items.length,
                            itemBuilder: (context, index) => AppearOnce(
                              index: index,
                              child: AccountTile(
                                key: ValueKey(items[index].id),
                                account: items[index],
                                index: index,
                                reorderable: manual,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _sectionTitle(VaultController controller) {
    if (controller.groupFilter.isEmpty) return context.l10n.vaultAllAccounts;
    if (controller.groupFilter == '\u0000fav') {
      return context.l10n.vaultFavorites;
    }
    return controller.groupFilter;
  }

  Widget _navItem(
    VaultController controller, {
    required IconData icon,
    required String label,
    int? count,
    bool selected = false,
    VoidCallback? onTap,
    Widget? trailing,
    Widget? labelTrailing,
    bool dimmed = false,
  }) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? palette.hover : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 19, color: palette.mist),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: dimmed ? palette.mist : palette.paper,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      ?labelTrailing,
                    ],
                  ),
                ),
                ?trailing,
                if (count != null)
                  Text(
                    '$count',
                    style: TextStyle(color: palette.mist, fontSize: 12),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncDot extends StatelessWidget {
  const _SyncDot({required this.controller});

  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final service = controller.syncServiceOrNull;
    final on = controller.syncConfig.enabled;
    final color = !on
        ? palette.mist
        : service == null
        ? palette.mist
        : palette.accent;
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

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

extension on VaultController {
  bool get canLock => hasPassphrase || settings.biometric;
}

class SaveFailedBanner extends StatelessWidget {
  const SaveFailedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_outlined, size: 18, color: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              VaultController.saveFailedMessage.resolve(context.l10n),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: controller.retrySave,
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class BackupFailedBanner extends StatelessWidget {
  const BackupFailedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    final backup = controller.backup;
    return ListenableBuilder(
      listenable: backup,
      builder: (context, _) {
        if (backup.consecutiveFailures < 3) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: palette.raised,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Icons.backup_outlined, size: 18, color: palette.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.backupFailing(
                    backup.describeError(context.l10n),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: backup.backupNow,
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        );
      },
    );
  }
}
