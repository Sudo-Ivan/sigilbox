import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/add_flow.dart';
import 'package:sigilbox/ui/layout.dart';
import 'package:sigilbox/ui/root_screen.dart';
import 'package:sigilbox/ui/settings_screen.dart';
import 'package:sigilbox/ui/sync_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

import 'package:sigilbox/ui/account_tile.dart';
export 'package:sigilbox/ui/account_tile.dart';
import 'package:sigilbox/ui/vault_banners.dart';
export 'package:sigilbox/ui/vault_banners.dart';
import 'package:sigilbox/ui/vault_widgets.dart';
export 'package:sigilbox/ui/vault_widgets.dart';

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

extension on VaultController {
  bool get canLock => hasPassphrase || settings.biometric;
}
