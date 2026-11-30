import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:intl/intl.dart';
import 'package:characters/characters.dart';

class CalculatorView extends StatefulWidget {
  const CalculatorView({super.key, required this.acceptSecret, this.onSecret});

  final bool acceptSecret;
  final Future<bool> Function(String secret)? onSecret;

  @override
  State<CalculatorView> createState() => _CalculatorViewState();
}

class _CalculatorViewState extends State<CalculatorView> {
  String _shown = '0';
  double? _acc;
  String? _op;
  bool _replace = true;

  void _digit(String digit) {
    setState(() {
      if (_shown == 'Error' || _replace) {
        _shown = digit;
        _replace = false;
        return;
      }
      if (_shown.length >= 12) return;
      _shown += digit;
    });
  }

  void _dot() {
    setState(() {
      if (_shown == 'Error' || _replace) {
        _shown = '0.';
        _replace = false;
        return;
      }
      if (_shown.contains('.')) return;
      _shown += '.';
    });
  }

  void _operator(String op) {
    setState(() {
      if (_shown == 'Error') return;
      _commit();
      _op = op;
      _replace = true;
    });
  }

  Future<void> _equals() async {
    final token = _shown;
    final secret =
        widget.acceptSecret &&
        _op == null &&
        !_replace &&
        RegExp(r'^\d{4,12}$').hasMatch(token);
    if (secret) {
      final consumed = await widget.onSecret?.call(token) ?? false;
      if (consumed || !mounted) return;
    }
    setState(() {
      if (_shown == 'Error') return;
      _commit();
      _op = null;
      _replace = true;
      _shown = _acc == null ? _shown : _format(_acc!);
    });
  }

  void _commit() {
    final value = double.tryParse(_shown);
    if (value == null) {
      _shown = 'Error';
      _acc = null;
      _op = null;
      return;
    }
    if (_acc == null || _op == null) {
      _acc = value;
      return;
    }
    final next = _apply(_acc!, value, _op!);
    if (next == null) {
      _shown = 'Error';
      _acc = null;
      _op = null;
      _replace = true;
      return;
    }
    _acc = next;
    _shown = _format(next);
  }

  double? _apply(double left, double right, String op) {
    switch (op) {
      case '+':
        return left + right;
      case '-':
        return left - right;
      case '*':
        return left * right;
      case '/':
        if (right == 0) return null;
        return left / right;
      default:
        return right;
    }
  }

  String _format(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.roundToDouble() && value.abs() < 10000000000) {
      return value.toInt().toString();
    }
    var text = value.toStringAsPrecision(10);
    if (text.contains('.')) {
      text = text
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
    }
    return text;
  }

  void _clear() {
    setState(() {
      _shown = '0';
      _acc = null;
      _op = null;
      _replace = true;
    });
  }

  void _backspace() {
    setState(() {
      if (_replace || _shown == 'Error' || _shown.length <= 1) {
        _shown = '0';
        _replace = true;
        return;
      }
      _shown = _shown.substring(0, _shown.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final keys = [
      _CalcKey('C', _clear, muted: true),
      _CalcKey('⌫', _backspace, muted: true),
      _CalcKey(
        '%',
        () => setState(() {
          final value = double.tryParse(_shown);
          if (value == null) return;
          _shown = _format(value / 100);
          _replace = true;
        }),
        muted: true,
      ),
      _CalcKey('/', () => _operator('/'), accent: true),
      _CalcKey('7', () => _digit('7')),
      _CalcKey('8', () => _digit('8')),
      _CalcKey('9', () => _digit('9')),
      _CalcKey('*', () => _operator('*'), accent: true),
      _CalcKey('4', () => _digit('4')),
      _CalcKey('5', () => _digit('5')),
      _CalcKey('6', () => _digit('6')),
      _CalcKey('-', () => _operator('-'), accent: true),
      _CalcKey('1', () => _digit('1')),
      _CalcKey('2', () => _digit('2')),
      _CalcKey('3', () => _digit('3')),
      _CalcKey('+', () => _operator('+'), accent: true),
      _CalcKey('0', () => _digit('0')),
      _CalcKey('.', _dot),
      _CalcKey('=', () => _equals(), accent: true),
    ];
    return Theme(
      data: ThemeData(brightness: Brightness.light, fontFamily: 'Inter'),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F4),
        body: SafeArea(
          child: PageFrame(
            maxWidth: 420,
            maxHeight: 760,
            alignment: Alignment.center,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellW = (constraints.maxWidth - 24 - 30) / 4;
                final cellH = ((constraints.maxHeight * 0.68) - 40) / 5;
                final aspect = cellH <= 0 ? 1.2 : cellW / cellH;
                return Column(
                  children: [
                    SizedBox(
                      height: constraints.maxHeight * 0.28,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                          child: Text(
                            _shown,
                            key: const Key('calc-display'),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1C1C1E),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: GridView.count(
                          crossAxisCount: 4,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: aspect,
                          children: [
                            for (final key in keys) _CalcButton(data: key),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CalcKey {
  const _CalcKey(
    this.label,
    this.onTap, {
    this.accent = false,
    this.muted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool accent;
  final bool muted;
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({required this.data});

  final _CalcKey data;

  @override
  Widget build(BuildContext context) {
    final color = data.accent
        ? const Color(0xFF3A7AFE)
        : data.muted
        ? const Color(0xFFD8D8DE)
        : Colors.white;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: data.onTap,
        child: Center(
          child: Text(
            data.label,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: data.accent ? Colors.white : const Color(0xFF1C1C1E),
            ),
          ),
        ),
      ),
    );
  }
}

class CalendarView extends StatefulWidget {
  const CalendarView({super.key, required this.acceptSecret, this.onSecret});

  final bool acceptSecret;
  final Future<bool> Function(String secret)? onSecret;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

String _tag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

List<String> _weekdayLabels(BuildContext context) {
  final fmt = DateFormat.E(_tag(context));
  return [
    for (var i = 0; i < 7; i++)
      fmt.format(DateTime(2024, 1, 7 + i)).characters.first,
  ];
}

class _CalendarViewState extends State<CalendarView> {
  late DateTime _month;
  DateTime? _selected;
  String _note = 'No events';
  bool _searching = false;
  final _search = TextEditingController();

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _search.text.trim();
    _search.clear();
    setState(() => _searching = false);
    if (!widget.acceptSecret || value.isEmpty) {
      setState(() => _note = 'No events');
      return;
    }
    final consumed = await widget.onSecret?.call(value) ?? false;
    if (!consumed && mounted) setState(() => _note = 'No events');
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday % 7;
    return Theme(
      data: ThemeData(brightness: Brightness.light, fontFamily: 'Inter'),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F5F2),
        appBar: AppBar(
          backgroundColor: const Color(0xFF314155),
          foregroundColor: Colors.white,
          title: Text(DateFormat.yMMMM(_tag(context)).format(_month)),
          actions: [
            IconButton(
              tooltip: 'Search',
              onPressed: () => setState(() => _searching = !_searching),
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        body: PageFrame(
          maxWidth: 720,
          child: ListView(
            children: [
              if (_searching)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    controller: _search,
                    autofocus: true,
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: context.l10n.disguiseSearchEvents,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                child: Row(
                  children: [
                    for (final label in _weekdayLabels(context))
                      Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                ),
                itemCount: lead + days,
                itemBuilder: (context, index) {
                  if (index < lead) return const SizedBox.shrink();
                  final day = index - lead + 1;
                  final date = DateTime(_month.year, _month.month, day);
                  final selected =
                      _selected != null &&
                      _selected!.year == date.year &&
                      _selected!.month == date.month &&
                      _selected!.day == date.day;
                  return InkWell(
                    onTap: () => setState(() {
                      _selected = date;
                      _note = 'No events';
                    }),
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFF314155) : null,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$day',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF1F2933),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _note,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
