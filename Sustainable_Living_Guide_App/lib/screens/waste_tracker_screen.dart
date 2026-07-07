import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

class WasteTrackerScreen extends StatefulWidget {
  const WasteTrackerScreen({super.key});

  @override
  State<WasteTrackerScreen> createState() => _WasteTrackerScreenState();
}

class _WasteTrackerScreenState extends State<WasteTrackerScreen> {
  // ── Period ──
  String _selectedPeriod = 'Week';
  final _periods = ['Today', 'Week', 'Month', 'Year'];

  // ── Summary data ──
  bool _loadingSummary = true;
  Map<String, double> _byType = {};
  double _totalKg = 0;

  // ── Daily check-in (local) ──
  bool _recycleToday = false;
  bool _compostToday = false;
  bool _plasticFree  = false;

  // ── Log form ──
  String _wasteType = 'recycling';
  String _material  = 'Paper';
  final _qtyCtrl    = TextEditingController(text: '0.5');
  bool  _logging    = false;

  // ── Config ──
  final _typeConfig = const {
    'recycling':  _TypeConfig('♻️', 'Recycling',     Color(0xFF2E7D32)),
    'composting': _TypeConfig('🌿', 'Composting',    Color(0xFF558B2F)),
    'plastic':    _TypeConfig('🚫', 'Plastic-Free',  Color(0xFFF57F17)),
    'landfill':   _TypeConfig('🗑️', 'Landfill',      Color(0xFFC62828)),
    'reuse':      _TypeConfig('🔄', 'Reuse',         Color(0xFF1565C0)),
  };

  final _materials = {
    'recycling':  ['Paper', 'Glass', 'Metal', 'PET', 'Cardboard'],
    'composting': ['Fruit', 'Veggie', 'Coffee', 'Leaves', 'Eggshell'],
    'plastic':    ['Bottle', 'Bag', 'Straw', 'Wrapper', 'Cup'],
    'landfill':   ['Mixed', 'Food', 'Other'],
    'reuse':      ['Bag', 'Bottle', 'Container', 'Cloth'],
  };

  final _tips = const [
    ('💡', 'Rinse containers before recycling — dirty items contaminate whole batches'),
    ('🥕', 'Compost fruit and vegetable peels — they break down in just 2–3 weeks'),
    ('🧴', 'Refill soap dispensers instead of buying new plastic bottles each time'),
    ('📦', 'Choose products with minimal or fully recyclable packaging when shopping'),
    ('🛍️', 'Keep reusable bags by the door so you never forget them'),
    ('🍌', 'Freeze overripe fruit instead of throwing it — use in smoothies later'),
  ];

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  // ── Date range ──
  Map<String, String> _dateRange() {
    final now = DateTime.now();
    DateTime from;
    switch (_selectedPeriod) {
      case 'Today':
        from = DateTime(now.year, now.month, now.day);
        break;
      case 'Month':
        from = DateTime(now.year, now.month, 1);
        break;
      case 'Year':
        from = DateTime(now.year, 1, 1);
        break;
      default: // Week
        from = now.subtract(const Duration(days: 7));
    }
    return {
      'from': from.toIso8601String().split('T')[0],
      'to':   now.toIso8601String().split('T')[0],
    };
  }

  // ── Fetch summary ──
  Future<void> _fetchSummary() async {
    setState(() => _loadingSummary = true);
    try {
      final headers = await ApiService.authHeaders();
      final range   = _dateRange();

      final res = await http.get(
        Uri.parse('${ApiService.baseUrl}/wastelogs?from=${range['from']}&to=${range['to']}'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200 && mounted) {
        final logs = jsonDecode(res.body) as List;
        final Map<String, double> byType = {};
        double total = 0;
        for (final log in logs) {
          final type = (log['wasteType'] ?? 'other').toString().toLowerCase();
          final val  = (log['quantityKg'] as num).toDouble();
          byType[type] = (byType[type] ?? 0) + val;
          total += val;
        }
        if (mounted) setState(() { _byType = byType; _totalKg = total; });
      } else if (res.statusCode == 401 && mounted) {
        _toast('Session expire ho gayi. Dobara login karein.');
      }
    } catch (_) {
      _toast('Data load nahi hua. Pull to refresh.');
    } finally {
      if (mounted) setState(() => _loadingSummary = false);
    }
  }

  // ── Log waste ──
  Future<void> _logWaste() async {
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty <= 0) { _toast('Valid quantity enter karo!'); return; }

    setState(() => _logging = true);
    try {
      final headers = await ApiService.authHeaders();
      final today   = DateTime.now().toIso8601String().split('T')[0];

      final res = await http.post(
        Uri.parse('${ApiService.baseUrl}/wastelogs'),
        headers: headers,
        body: jsonEncode({
          'wasteType':  _wasteType,
          'material':   _material,
          'quantityKg': double.parse(qty.toStringAsFixed(4)),
          'note':       '$qty kg $_material — $_wasteType',
          'logDate':    today,
        }),
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode == 201) {
        _toast('Waste logged! 🌿 +${qty.toStringAsFixed(2)} kg');
        _fetchSummary();
      } else if (res.statusCode == 401) {
        _toast('Session expire ho gayi. Dobara login karein.');
      } else {
        _toast('Error ${res.statusCode}. Try again.');
      }
    } catch (_) {
      _toast('Network error. Try again.');
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  // ── Diverted % (recycling + composting + reuse vs total) ──
  double get _divertedPct {
    if (_totalKg == 0) return 0;
    final diverted = (_byType['recycling'] ?? 0) +
                     (_byType['composting'] ?? 0) +
                     (_byType['reuse'] ?? 0);
    return (diverted / _totalKg).clamp(0.0, 1.0);
  }

  String _divertedLabel(double pct) {
    if (pct >= 0.8) return '🏆 Excellent — Zero waste hero!';
    if (pct >= 0.5) return '😊 Good — Keep it up!';
    if (pct >= 0.2) return '😐 Fair — Room to improve';
    return '😟 Low — Try recycling more!';
  }

  Color _divertedColor(double pct) {
    if (pct >= 0.8) return AppColors.green;
    if (pct >= 0.5) return AppColors.amber;
    return AppColors.red;
  }

  double get _catMax => _byType.values.isEmpty
      ? 1 : _byType.values.reduce((a, b) => a > b ? a : b);

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.t1,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '♻️ Waste Tracker'),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchSummary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    // ── Period Selector ──
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: _periods.map((p) {
                          final on = _selectedPeriod == p;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _selectedPeriod = p);
                                _fetchSummary();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: on ? AppColors.green : AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: on ? AppColors.green : AppColors.border)),
                                child: Text(p, textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: on ? Colors.white : AppColors.t3)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── Summary Gauge Card ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EcoCard(
                        child: _loadingSummary
                          ? const SizedBox(height: 180,
                              child: Center(child: CircularProgressIndicator()))
                          : Column(
                              children: [
                                Text('Waste Summary — $_selectedPeriod',
                                  style: const TextStyle(fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.t2)),
                                const SizedBox(height: 14),
                                // Gauge
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 130, height: 130,
                                      child: CircularProgressIndicator(
                                        value: _divertedPct,
                                        strokeWidth: 14,
                                        backgroundColor: AppColors.green6,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          _divertedColor(_divertedPct)),
                                      ),
                                    ),
                                    Column(children: [
                                      Text('${(_divertedPct * 100).toInt()}%',
                                        style: const TextStyle(fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.t1)),
                                      const Text('Diverted',
                                        style: TextStyle(fontSize: 10,
                                          color: AppColors.t3)),
                                    ]),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(_divertedLabel(_divertedPct),
                                  style: TextStyle(fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _divertedColor(_divertedPct))),
                                const SizedBox(height: 10),
                                // Stat boxes
                                Row(children: [
                                  _statBox(
                                    '${(_byType['recycling'] ?? 0).toStringAsFixed(1)} kg',
                                    'Recycled', AppColors.green,
                                    AppColors.green6),
                                  const SizedBox(width: 8),
                                  _statBox(
                                    '${(_byType['composting'] ?? 0).toStringAsFixed(1)} kg',
                                    'Composted', const Color(0xFF558B2F),
                                    const Color(0xFFF1F8E9)),
                                  const SizedBox(width: 8),
                                  _statBox(
                                    '${(_byType['landfill'] ?? 0).toStringAsFixed(1)} kg',
                                    'Landfill', AppColors.red,
                                    const Color(0xFFFFEBEE)),
                                ]),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F8E9),
                                    borderRadius: BorderRadius.circular(10)),
                                  child: Text(
                                    '💡 Total logged: ${_totalKg.toStringAsFixed(2)} kg this $_selectedPeriod',
                                    style: const TextStyle(fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2E7D32)),
                                    textAlign: TextAlign.center),
                                ),
                              ],
                            ),
                      ),
                    ),

                    SectionHeader(title: '📊 By Category'),

                    // ── Category Bars ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _loadingSummary
                        ? const SizedBox(height: 80,
                            child: Center(child: CircularProgressIndicator()))
                        : _byType.isEmpty
                          ? EcoCard(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'Koi waste log nahi ki abhi.\nNeeche log karo! 👇',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 13,
                                      color: AppColors.t3,
                                      fontWeight: FontWeight.w600)),
                                ),
                              ),
                            )
                          : Column(
                              children: _byType.entries.map((entry) {
                                final cfg = _typeConfig[entry.key] ??
                                  const _TypeConfig('📦', 'Other', Color(0xFF607D8B));
                                final progress = _catMax > 0
                                  ? entry.value / _catMax : 0.0;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 9),
                                  child: EcoCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 13),
                                    child: Row(children: [
                                      Container(
                                        width: 42, height: 42,
                                        decoration: BoxDecoration(
                                          color: AppColors.green7,
                                          borderRadius: BorderRadius.circular(11)),
                                        child: Center(child: Text(cfg.emoji,
                                          style: const TextStyle(fontSize: 20)))),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(cfg.name,
                                              style: const TextStyle(fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.t1)),
                                            const SizedBox(height: 5),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(3),
                                              child: LinearProgressIndicator(
                                                value: progress,
                                                minHeight: 5,
                                                backgroundColor: AppColors.green6,
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  cfg.color),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text('${entry.value.toStringAsFixed(2)} kg',
                                        style: const TextStyle(fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.t2)),
                                    ]),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),

                    SectionHeader(title: '✅ Daily Check-in'),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EcoCard(
                        child: Column(children: [
                          _checkTile('Recycled today?', _recycleToday, (v) {
                            setState(() => _recycleToday = v);
                            if (v) _toast('Great! Keep recycling 🌿');
                          }),
                          const Divider(color: AppColors.border, height: 1),
                          _checkTile('Did you compost?', _compostToday, (v) {
                            setState(() => _compostToday = v);
                            if (v) _toast('Composting is amazing! 🥕');
                          }),
                          const Divider(color: AppColors.border, height: 1),
                          _checkTile('Plastic-free day?', _plasticFree, (v) {
                            setState(() => _plasticFree = v);
                            if (v) _toast('Plastic-free hero! 🏆');
                          }),
                        ]),
                      ),
                    ),

                    SectionHeader(title: '✏️ Log Waste'),

                    // ── Log Form ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EcoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Waste Type
                            const Text('WASTE TYPE',
                              style: TextStyle(fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.t4, letterSpacing: 0.8)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 7, runSpacing: 7,
                              children: _typeConfig.entries.map((e) {
                                final on = _wasteType == e.key;
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    _wasteType = e.key;
                                    _material  = _materials[e.key]!.first;
                                  }),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: on ? e.value.color : AppColors.green7,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: on ? e.value.color : AppColors.border,
                                        width: 1.5)),
                                    child: Row(mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(e.value.emoji,
                                          style: const TextStyle(fontSize: 13)),
                                        const SizedBox(width: 4),
                                        Text(e.value.name,
                                          style: TextStyle(fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: on ? Colors.white : AppColors.t3)),
                                      ]),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 14),

                            // Material
                            const Text('MATERIAL',
                              style: TextStyle(fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.t4, letterSpacing: 0.8)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 7, runSpacing: 7,
                              children: (_materials[_wasteType] ?? ['Other']).map((m) {
                                final on = _material == m;
                                return GestureDetector(
                                  onTap: () => setState(() => _material = m),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: on ? AppColors.green : AppColors.green7,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: on ? AppColors.green : AppColors.border,
                                        width: 1.2)),
                                    child: Text(m, style: TextStyle(fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: on ? Colors.white : AppColors.t3)),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 14),

                            // Quantity
                            const Text('QUANTITY (kg)',
                              style: TextStyle(fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.t4, letterSpacing: 0.8)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _qtyCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: const TextStyle(fontSize: 13, color: AppColors.t1),
                              decoration: InputDecoration(
                                hintText: 'e.g. 0.5',
                                hintStyle: const TextStyle(color: AppColors.t4, fontSize: 13),
                                filled: true,
                                fillColor: AppColors.green7,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: const BorderSide(color: AppColors.green4)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                                suffixText: 'kg',
                                suffixStyle: const TextStyle(
                                  color: AppColors.t3, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 4),
                            ValueListenableBuilder(
                              valueListenable: _qtyCtrl,
                              builder: (_, __, ___) {
                                final qty = double.tryParse(_qtyCtrl.text) ?? 0;
                                final cfg = _typeConfig[_wasteType]!;
                                return Text(
                                  '${cfg.emoji} ${qty.toStringAsFixed(2)} kg of $_material → ${cfg.name}',
                                  style: const TextStyle(fontSize: 11,
                                    color: AppColors.t4,
                                    fontWeight: FontWeight.w600));
                              },
                            ),

                            const SizedBox(height: 14),

                            GestureDetector(
                              onTap: _logging ? null : _logWaste,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.green, AppColors.green2]),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(
                                    color: AppColors.green.withOpacity(0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4))]),
                                child: _logging
                                  ? const Center(child: SizedBox(width: 18, height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white)))
                                  : const Text('Log Waste ♻️',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SectionHeader(title: '💡 Waste Reduction Tips'),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: _tips.map((tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: EcoCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tip.$1,
                                  style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(tip.$2,
                                    style: const TextStyle(fontSize: 13,
                                      color: AppColors.t2, height: 1.45)),
                                ),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String val, String label, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text(val, style: TextStyle(fontSize: 14,
            fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10,
            fontWeight: FontWeight.w600, color: AppColors.t3)),
        ]),
      ),
    );
  }

  Widget _checkTile(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label,
          style: const TextStyle(fontSize: 13,
            fontWeight: FontWeight.w600, color: AppColors.t1))),
        Switch(value: value, onChanged: onChanged, activeColor: AppColors.green),
      ]),
    );
  }
}

class _TypeConfig {
  final String emoji, name;
  final Color color;
  const _TypeConfig(this.emoji, this.name, this.color);
}