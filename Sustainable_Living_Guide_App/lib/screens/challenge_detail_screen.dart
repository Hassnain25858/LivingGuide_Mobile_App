import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

// ══════════════ CHALLENGE DATA MODEL ══════════════
class EcoChallenge {
  final String emoji;
  final String name;
  final String description;
  final String daysLeft;
  final double progress;
  final List<Color> colors;
  final int ecoPoints;
  final String duration;
  final List<String> steps;
  final List<String> stepIds;
  final List<String> tips;
  final int participants;

  const EcoChallenge({
    required this.emoji,
    required this.name,
    required this.description,
    required this.daysLeft,
    required this.progress,
    required this.colors,
    required this.ecoPoints,
    required this.duration,
    required this.steps,
    required this.tips,
    required this.participants,
    this.stepIds = const [],
  });
}

// ══════════════ CHALLENGE DETAIL SCREEN ══════════════
class ChallengeDetailScreen extends StatefulWidget {
  final EcoChallenge challenge;
  final String? challengeId;

  const ChallengeDetailScreen({
    super.key,
    required this.challenge,
    this.challengeId,
  });

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  bool _joined        = false;
  bool _joinLoading   = false;
  bool _stateLoading  = true;
  bool _allCompleted  = false;
  int  _participants  = 0;
  final List<bool> _completedSteps = [];

  @override
  void initState() {
    super.initState();
    _participants = widget.challenge.participants;
    _completedSteps.addAll(
      List.generate(widget.challenge.steps.length, (_) => false),
    );
    _loadState();
  }

  Future<void> _loadState() async {
    if (widget.challengeId == null) {
      setState(() => _stateLoading = false);
      return;
    }
    try {
      final headers = await ApiService.authHeaders();

      // 1. Challenge latest data
      final challengeRes = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges/${widget.challengeId}'))
          .timeout(const Duration(seconds: 10));

      if (challengeRes.statusCode == 200 && mounted) {
        final data = jsonDecode(challengeRes.body);
        setState(() => _participants = data['totalParticipants'] ?? _participants);
      }

      // 2. Join status
      final myRes = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges/my'), headers: headers)
          .timeout(const Duration(seconds: 10));

      if (myRes.statusCode == 200 && mounted) {
        final List data = jsonDecode(myRes.body);
        final alreadyJoined = data.any((uc) =>
            uc['challenge'] != null &&
            uc['challenge']['id'] == widget.challengeId);
        setState(() => _joined = alreadyJoined);
      }

      // 3. Task progress
      final taskRes = await http
          .get(
            Uri.parse('${ApiService.baseUrl}/challenges/${widget.challengeId}/tasks/my'),
            headers: headers)
          .timeout(const Duration(seconds: 10));

      if (taskRes.statusCode == 200 && mounted) {
        final List taskData = jsonDecode(taskRes.body);
        if (taskData.length == _completedSteps.length) {
          setState(() {
            for (int i = 0; i < taskData.length; i++) {
              _completedSteps[i] = taskData[i]['isCompleted'] == true;
            }
          });
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _stateLoading = false;
        _checkAllCompleted();
      });
    }
  }

  void _checkAllCompleted() {
    _allCompleted = _completedSteps.isNotEmpty &&
        _completedSteps.every((s) => s);
  }

  Future<void> _toggleTask(int index) async {
    final done   = _completedSteps[index];
    final taskId = index < widget.challenge.stepIds.length
        ? widget.challenge.stepIds[index]
        : null;

    if (!done) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Task Complete?',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.t1)),
          content: Text(
            'Did you complete:\n"${widget.challenge.steps[index]}"?',
            style: const TextStyle(fontSize: 13, color: AppColors.t3, height: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not yet',
                style: TextStyle(color: AppColors.t3, fontWeight: FontWeight.w600))),
            GestureDetector(
              onTap: () => Navigator.pop(ctx, true),
              child: Container(
                margin: const EdgeInsets.only(right: 8, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(10)),
                child: const Text('Yes, Done! ✓',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() {
      _completedSteps[index] = !done;
      _checkAllCompleted();
    });

    if (_allCompleted) {
      _showChallengeCompleteDialog();
      await _updateEcoScore();
    }

    if (taskId == null || taskId.isEmpty) {
      if (!done) _toast('Task completed! 🌿');
      return;
    }

    try {
      final headers = await ApiService.authHeaders();
      if (!done) {
        final res = await http.post(
          Uri.parse('${ApiService.baseUrl}/challenges/tasks/complete'),
          headers: headers,
          body: jsonEncode({'challengeTaskId': taskId}),
        ).timeout(const Duration(seconds: 10));

        if (res.statusCode != 200 && res.statusCode != 409) {
          if (mounted) {
            setState(() { _completedSteps[index] = done; _checkAllCompleted(); });
          }
          _toast('Could not save. Try again.');
        }
      } else {
        final res = await http.delete(
          Uri.parse('${ApiService.baseUrl}/challenges/tasks/uncomplete/$taskId'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));

        if (res.statusCode != 200) {
          if (mounted) {
            setState(() { _completedSteps[index] = done; _checkAllCompleted(); });
          }
          _toast('Could not update. Try again.');
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() { _completedSteps[index] = done; _checkAllCompleted(); });
      }
      _toast('Server se connect nahi ho saka.');
    }
  }

  void _showChallengeCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            const Text('Challenge Complete!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
                color: AppColors.t1),
              textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'You completed "${widget.challenge.name}" and earned +${widget.challenge.ecoPoints} Eco Points!',
              style: const TextStyle(fontSize: 13, color: AppColors.t3, height: 1.5),
              textAlign: TextAlign.center),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: widget.challenge.colors),
                  borderRadius: BorderRadius.circular(13)),
                child: const Text('Awesome! 🌿',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white,
                    fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateEcoScore() async {
    try {
      final user = await ApiService.getUser();
      if (user == null) return;
      final currentScore = user['ecoScore'] ?? 0;
      final newScore     = currentScore + widget.challenge.ecoPoints;
      user['ecoScore']   = newScore;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user));
    } catch (_) {}
  }

  Future<void> _joinChallenge() async {
    if (widget.challengeId == null) {
      _toast('Challenge ID missing');
      return;
    }
    setState(() => _joinLoading = true);
    try {
      final headers  = await ApiService.authHeaders();
      final response = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/challenges/join'),
            headers: headers,
            body: jsonEncode({'challengeId': widget.challengeId}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        setState(() {
          _joined      = true;
          _joinLoading = false;
          _participants = _participants + 1;
        });
        _toast('${widget.challenge.name} joined! Good luck 🌿');
      } else if (response.statusCode == 409) {
        setState(() { _joined = true; _joinLoading = false; });
        _toast('Already joined this challenge!');
      } else {
        setState(() => _joinLoading = false);
        _toast('Something went wrong. Try again.');
      }
    } catch (e) {
      setState(() => _joinLoading = false);
      _toast('Server se connect nahi ho saka.');
    }
  }

  Future<void> _leaveChallenge() async {
    if (widget.challengeId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Leave Challenge?',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.t1)),
        content: Text(
          'Are you sure you want to leave "${widget.challenge.name}"? Your completed tasks will be reset.',
          style: const TextStyle(fontSize: 13, color: AppColors.t3, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
              style: TextStyle(color: AppColors.t3, fontWeight: FontWeight.w600))),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              margin: const EdgeInsets.only(right: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.red.shade400,
                borderRadius: BorderRadius.circular(10)),
              child: const Text('Leave',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _joinLoading = true);
    try {
      final headers = await ApiService.authHeaders();

      for (int i = 0; i < widget.challenge.stepIds.length; i++) {
        if (i < _completedSteps.length && _completedSteps[i]) {
          await http.delete(
            Uri.parse('${ApiService.baseUrl}/challenges/tasks/uncomplete/${widget.challenge.stepIds[i]}'),
            headers: headers,
          ).timeout(const Duration(seconds: 10));
        }
      }

      final response = await http
          .delete(
            Uri.parse('${ApiService.baseUrl}/challenges/leave/${widget.challengeId}'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        setState(() {
          _joined       = false;
          _joinLoading  = false;
          _allCompleted = false;
          _participants = (_participants - 1).clamp(0, 99999);
          for (int i = 0; i < _completedSteps.length; i++) {
            _completedSteps[i] = false;
          }
        });
        _toast('Left the challenge');
      } else {
        setState(() => _joinLoading = false);
        _toast('Something went wrong. Try again.');
      }
    } catch (e) {
      setState(() => _joinLoading = false);
      _toast('Server se connect nahi ho saka.');
    }
  }

  Future<void> _toggleJoin() async {
    if (_allCompleted) {
      _toast('Challenge already completed! 🏆');
      return;
    }
    if (_joined) {
      await _leaveChallenge();
    } else {
      await _joinChallenge();
    }
  }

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

  double get _currentProgress {
    if (_completedSteps.isEmpty) return 0.0;
    return _completedSteps.where((s) => s).length / _completedSteps.length;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: c.colors,
                      ),
                    ),
                    child: SafeArea(
                      child: Stack(
                        children: [
                          Positioned(top: -40, right: -40,
                            child: Container(width: 160, height: 160,
                              decoration: BoxDecoration(shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.06)))),
                          Positioned(bottom: -20, left: -20,
                            child: Container(width: 100, height: 100,
                              decoration: BoxDecoration(shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.05)))),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.emoji, style: const TextStyle(fontSize: 48)),
                                const SizedBox(height: 8),
                                Text(c.name,
                                  style: const TextStyle(fontFamily: 'Poppins',
                                    fontSize: 22, fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(c.description,
                                  style: TextStyle(fontSize: 12.5,
                                    color: Colors.white.withOpacity(0.7), height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                backgroundColor: c.colors[0],

                // ── KEY FIX: back button — pop ya /challenges ──
                leading: GestureDetector(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacementNamed(context, '/challenges');
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(11)),
                    child: const Center(
                      child: Text('‹', style: TextStyle(fontSize: 22,
                        fontWeight: FontWeight.w700, color: Colors.white))),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: _stateLoading
                  ? const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(child: CircularProgressIndicator()))
                  : Column(
                      children: [
                        // Stats
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Row(children: [
                            _statTile('⏳', c.daysLeft,         'Remaining'),
                            _divider(),
                            _statTile('🏆', '+${c.ecoPoints}',  'Eco Points'),
                            _divider(),
                            _statTile('📅', c.duration,         'Duration'),
                            _divider(),
                            _statTile('👥', '$_participants',    'Joined'),
                          ]),
                        ),

                        const SizedBox(height: 8),

                        // Progress
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('📊 Your Progress',
                                    style: TextStyle(fontSize: 13,
                                      fontWeight: FontWeight.w800, color: AppColors.t1)),
                                  Text('${(_currentProgress * 100).toInt()}%',
                                    style: const TextStyle(fontSize: 13,
                                      fontWeight: FontWeight.w800, color: AppColors.green)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: _currentProgress, minHeight: 10,
                                  backgroundColor: AppColors.green6,
                                  valueColor: AlwaysStoppedAnimation<Color>(c.colors[0]),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_completedSteps.where((s) => s).length} of ${_completedSteps.length} tasks completed',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.t4)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Daily Tasks
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('📝 Daily Tasks',
                                style: TextStyle(fontSize: 13,
                                  fontWeight: FontWeight.w800, color: AppColors.t1)),
                              const SizedBox(height: 12),
                              if (c.steps.isEmpty)
                                const Text('No tasks available',
                                  style: TextStyle(fontSize: 13, color: AppColors.t4))
                              else
                                ...List.generate(c.steps.length, (i) => _taskRow(i)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tips
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('💡 Tips for Success',
                                style: TextStyle(fontSize: 13,
                                  fontWeight: FontWeight.w800, color: AppColors.t1)),
                              const SizedBox(height: 12),
                              if (c.tips.isEmpty)
                                const Text('No tips available',
                                  style: TextStyle(fontSize: 13, color: AppColors.t4))
                              else
                                ...c.tips.map((tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 28, height: 28,
                                        margin: const EdgeInsets.only(right: 10, top: 1),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: c.colors),
                                          borderRadius: BorderRadius.circular(8)),
                                        child: const Center(
                                          child: Text('💡',
                                            style: TextStyle(fontSize: 13)))),
                                      Expanded(
                                        child: Text(tip,
                                          style: const TextStyle(fontSize: 12.5,
                                            color: AppColors.t2, height: 1.55))),
                                    ],
                                  ),
                                )),
                            ],
                          ),
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
              ),
            ],
          ),

          // Bottom bar
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 16, offset: const Offset(0, -3))]),
              child: GestureDetector(
                onTap: _joinLoading ? null : _toggleJoin,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: (_joined || _allCompleted || _joinLoading)
                      ? null
                      : LinearGradient(colors: c.colors,
                          begin: Alignment.topLeft, end: Alignment.bottomRight),
                    color: _allCompleted
                      ? const Color(0xFFFFD700).withOpacity(0.15)
                      : _joined
                        ? AppColors.green7
                        : _joinLoading ? AppColors.green6 : null,
                    borderRadius: BorderRadius.circular(14),
                    border: _allCompleted
                      ? Border.all(color: const Color(0xFFFFD700), width: 1.5)
                      : _joined
                        ? Border.all(color: AppColors.green, width: 1.5)
                        : null,
                    boxShadow: (_joined || _allCompleted || _joinLoading) ? null : [
                      BoxShadow(color: c.colors[0].withOpacity(0.35),
                        blurRadius: 20, offset: const Offset(0, 6))],
                  ),
                  child: _joinLoading
                    ? const Center(child: SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: AppColors.green)))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _allCompleted ? '🏆' : _joined ? '✅' : '🏆',
                            style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(
                            _allCompleted
                              ? 'Challenge Completed! 🎉'
                              : _joined
                                ? 'Challenge Joined!'
                                : 'Join This Challenge',
                            style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700,
                              color: _allCompleted
                                ? const Color(0xFFB8860B)
                                : _joined ? AppColors.green : Colors.white)),
                        ],
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskRow(int index) {
    final done = _completedSteps[index];
    return GestureDetector(
      onTap: () => _toggleTask(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: done ? AppColors.green7 : AppColors.bg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: done ? AppColors.green4 : AppColors.border, width: 1.5)),
        child: Row(
          children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: done ? AppColors.green : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? AppColors.green : AppColors.border, width: 2)),
              child: done
                ? const Center(child: Text('✓',
                    style: TextStyle(fontSize: 12,
                      fontWeight: FontWeight.w800, color: Colors.white)))
                : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(widget.challenge.steps[index],
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: done ? AppColors.t3 : AppColors.t1,
                  decoration: done ? TextDecoration.lineThrough : null)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 3),
          Text(value,
            style: const TextStyle(fontSize: 13,
              fontWeight: FontWeight.w800, color: AppColors.t1),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.t4)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 36, color: AppColors.border);
}