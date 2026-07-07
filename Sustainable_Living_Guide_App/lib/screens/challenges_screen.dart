import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';
import 'challenge_detail_screen.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  int  _tabIndex = 0;
  List _allChallenges = [];
  List _myChallenges  = [];
  bool _loading       = true;

  // ── Computed ──
  int get _completedCount =>
      _myChallenges.where((c) => c['completed'] == true).length;

  int get _ptsEarned => _myChallenges
      .where((c) => c['completed'] == true)
      .fold(0, (sum, c) => sum + ((c['challenge']?['ecoPoints'] ?? 0) as int));

  List get _activeChallenges =>
      _myChallenges.where((uc) => uc['completed'] == false).toList();

  List get _availableChallenges {
    final joinedIds =
        _myChallenges.map((uc) => uc['challenge']?['id']).toSet();
    return _allChallenges
        .where((c) => !joinedIds.contains(c['id']))
        .toList();
  }

  List get _completedChallenges =>
      _myChallenges.where((c) => c['completed'] == true).toList();

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  Future<void> _fetchAll() async {
    setState(() => _loading = true);
    await Future.wait([_fetchChallenges(), _fetchMyChallenges()]);
    if (mounted) setState(() => _loading = false);
  }

  // GET /api/challenges
  Future<void> _fetchChallenges() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200 && mounted) {
        setState(() => _allChallenges = jsonDecode(res.body));
      }
    } catch (_) {}
  }

  // GET /api/challenges/my
  Future<void> _fetchMyChallenges() async {
    try {
      final headers = await ApiService.authHeaders();
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges/my'),
              headers: headers)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200 && mounted) {
        setState(() => _myChallenges = jsonDecode(res.body));
      }
    } catch (_) {}
  }

  List<Color> _categoryColors(String? category) {
    switch ((category ?? '').toLowerCase()) {
      case 'plastic':   return [const Color(0xFF1B5E20), const Color(0xFF2E7D32)];
      case 'food':      return [const Color(0xFF4A148C), const Color(0xFF7B1FA2)];
      case 'transport': return [const Color(0xFF0D47A1), const Color(0xFF1565C0)];
      case 'energy':    return [const Color(0xFFE65100), const Color(0xFFF57F17)];
      case 'water':     return [const Color(0xFF006064), const Color(0xFF00838F)];
      case 'general':   return [const Color(0xFF33691E), const Color(0xFF558B2F)];
      default:          return [const Color(0xFF37474F), const Color(0xFF546E7A)];
    }
  }

  String _daysLeft(String? endDateStr) {
    if (endDateStr == null) return '';
    final end  = DateTime.tryParse(endDateStr);
    if (end == null) return '';
    final diff = end.difference(DateTime.now()).inDays;
    if (diff <= 0) return 'Ending today';
    if (diff == 1) return '1 day';
    return '$diff days';
  }

  // ── Open ChallengeDetailScreen (no userChallengeId) ──
  void _openDetail(Map c, {double existingProgress = 0.0}) {
    final colors = _categoryColors(c['category']);
    final tasks  = List<Map<String, dynamic>>.from(c['tasks'] ?? []);
    final tips   = List<String>.from(c['tips'] ?? []);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChallengeDetailScreen(
          challengeId: c['id'],
          challenge: EcoChallenge(
            emoji:        c['emoji'] ?? '🌿',
            name:         c['title'] ?? '',
            description:  c['description'] ?? '',
            daysLeft:     _daysLeft(c['endDate']),
            progress:     existingProgress,
            colors:       colors,
            ecoPoints:    c['ecoPoints'] ?? 0,
            duration:     c['duration'] ?? '',
            participants: c['totalParticipants'] ?? 0,
            steps:        tasks.map((t) => (t['title'] ?? '').toString()).toList(),
            stepIds:      tasks.map((t) => (t['id'] ?? '').toString()).toList(),
            tips:         tips,
          ),
        ),
      ),
    ).then((_) => _fetchAll());
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: AppColors.t1,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '🏆 Challenges'),

          // ── Tabs ──
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.green7,
              borderRadius: BorderRadius.circular(13)),
            child: Row(children: [
              _tab('Active (${_activeChallenges.length})', 0),
              _tab('Available', 1),
              _tab('Completed', 2),
            ]),
          ),

          const SizedBox(height: 12),

          // ── Stats ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              _miniStat('${_allChallenges.length}', 'Total',     AppColors.green),
              const SizedBox(width: 10),
              _miniStat('$_completedCount',          'Completed', const Color(0xFF6A1B9A)),
              const SizedBox(width: 10),
              _miniStat('$_ptsEarned',               'Pts Earned',AppColors.amber),
            ]),
          ),

          const SizedBox(height: 4),

          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.green))
                : RefreshIndicator(
                    color: AppColors.green,
                    onRefresh: _fetchAll,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _tabIndex == 0
                          ? _buildActiveList()
                          : _tabIndex == 1
                              ? _buildAvailableList()
                              : _buildCompletedList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String label, int idx) {
    final on = _tabIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: on ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: on
                ? [BoxShadow(
                    color: Colors.black.withOpacity(0.08), blurRadius: 8)]
                : []),
          child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700,
              color: on ? AppColors.green : AppColors.t3)),
        ),
      ),
    );
  }

  Widget _miniStat(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text(val,
            style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          Text(label,
            style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.t3)),
        ]),
      ),
    );
  }

  // ══ ACTIVE TAB ══
  Widget _buildActiveList() {
    if (_activeChallenges.isEmpty) {
      return _emptyState('🎯', 'No Active Challenges',
        'Join a challenge from "Available" tab!',
        showBtn: true, btnLabel: 'Browse Available',
        btnAction: () => setState(() => _tabIndex = 1));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _activeChallenges.map((uc) {
          final c           = uc['challenge'] as Map? ?? {};
          final progressPct = (uc['progressPct'] ?? 0) as int;
          final progress    = progressPct / 100.0;
          final colors      = _categoryColors(c['category']);

          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: GestureDetector(
              onTap: () => _openDetail(c, existingProgress: progress),
              child: _challengeCard(
                c: c, colors: colors,
                badge: '$progressPct%',
                footer: Column(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress, minHeight: 6,
                      backgroundColor: AppColors.green5,
                      valueColor: AlwaysStoppedAnimation<Color>(colors[1]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Text('👥 ${c['totalParticipants'] ?? 0} joined',
                      style: const TextStyle(fontSize: 11,
                        color: AppColors.t3, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    _viewBtn('Continue →', () =>
                        _openDetail(c, existingProgress: progress)),
                  ]),
                ]),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ══ AVAILABLE TAB ══
  Widget _buildAvailableList() {
    if (_availableChallenges.isEmpty) {
      return _emptyState('🎉', 'All Joined!',
        'You\'ve joined all available challenges!');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: _availableChallenges.map((c) {
          final colors   = _categoryColors(c['category']);
          final daysLeft = _daysLeft(c['endDate']);

          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: GestureDetector(
              onTap: () => _openDetail(c),
              child: _challengeCard(
                c: c, colors: colors,
                badge: c['duration'] ?? daysLeft,
                footer: Row(children: [
                  Text('👥 ${c['totalParticipants'] ?? 0} joined',
                    style: const TextStyle(fontSize: 11,
                      color: AppColors.t3, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  _viewBtn('View Challenge', () => _openDetail(c)),
                ]),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ══ COMPLETED TAB ══
  Widget _buildCompletedList() {
    if (_completedChallenges.isEmpty) {
      return _emptyState('🏅', 'No Completed Challenges Yet',
        'Join a challenge and complete it to earn eco points!',
        showBtn: true, btnLabel: 'Browse Challenges',
        btnAction: () => setState(() => _tabIndex = 1));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          // Trophy summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6A1B9A), Color(0xFF9C27B0)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Text('🏆', style: TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  '$_completedCount Challenge${_completedCount == 1 ? '' : 's'} Completed!',
                  style: const TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w800, color: Colors.white)),
                Text('$_ptsEarned Eco Points Earned 🌿',
                  style: TextStyle(fontSize: 12,
                    color: Colors.white.withOpacity(0.80))),
              ]),
            ]),
          ),

          ..._completedChallenges.map((uc) {
            final c      = uc['challenge'] as Map? ?? {};
            final colors = _categoryColors(c['category']);
            final completedAt = uc['completedAt'] != null
                ? _formatDate(uc['completedAt'].toString())
                : 'Completed';

            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF6A1B9A).withOpacity(0.20)),
                  boxShadow: [BoxShadow(
                    color: AppColors.green.withOpacity(0.08),
                    blurRadius: 10, offset: const Offset(0, 2))]),
                child: Column(children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20))),
                    child: Row(children: [
                      Text(c['emoji'] ?? '🌿',
                        style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['title'] ?? '',
                            style: const TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w800, color: Colors.white)),
                          Text(completedAt,
                            style: TextStyle(fontSize: 11,
                              color: Colors.white.withOpacity(0.75))),
                        ],
                      )),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(20)),
                        child: const Row(children: [
                          Text('✅', style: TextStyle(fontSize: 12)),
                          SizedBox(width: 4),
                          Text('Done', style: TextStyle(fontSize: 11,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                        ]),
                      ),
                    ]),
                  ),
                  // Footer
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                    child: Row(children: [
                      const Text('100%',
                        style: TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6A1B9A))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: const LinearProgressIndicator(
                            value: 1.0, minHeight: 6,
                            backgroundColor: Color(0xFFE1BEE7),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF9C27B0)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('+${c['ecoPoints'] ?? 0} pts',
                        style: const TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amber)),
                    ]),
                  ),
                ]),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ══ SHARED CARD BUILDER ══
  Widget _challengeCard({
    required Map c,
    required List<Color> colors,
    required String badge,
    required Widget footer,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppColors.green.withOpacity(0.10),
          blurRadius: 12, offset: const Offset(0, 2))]),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors,
              begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20))),
          child: Row(children: [
            Text(c['emoji'] ?? '🌿',
              style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c['title'] ?? '',
                  style: const TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w800, color: Colors.white)),
                Text(c['description'] ?? '',
                  style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.75), height: 1.3),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.20),
                borderRadius: BorderRadius.circular(20)),
              child: Text(badge,
                style: const TextStyle(fontSize: 11,
                  fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ]),
        ),
        // Footer
        Padding(
          padding: const EdgeInsets.all(14),
          child: footer),
      ]),
    );
  }

  Widget _viewBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.green,
          borderRadius: BorderRadius.circular(20)),
        child: Text(label,
          style: const TextStyle(fontSize: 11,
            fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }

  Widget _emptyState(String emoji, String title, String sub,
      {bool showBtn = false, String btnLabel = '', VoidCallback? btnAction}) {
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 60)),
        const SizedBox(height: 14),
        Text(title,
          style: const TextStyle(fontSize: 17,
            fontWeight: FontWeight.w800, color: AppColors.t1),
          textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(sub,
          style: const TextStyle(fontSize: 13, color: AppColors.t3),
          textAlign: TextAlign.center),
        if (showBtn && btnAction != null) ...[
          const SizedBox(height: 18),
          GestureDetector(
            onTap: btnAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(13)),
              child: Text(btnLabel,
                style: const TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ]),
    );
  }

  String _formatDate(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return 'Completed';
    return 'Completed ${dt.day}/${dt.month}/${dt.year}';
  }
}