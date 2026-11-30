import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/appearance.dart';
import 'package:sigilbox/state/appearance_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/ui/widgets/code_text.dart';
import 'package:sigilbox/ui/widgets/countdown_ring.dart';
import 'package:sigilbox/ui/widgets/pick_option.dart';
import 'package:sigilbox/l10n/l10n.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = context.watch<AppearanceController>();
    final settings = appearance.settings;
    final wide = MediaQuery.widthOf(context) > 900;
    final preview = _Preview(settings: settings);
    final controls = _Controls(settings: settings);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.appearanceTile)),
      body: PageFrame(
        maxWidth: wide ? 1100 : 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: controls),
                  const SizedBox(width: 20),
                  Expanded(flex: 3, child: preview),
                ],
              )
            else ...[
              preview,
              const SizedBox(height: 16),
              controls,
            ],
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.settings});

  final AppearanceSettings settings;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.sigilStyle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.appearancePreview,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Material(
          color: palette.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(style.cardRadius),
            side: BorderSide(color: palette.line, width: style.borderWidth),
          ),
          child: Padding(
            padding: EdgeInsets.all(style.cardPadding),
            child: Row(
              children: [
                CountdownRing(
                  progress: 0.7,
                  urgent: false,
                  static: true,
                  child: const AccountMark(
                    issuer: 'GitHub',
                    name: 'alex',
                    kind: OtpKind.totp,
                    radius: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GitHub',
                        style: TextStyle(
                          color: palette.paper,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'alex@example.com',
                        style: TextStyle(color: palette.mist, fontSize: 12.5),
                      ),
                      const SizedBox(height: 2),
                      const CodeText('418 527'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.appearancePreviewNote,
          style: TextStyle(color: palette.mist, height: 1.4),
        ),
        if (palette.accentAdjusted) ...[
          const SizedBox(height: 8),
          Text(
            context.l10n.accentAdjusted,
            style: TextStyle(color: palette.accent, fontSize: 12.5),
          ),
        ],
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.settings});

  final AppearanceSettings settings;

  void _save(BuildContext context, AppearanceSettings next) {
    context.read<AppearanceController>().update(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.sigilStyle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.language),
          subtitle: Text(
            settings.language == null
                ? context.l10n.systemDefault
                : languageNativeNames[settings.language] ?? settings.language!,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            // 'system' stands in for null because pop(null) means cancelled.
            final tags = supportedLanguageTags
                .map((tag) => tag ?? 'system')
                .toList();
            final current = settings.language ?? 'system';
            final picked = await pickOption<String>(
              context: context,
              title: context.l10n.language,
              values: tags,
              current: current,
              label: (tag) => tag == 'system'
                  ? context.l10n.systemDefault
                  : languageNativeNames[tag] ?? tag,
            );
            if (picked != null && picked != current && context.mounted) {
              final tag = picked == 'system' ? null : picked;
              _save(context, settings.copyWith(language: () => tag));
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.themeSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final mode in AppThemeMode.values)
              _ThemeSwatch(
                mode: mode,
                selected: settings.themeMode == mode,
                onTap: () => _save(context, settings.copyWith(themeMode: mode)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.accentSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final preset in AccentPreset.values)
              _AccentDot(
                color: accentColors[preset]!,
                label: accentLabel(context.l10n, preset),
                selected:
                    settings.accent == preset && !settings.usesCustomAccent,
                onTap: () => _save(
                  context,
                  settings.copyWith(accent: preset, customAccent: () => null),
                ),
              ),
            _AccentDot(
              color: settings.customAccent != null
                  ? Color(settings.customAccent!)
                  : palette.line,
              label: context.l10n.accentCustom,
              custom: true,
              selected: settings.usesCustomAccent,
              onTap: () async {
                final picked = await _customAccentDialog(
                  context,
                  settings.customAccent,
                );
                if (picked != null && context.mounted) {
                  _save(context, settings.copyWith(customAccent: () => picked));
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        _fontPicker(context, settings),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.textSize((settings.textScale * 100).round()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: settings.textScale == 1.0
                  ? null
                  : () => _save(context, settings.copyWith(textScale: 1.0)),
              child: Text(context.l10n.reset),
            ),
          ],
        ),
        Slider(
          value: settings.textScale,
          min: AppearanceSettings.minTextScale,
          max: AppearanceSettings.maxTextScale,
          divisions: 13,
          label: '${(settings.textScale * 100).round()}%',
          onChanged: (value) =>
              _save(context, settings.copyWith(textScale: value)),
        ),
        const SizedBox(height: 16),
        _segmented<AppDensity>(
          context,
          context.l10n.densityTile,
          AppDensity.values,
          settings.density,
          (v) => densityLabel(context.l10n, v),
          (v) => _save(context, settings.copyWith(density: v)),
        ),
        const SizedBox(height: 16),
        _segmented<CodeSize>(
          context,
          context.l10n.codeSizeTile,
          CodeSize.values,
          settings.codeSize,
          (v) => codeSizeLabel(context.l10n, v),
          (v) => _save(context, settings.copyWith(codeSize: v)),
        ),
        const SizedBox(height: 16),
        _segmented<CornerStyle>(
          context,
          context.l10n.cornersTile,
          CornerStyle.values,
          settings.cornerStyle,
          (v) => cornerLabel(context.l10n, v),
          (v) => _save(context, settings.copyWith(cornerStyle: v)),
        ),
        const SizedBox(height: 16),
        _segmented<MotionOverride>(
          context,
          context.l10n.motionTile,
          MotionOverride.values,
          settings.reduceMotion,
          (v) => motionLabel(context.l10n, v),
          (v) => _save(context, settings.copyWith(reduceMotion: v)),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.countdownRings),
          value: settings.showRings,
          onChanged: (v) => _save(context, settings.copyWith(showRings: v)),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: Icon(Icons.restart_alt, color: palette.danger),
          label: Text(
            context.l10n.resetAppearance,
            style: TextStyle(color: palette.danger),
          ),
          onPressed: () async {
            final yes = await confirmDialog(
              context,
              title: context.l10n.resetAppearance,
              body: context.l10n.resetAppearanceBody,
              confirm: context.l10n.reset,
            );
            if (yes == true && context.mounted) {
              context.read<AppearanceController>().reset();
            }
          },
        ),
        SizedBox(height: style.listGap),
      ],
    );
  }

  Widget _fontPicker(BuildContext context, AppearanceSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.interfaceFont),
          subtitle: Text(uiFontLabel(context.l10n, settings.uiFont)),
          onTap: () async {
            final picked = await pickOption<UiFont>(
              context: context,
              title: context.l10n.interfaceFont,
              values: UiFont.values,
              current: settings.uiFont,
              label: (f) => uiFontLabel(context.l10n, f),
              fontFamily: (f) => uiFontFamily(f),
            );
            if (picked != null && context.mounted) {
              _save(context, settings.copyWith(uiFont: picked));
            }
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.codeFontTile),
          subtitle: Text(codeFontLabel(context.l10n, settings.codeFont)),
          onTap: () async {
            final picked = await pickOption<CodeFont>(
              context: context,
              title: context.l10n.codeFontTile,
              values: CodeFont.values,
              current: settings.codeFont,
              label: (f) => codeFontLabel(context.l10n, f),
              fontFamily: (f) => codeFontFamily(f),
            );
            if (picked != null && context.mounted) {
              _save(context, settings.copyWith(codeFont: picked));
            }
          },
        ),
      ],
    );
  }

  Widget _segmented<T extends Enum>(
    BuildContext context,
    String title,
    List<T> values,
    T current,
    String Function(T) label,
    void Function(T) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            segments: [
              for (final value in values)
                ButtonSegment(value: value, label: Text(label(value))),
            ],
            selected: {current},
            onSelectionChanged: (set) => onChanged(set.first),
            showSelectedIcon: false,
          ),
        ),
      ],
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final probe = sigilPalette(
      AppearanceSettings(themeMode: mode),
      platform: MediaQuery.platformBrightnessOf(context),
    );
    final current = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.themeSwatchSemantics(
        themeModeLabel(context.l10n, mode),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 86,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? current.accent : current.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: probe.ink,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: probe.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: probe.raised,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: probe.line),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: probe.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                switch (mode) {
                  AppThemeMode.amoled => 'Amoled',
                  AppThemeMode.contrast => 'Contrast',
                  _ => themeModeLabel(context.l10n, mode),
                },
                style: const TextStyle(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    this.custom = false,
  });

  final Color color;
  final String label;
  final bool selected;
  final bool custom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.accentSemantics(label),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? palette.accent : Colors.transparent,
              width: 2.5,
            ),
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              color: custom ? null : color,
              shape: BoxShape.circle,
              border: custom ? Border.all(color: palette.mist) : null,
              gradient: custom
                  ? const SweepGradient(
                      colors: [
                        Color(0xFFE5484D),
                        Color(0xFFE5B545),
                        Color(0xFF7CC38A),
                        Color(0xFF6FB7EE),
                        Color(0xFFB89AEF),
                        Color(0xFFE5484D),
                      ],
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

Future<int?> _customAccentDialog(BuildContext context, int? current) {
  return showAppDialog<int>(
    context: context,
    maxWidth: 420,
    child: _CustomAccentPicker(initial: current),
  );
}

class _CustomAccentPicker extends StatefulWidget {
  const _CustomAccentPicker({this.initial});

  final int? initial;

  @override
  State<_CustomAccentPicker> createState() => _CustomAccentPickerState();
}

class _CustomAccentPickerState extends State<_CustomAccentPicker> {
  late HSLColor _hsl = widget.initial != null
      ? HSLColor.fromColor(Color(widget.initial!))
      : HSLColor.fromColor(const Color(0xFFD7A15E));
  late final TextEditingController _hex = TextEditingController(
    text: widget.initial != null
        ? widget.initial!.toRadixString(16).padLeft(8, '0').substring(2)
        : 'd7a15e',
  );
  String? _error;

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  Color get _color => _hsl.toColor();

  void _applyHex() {
    final text = _hex.text.trim().replaceFirst('#', '');
    final value = int.tryParse(text, radix: 16);
    if (text.length != 6 || value == null) {
      setState(() => _error = context.l10n.hexColorHint);
      return;
    }
    setState(() {
      _error = null;
      _hsl = HSLColor.fromColor(Color(0xFF000000 | value));
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TextField(
                  controller: _hex,
                  decoration: InputDecoration(
                    labelText: context.l10n.hexColor,
                    errorText: _error,
                    prefixText: '#',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9a-fA-F]')),
                    LengthLimitingTextInputFormatter(6),
                  ],
                  onChanged: (_) => _applyHex(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Hue', style: TextStyle(color: palette.mist, fontSize: 12.5)),
          Slider(
            value: _hsl.hue,
            min: 0,
            max: 360,
            onChanged: (v) => setState(() {
              _hsl = _hsl.withHue(v);
              _syncHex();
            }),
          ),
          Text(
            context.l10n.lightness,
            style: TextStyle(color: palette.mist, fontSize: 12.5),
          ),
          Slider(
            value: _hsl.lightness,
            min: 0.2,
            max: 0.85,
            onChanged: (v) => setState(() {
              _hsl = _hsl.withLightness(v);
              _syncHex();
            }),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.cancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, _color.toARGB32()),
                child: Text(context.l10n.useThisColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _syncHex() {
    final value = _color
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .substring(2);
    if (_hex.text != value) {
      _hex.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }
}
