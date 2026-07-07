import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

class CarbonTrackerScreen extends StatefulWidget {
  const CarbonTrackerScreen({super.key});

  @override
  State<CarbonTrackerScreen> createState() => _CarbonTrackerScreenState();
}

class _CarbonTrackerScreenState extends State<CarbonTrackerScreen> {
  // ── Period ──
  String _selectedPeriod = 'Today';
  final _periods = ['Today', 'Week', 'Month', 'Year'];

  // ── Summary data from API ──
  bool _loadingSummary = true;
  double _totalKg = 0;
  double _lastPeriodKg = 0;
  Map<String, double> _byCategory = {};

  // ── Log form ──
  String _transport = 'Car';
  final _distCtrl = TextEditingController(text: '10');
  final _mealCtrl = TextEditingController(text: '3');
  bool _logging = false;

  // ── Category config ──
  final _catConfig = const {
    'transport': _CatConfig('🚗', 'Transport', Color(0xFFC62828)),
    'food':      _CatConfig('🍔', 'Food',      Color(0xFFF57F17)),
    'energy':    _CatConfig('⚡', 'Energy',    Color(0xFF2E7D32)),
    'shopping':  _CatConfig('🛍️', 'Shopping',  Color(0xFF1565C0)),
    'travel':    _CatConfig('✈️', 'Travel',    Color(0xFF6A1B9A)),
  };

  // CO2 emission factors (kg per unit)
  final _transportFactors = {
    'Car':   0.21,  // per km
    'Bus':   0.089,
    'Train': 0.041,
    'Cycle': 0.0,
    'Walk':  0.0,
  };
  final _mealFactor = 1.5; // per meal avg

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  // ── Date range from period ──
  Map<String, String> _dateRange() {
    final now = DateTime.now();
    DateTime from;
    switch (_selectedPeriod) {
      case 'Week':
        from = now.subtract(const Duration(days: 7));
        break;
      case 'Month':
        from = DateTime(now.year, now.month, 1);
        break;
      case 'Year':
        from = DateTime(now.year, 1, 1);
        break;
      default: // Today
        from = DateTime(now.year, now.month, now.day);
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

      // Fetch logs for selected period
      final logsRes = await http.get(
        Uri.parse('${ApiService.baseUrl}/carbonlogs?from=${range['from']}&to=${range['to']}'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      if (logsRes.statusCode == 200 && mounted) {
        final logs = jsonDecode(logsRes.body) as List;

        // Build by category
        final Map<String, double> bycat = {};
        double total = 0;
        for (final log in logs) {
          final type = (log['activityType'] ?? 'other').toString().toLowerCase();
          final val  = (log['valueKg'] as num).toDouble();
          bycat[type] = (bycat[type] ?? 0) + val;
          total += val;
        }

        // Fetch last period for comparison
        final lastRange = _lastPeriodRange();
        final lastRes = await http.get(
          Uri.parse('${ApiService.baseUrl}/carbonlogs?from=${lastRange['from']}&to=${lastRange['to']}'),
          headers: headers,
        ).timeout(const Duration(seconds: 15));

        double lastTotal = 0;
        if (lastRes.statusCode == 200) {
          final lastLogs = jsonDecode(lastRes.body) as List;
          lastTotal = lastLogs.fold(0.0, (sum, l) => sum + (l['valueKg'] as num).toDouble());
        }

        if (mounted) {
          setState(() {
            _totalKg      = total;
            _lastPeriodKg = lastTotal;
            _byCategory   = bycat;
          });
        }
      } else if (logsRes.statusCode == 401 && mounted) {
        _toast('Session expire ho gayi. Dobara login karein.');
      }
    } catch (_) {
      _toast('Data load nahi hua. Pull to refresh.');
    } finally {
      if (mounted) setState(() => _loadingSummary = false);
    }
  }

  Map<String, String> _lastPeriodRange() {
    final now = DateTime.now();
    DateTime from, to;
    switch (_selectedPeriod) {
      case 'Week':
        to   = now.subtract(const Duration(days: 7));
        from = to.subtract(const Duration(days: 7));
        break;
      case 'Month':
        to   = DateTime(now.year, now.month, 1).subtract(const Duration(days: 1));
        from = DateTime(to.year, to.month, 1);
        break;
      case 'Year':
        to   = DateTime(now.year, 1, 1).subtract(const Duration(days: 1));
        from = DateTime(to.year, 1, 1);
        break;
      default:
        to   = now.subtract(const Duration(days: 1));
        from = to;
    }
    return {
      'from': from.toIso8601String().split('T')[0],
      'to':   to.toIso8601String().split('T')[0],
    };
  }

  // ── Log Activity ──
  Future<void> _logActivity() async {
    final dist  = double.tryParse(_distCtrl.text.trim()) ?? 0;
    final meals = double.tryParse(_mealCtrl.text.trim()) ?? 0;

    if (dist <= 0 && meals <= 0) {
      _toast('Koi valid value enter karo!');
      return;
    }

    setState(() => _logging = true);

    try {
      final headers = await ApiService.authHeaders();
      final today   = DateTime.now().toIso8601String().split('T')[0];
      final List<Future> calls = [];

      // Transport log
      if (dist > 0) {
        final factor = _transportFactors[_transport] ?? 0.21;
        final co2    = dist * factor;
        calls.add(http.post(
          Uri.parse('${ApiService.baseUrl}/carbonlogs'),
          headers: headers,
          body: jsonEncode({
            'activityType': 'transport',
            'subType':      _transport.toLowerCase(),
            'valueKg':      double.parse(co2.toStringAsFixed(4)),
            'note':         '$dist km by $_transport',
            'logDate':      today,
          }),
        ).timeout(const Duration(seconds: 15)));
      }

      // Food log
      if (meals > 0) {
        final co2 = meals * _mealFactor;
        calls.add(http.post(
          Uri.parse('${ApiService.baseUrl}/carbonlogs'),
          headers: headers,
          body: jsonEncode({
            'activityType': 'food',
            'subType':      'meal',
            'valueKg':      double.parse(co2.toStringAsFixed(4)),
            'note':         '${meals.toInt()} meals',
            'logDate':      today,
          }),
        ).timeout(const Duration(seconds: 15)));
      }

      final results = await Future.wait(calls);
      final allOk   = results.every((r) => r.statusCode == 201);

      if (allOk) {
        _toast('Activity logged! 🌿');
        _fetchSummary();
      } else if (results.any((r) => r.statusCode == 401)) {
        _toast('Session expire ho gayi. Dobara login karein.');
      } else {
        _toast('Kuch error hua. Try again.');
      }
    } catch (_) {
      _toast('Network error. Try again.');
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  // ── Gauge color ──
  Color _gaugeColor(double kg) {
    if (kg < 3)  return AppColors.green;
    if (kg < 7)  return AppColors.amber;
    return AppColors.red;
  }

  String _gaugeLabel(double kg) {
    if (kg < 3)  return '😊 Low — Great job!';
    if (kg < 7)  return '😐 Medium — Can improve';
    return '😟 High — Take action!';
  }

  // Max for gauge (daily ~12kg avg person)
  double get _gaugeMax {
    switch (_selectedPeriod) {
      case 'Week':  return 84;
      case 'Month': return 360;
      case 'Year':  return 4380;
      default:      return 12;
    }
  }

  double get _gaugeValue => (_totalKg / _gaugeMax).clamp(0.0, 1.0);

  String get _changeText {
    if (_lastPeriodKg == 0) return '';
    final pct = ((_totalKg - _lastPeriodKg) / _lastPeriodKg * 100).round();
    if (pct < 0) return '↓ ${pct.abs()}% vs last period 🎉';
    if (pct > 0) return '↑ $pct% vs last period ⚠️';
    return '= Same as last period';
  }

  double get _catMax => _byCategory.values.isEmpty
      ? 1
      : _byCategory.values.reduce((a, b) => a > b ? a : b);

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
          EcoPageHeader(title: '🌡️ Carbon Tracker'),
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
                                  border: Border.all(color: on ? AppColors.green : AppColors.border),
                                ),
                                child: Text(p, textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                                    color: on ? Colors.white : AppColors.t3)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── Gauge Card ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EcoCard(
                        child: _loadingSummary
                          ? const SizedBox(
                              height: 180,
                              child: Center(child: CircularProgressIndicator()))
                          : Column(
                              children: [
                                Text('Carbon Footprint — $_selectedPeriod',
                                  style: const TextStyle(fontSize: 13,
                                    fontWeight: FontWeight.w700, color: AppColors.t2)),
                                const SizedBox(height: 14),
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 130, height: 130,
                                      child: CircularProgressIndicator(
                                        value: _gaugeValue,
                                        strokeWidth: 14,
                                        backgroundColor: AppColors.green6,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          _gaugeColor(_totalKg)),
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        Text(_totalKg.toStringAsFixed(1),
                                          style: const TextStyle(fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.t1)),
                                        const Text('kg CO₂e',
                                          style: TextStyle(fontSize: 10,
                                            color: AppColors.t3)),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Status label
                                Text(_gaugeLabel(_totalKg),
                                  style: TextStyle(fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _gaugeColor(_totalKg))),
                                const SizedBox(height: 6),
                                // Change vs last period
                                if (_changeText.isNotEmpty)
                                  Text(_changeText,
                                    style: const TextStyle(fontSize: 11,
                                      color: AppColors.t3,
                                      fontWeight: FontWeight.w600)),
                                const SizedBox(height: 10),
                                // Legend
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _legend('Low', AppColors.green),
                                    const SizedBox(width: 14),
                                    _legend('Medium', AppColors.amber),
                                    const SizedBox(width: 14),
                                    _legend('High', AppColors.red),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF3E0),
                                    borderRadius: BorderRadius.circular(10)),
                                  child: const Text(
                                    '💡 Drive 5km less today to save 1.05 kg CO₂',
                                    style: TextStyle(fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFE65100)),
                                    textAlign: TextAlign.center),
                                ),
                              ],
                            ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    SectionHeader(title: '📊 By Category'),

                    // ── Category List ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _loadingSummary
                        ? const SizedBox(height: 80,
                            child: Center(child: CircularProgressIndicator()))
                        : _byCategory.isEmpty
                          ? EcoCard(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'Koi activity log nahi ki abhi.\nNeeche log karo! 👇',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 13,
                                      color: AppColors.t3,
                                      fontWeight: FontWeight.w600)),
                                ),
                              ),
                            )
                          : Column(
                              children: _byCategory.entries.map((entry) {
                                final cfg = _catConfig[entry.key] ??
                                  const _CatConfig('📦', 'Other', Color(0xFF607D8B));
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

                    SectionHeader(title: '✏️ Log Activity'),

                    // ── Log Form ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EcoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('TRANSPORT MODE',
                              style: TextStyle(fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.t4, letterSpacing: 0.8)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 7,
                              children: ['Car', 'Bus', 'Train', 'Cycle', 'Walk'].map((t) {
                                final on = _transport == t;
                                return GestureDetector(
                                  onTap: () => setState(() => _transport = t),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: on ? AppColors.green : AppColors.green7,
                                      borderRadius: BorderRadius.circular(20)),
                                    child: Text(t,
                                      style: TextStyle(fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: on ? Colors.white : AppColors.t3)),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),

                            _logField('Distance (km)', _distCtrl, TextInputType.number),
                            const SizedBox(height: 4),
                            // Live CO2 preview for transport
                            ValueListenableBuilder(
                              valueListenable: _distCtrl,
                              builder: (_, __, ___) {
                                final dist = double.tryParse(_distCtrl.text) ?? 0;
                                final factor = _transportFactors[_transport] ?? 0.21;
                                final co2 = dist * factor;
                                return Text(
                                  '≈ ${co2.toStringAsFixed(2)} kg CO₂ from transport',
                                  style: const TextStyle(fontSize: 11,
                                    color: AppColors.t4,
                                    fontWeight: FontWeight.w600));
                              },
                            ),

                            const SizedBox(height: 10),
                            _logField('Meals today (count)', _mealCtrl, TextInputType.number),
                            const SizedBox(height: 4),
                            ValueListenableBuilder(
                              valueListenable: _mealCtrl,
                              builder: (_, __, ___) {
                                final meals = double.tryParse(_mealCtrl.text) ?? 0;
                                final co2   = meals * _mealFactor;
                                return Text(
                                  '≈ ${co2.toStringAsFixed(2)} kg CO₂ from food',
                                  style: const TextStyle(fontSize: 11,
                                    color: AppColors.t4,
                                    fontWeight: FontWeight.w600));
                              },
                            ),

                            const SizedBox(height: 14),

                            GestureDetector(
                              onTap: _logging ? null : _logActivity,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.green, AppColors.green2]),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(
                                    color: AppColors.green.withOpacity(0.28),
                                    blurRadius: 12, offset: const Offset(0, 4))]),
                                child: _logging
                                  ? const Center(child: SizedBox(width: 18, height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white)))
                                  : const Text('Log Activity 📝',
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
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(children: [
      Container(width: 10, height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 10.5,
        fontWeight: FontWeight.w700, color: AppColors.t3)),
    ]);
  }

  Widget _logField(String hint, TextEditingController ctrl, TextInputType type) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(fontSize: 13, color: AppColors.t1),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.t4, fontSize: 13),
        filled: true,
        fillColor: AppColors.green7,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: AppColors.green4)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

class _CatConfig {
  final String emoji, name;
  final Color color;
  const _CatConfig(this.emoji, this.name, this.color);
}