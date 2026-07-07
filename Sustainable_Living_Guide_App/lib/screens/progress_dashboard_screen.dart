import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});

  @override
  State<ProgressDashboardScreen> createState() =>
      _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  int _periodIndex = 0;
  final _periods = ['Week', 'Month', 'Year'];

  bool   _loading = true;
  String? _error;

  // ── API data ──
  _EcoScore?          _ecoScore;
  List<_ChartPoint>   _chartData    = [];
  _Metrics?           _metrics;
  List<_Achievement>  _achievements = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  // ── Re-fetch when period changes ──
  void _onPeriodChanged(int i) {
    setState(() => _periodIndex = i);
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    setState(() { _loading = true; _error = null; });
    try {
      final period = _periods[_periodIndex];
      final uri    = Uri.parse(
          '${ApiService.baseUrl}/progress?period=$period');

      final headers = await ApiService.authHeaders();
      final res = await http.get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      if (res.statusCode != 200) {
        throw Exception('Server error ${res.statusCode}');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (mounted) {
        setState(() {
          _ecoScore  = _EcoScore.fromJson(data['ecoScore']);
          _chartData = (data['chartData'] as List)
              .map((e) => _ChartPoint.fromJson(e)).toList();
          _metrics   = _Metrics.fromJson(data['metrics']);
          _achievements = (data['achievements'] as List)
              .map((e) => _Achievement.fromJson(e)).toList();
          _loading   = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // Metric accent colors
  final _metricColors = [
    AppColors.green,
    AppColors.teal,
    AppColors.blue,
    AppColors.amber,
  ];

  void _showAchievementModal(_Achievement a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AchievementModal(achievement: a),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '📊 Progress Dashboard'),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _buildSkeleton();

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('😕', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 12),
              const Text('Dashboard load nahi ho saka',
                style: TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w700, color: AppColors.t1)),
              const SizedBox(height: 4),
              Text(_error!,
                style: const TextStyle(fontSize: 11, color: AppColors.t3),
                textAlign: TextAlign.center),
              const SizedBox(height: 16),
              GreenButton(label: 'Retry', onTap: _fetchDashboard),
            ],
          ),
        ),
      );
    }

    final score  = _ecoScore!;
    final metrics = _metrics!;

    // Build metrics list for 2x2 grid
    final metricsList = [
      ['🌡️', 'Carbon Saved',    _fmtKg(metrics.carbonSavedKg),    metrics.carbonDelta,  metrics.carbonProgress],
      ['♻️', 'Waste Diverted',  _fmtKg(metrics.wasteDivertedKg),  metrics.wasteDelta,   metrics.wasteProgress],
      ['💧', 'Water Saved',     _fmtL(metrics.waterSavedL),        metrics.waterDelta,   metrics.waterProgress],
      ['⚡', 'Energy Cut',      _fmtKwh(metrics.energyCutKwh),     metrics.energyDelta,  metrics.energyProgress],
    ];

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _fetchDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ── Eco Score Card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Container(
                  key: ValueKey('score_$_periodIndex'),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Overall Eco Score',
                            style: TextStyle(fontSize: 12, color: Colors.white70)),
                          Text('${score.score} / 100',
                            style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w900,
                              color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(score.scoreDelta,
                            style: const TextStyle(
                              fontSize: 11, color: Color(0xFFA5D6A7))),
                          const SizedBox(height: 10),
                          Container(
                            width: 160, height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(3)),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: score.scoreProgress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF81C784),
                                  borderRadius: BorderRadius.circular(3))),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 90, height: 90,
                            child: CircularProgressIndicator(
                              value: score.scoreProgress,
                              strokeWidth: 9,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF81C784)))),
                          const Text('🌱', style: TextStyle(fontSize: 32)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Period Selector ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: _periods.asMap().entries.map((e) {
                  final on = _periodIndex == e.key;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _onPeriodChanged(e.key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: on ? AppColors.green : AppColors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: on ? AppColors.green : AppColors.border)),
                        child: Text(e.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: on ? Colors.white : AppColors.t3)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            SectionHeader(title: '📈 Eco Score Trend'),

            // ── Bar Chart ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: EcoCard(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: SizedBox(
                    key: ValueKey('chart_$_periodIndex'),
                    height: 130,
                    child: _chartData.isEmpty
                        ? const Center(child: Text('Koi data nahi',
                            style: TextStyle(fontSize: 12, color: AppColors.t4)))
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(_chartData.length, (i) {
                              final pt = _chartData[i];
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: _chartData.length > 8 ? 2 : 4),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      AnimatedContainer(
                                        duration: Duration(
                                          milliseconds: 400 + i * 30),
                                        height: pt.value * 100,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.green,
                                              AppColors.green3,
                                            ],
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter),
                                          borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(5)))),
                                      const SizedBox(height: 5),
                                      Text(pt.label,
                                        style: TextStyle(
                                          fontSize: _chartData.length > 8 ? 8 : 9.5,
                                          color: AppColors.t4,
                                          fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                  ),
                ),
              ),
            ),

            SectionHeader(title: '📊 Key Metrics'),

            // ── Metrics 2×2 ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: GridView.count(
                  key: ValueKey('metrics_$_periodIndex'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  children: metricsList.asMap().entries.map((e) {
                    final m     = e.value;
                    final color = _metricColors[e.key];
                    return EcoCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(m[0] as String,
                              style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(m[1] as String,
                                style: const TextStyle(fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.t3),
                                overflow: TextOverflow.ellipsis)),
                          ]),
                          const Spacer(),
                          Text(m[2] as String,
                            style: const TextStyle(fontSize: 16,
                              fontWeight: FontWeight.w900, color: AppColors.t1)),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: m[4] as double,
                              minHeight: 4,
                              backgroundColor: AppColors.green6,
                              valueColor: AlwaysStoppedAnimation<Color>(color))),
                          const SizedBox(height: 3),
                          Text(m[3] as String,
                            style: const TextStyle(fontSize: 9.5,
                              color: AppColors.t4)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            SectionHeader(title: '🏅 Achievements'),

            // ── Achievements horizontal scroll ──
            _achievements.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: Text('Koi achievement nahi mili abhi',
                      style: TextStyle(fontSize: 12, color: AppColors.t4))))
                : SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _achievements.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final a = _achievements[i];
                        return GestureDetector(
                          onTap: () => _showAchievementModal(a),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 120,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: a.unlocked
                                  ? AppColors.white : AppColors.green7,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: a.unlocked
                                    ? AppColors.green4 : AppColors.border),
                              boxShadow: a.unlocked
                                  ? [BoxShadow(
                                      color: AppColors.green.withOpacity(0.12),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2))]
                                  : [],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(a.emoji,
                                      style: TextStyle(
                                        fontSize: 28,
                                        color: a.unlocked ? null
                                            : Colors.black.withOpacity(0.15))),
                                    if (!a.unlocked)
                                      const Positioned(
                                        right: 0, bottom: 0,
                                        child: Text('🔒',
                                          style: TextStyle(fontSize: 12))),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(a.title,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: a.unlocked
                                        ? AppColors.t1 : AppColors.t4),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                                Text(a.desc,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 9,
                                    color: AppColors.t4),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ── Skeleton loader ──
  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(children: [
        Container(height: 130, width: double.infinity,
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(22))),
        const SizedBox(height: 14),
        Container(height: 36, width: double.infinity,
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(10))),
        const SizedBox(height: 16),
        Container(height: 160, width: double.infinity,
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(16))),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: List.generate(4, (_) => Container(
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(16)))),
        ),
      ]),
    );
  }

  // ── Format helpers ──
  String _fmtKg(double kg) =>
      kg >= 1000 ? '${(kg / 1000).toStringAsFixed(1)} t'
                 : '${kg.toStringAsFixed(1)} kg';

  String _fmtL(double l) =>
      l >= 1000 ? '${(l / 1000).toStringAsFixed(1)} kL'
                : '${l.toStringAsFixed(0)} L';

  String _fmtKwh(double kwh) => '${kwh.toStringAsFixed(0)} kWh';
}

// ══════════════ ACHIEVEMENT MODAL (unchanged) ══════════════
class _AchievementModal extends StatefulWidget {
  final _Achievement achievement;
  const _AchievementModal({required this.achievement});

  @override
  State<_AchievementModal> createState() => _AchievementModalState();
}

class _AchievementModalState extends State<_AchievementModal>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  late Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 450));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final a = widget.achievement;
    return FadeTransition(
      opacity: _fade,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12),
            blurRadius: 30, offset: const Offset(0, -4))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: AppColors.border,
                borderRadius: BorderRadius.circular(2))),

            ScaleTransition(
              scale: _scale,
              child: Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  color: a.unlocked ? AppColors.green6 : AppColors.green7,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: a.unlocked ? AppColors.green4 : AppColors.border,
                    width: 3),
                  boxShadow: a.unlocked
                      ? [BoxShadow(color: AppColors.green.withOpacity(0.20),
                          blurRadius: 24, spreadRadius: 4)]
                      : []),
                child: Center(child: Text(a.emoji,
                  style: const TextStyle(fontSize: 42))),
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: a.unlocked ? AppColors.green6 : const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(20)),
              child: Text(a.unlocked ? '✅ Unlocked' : '🔒 Locked',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                  color: a.unlocked ? AppColors.green : AppColors.amber))),

            const SizedBox(height: 12),

            Text(a.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                color: AppColors.t1)),

            const SizedBox(height: 6),

            Text(a.fullDesc,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.t3,
                height: 1.6)),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.green7,
                borderRadius: BorderRadius.circular(14)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    a.unlocked
                        ? '+${a.points} Eco Points Earned!'
                        : '${a.points} Eco Points on unlock',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: a.unlocked ? AppColors.green : AppColors.t3)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  gradient: a.unlocked
                      ? const LinearGradient(
                          colors: [AppColors.green, AppColors.green2],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight)
                      : null,
                  color: a.unlocked ? null : AppColors.green7,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: a.unlocked
                      ? [BoxShadow(color: AppColors.green.withOpacity(0.30),
                          blurRadius: 16, offset: const Offset(0, 5))]
                      : []),
                child: Text(a.unlocked ? 'Awesome! 🎉' : 'Keep Going 💪',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                    color: a.unlocked ? Colors.white : AppColors.green)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════ DATA MODELS ══════════════
class _EcoScore {
  final int    score;
  final double scoreProgress;
  final String scoreDelta;
  const _EcoScore({required this.score, required this.scoreProgress,
      required this.scoreDelta});
  factory _EcoScore.fromJson(Map<String, dynamic> j) => _EcoScore(
    score:         (j['score'] as num).toInt(),
    scoreProgress: (j['scoreProgress'] as num).toDouble(),
    scoreDelta:    j['scoreDelta'] ?? '',
  );
}

class _ChartPoint {
  final String label;
  final double value;
  final double rawKg;
  const _ChartPoint({required this.label, required this.value,
      required this.rawKg});
  factory _ChartPoint.fromJson(Map<String, dynamic> j) => _ChartPoint(
    label: j['label'] ?? '',
    value: (j['value'] as num).toDouble(),
    rawKg: (j['rawKg'] as num).toDouble(),
  );
}

class _Metrics {
  final double carbonSavedKg, wasteDivertedKg, waterSavedL, energyCutKwh;
  final String carbonDelta,  wasteDelta,      waterDelta,   energyDelta;
  final double carbonProgress, wasteProgress, waterProgress, energyProgress;
  const _Metrics({
    required this.carbonSavedKg,   required this.carbonDelta,   required this.carbonProgress,
    required this.wasteDivertedKg, required this.wasteDelta,    required this.wasteProgress,
    required this.waterSavedL,     required this.waterDelta,    required this.waterProgress,
    required this.energyCutKwh,    required this.energyDelta,   required this.energyProgress,
  });
  factory _Metrics.fromJson(Map<String, dynamic> j) => _Metrics(
    carbonSavedKg:   (j['carbonSavedKg']   as num).toDouble(),
    carbonDelta:      j['carbonDelta']  ?? '',
    carbonProgress:  (j['carbonProgress']  as num).toDouble(),
    wasteDivertedKg: (j['wasteDivertedKg'] as num).toDouble(),
    wasteDelta:       j['wasteDelta']   ?? '',
    wasteProgress:   (j['wasteProgress']   as num).toDouble(),
    waterSavedL:     (j['waterSavedL']     as num).toDouble(),
    waterDelta:       j['waterDelta']   ?? '',
    waterProgress:   (j['waterProgress']   as num).toDouble(),
    energyCutKwh:    (j['energyCutKwh']    as num).toDouble(),
    energyDelta:      j['energyDelta']  ?? '',
    energyProgress:  (j['energyProgress']  as num).toDouble(),
  );
}

class _Achievement {
  final String emoji, title, desc, fullDesc;
  final bool   unlocked;
  final int    points;
  const _Achievement({required this.emoji, required this.title,
      required this.desc, required this.fullDesc, required this.unlocked,
      required this.points});
  factory _Achievement.fromJson(Map<String, dynamic> j) => _Achievement(
    emoji:    j['emoji']    ?? '🏆',
    title:    j['title']    ?? '',
    desc:     j['desc']     ?? '',
    fullDesc: j['fullDesc'] ?? '',
    unlocked: j['unlocked'] ?? false,
    points:   (j['points']  as num?)?.toInt() ?? 0,
  );
}