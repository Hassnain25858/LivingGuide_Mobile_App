import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String emoji;
  final String title;
  final String duration;
  final String views;
  final String category;
  final Color bg;

  const VideoPlayerScreen({
    super.key,
    required this.emoji,
    required this.title,
    required this.duration,
    required this.views,
    required this.category,
    required this.bg,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  bool _showControls = true;
  double _progress = 0.0;       // 0.0 – 1.0
  int _elapsed = 0;             // seconds
  int _totalSeconds = 0;
  Timer? _timer;
  bool _liked = false;
  bool _saved = false;

  late AnimationController _playCtrl;
  late Animation<double> _playAnim;

  @override
  void initState() {
    super.initState();
    _totalSeconds = _parseDuration(widget.duration);

    _playCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 250));
    _playAnim = CurvedAnimation(parent: _playCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _playCtrl.dispose();
    super.dispose();
  }

  int _parseDuration(String d) {
    final parts = d.split(':');
    if (parts.length == 2) {
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }
    return 600;
  }

  String _formatTime(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _playCtrl.forward();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_elapsed < _totalSeconds) {
            _elapsed++;
            _progress = _elapsed / _totalSeconds;
          } else {
            _playing = false;
            _playCtrl.reverse();
            _timer?.cancel();
          }
        });
      });
    } else {
      _playCtrl.reverse();
      _timer?.cancel();
    }

    // auto-hide controls after 3s
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _playing) setState(() => _showControls = false);
    });
  }

  void _seek(double value) {
    setState(() {
      _progress = value;
      _elapsed = (value * _totalSeconds).toInt();
    });
  }

  void _tapVideo() {
    setState(() => _showControls = !_showControls);
    if (_showControls && _playing) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _playing) setState(() => _showControls = false);
      });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // ── Video player area ──
          GestureDetector(
            onTap: _tapVideo,
            child: Container(
              width: double.infinity,
              height: 240,
              color: Colors.black,
              child: Stack(
                children: [
                  // Video "frame" — emoji placeholder
                  Container(
                    color: widget.bg.withOpacity(0.85),
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: _playing ? 0.9 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Text(widget.emoji,
                          style: const TextStyle(fontSize: 90)),
                      ),
                    ),
                  ),

                  // Overlay gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.45),
                          Colors.transparent,
                          Colors.black.withOpacity(0.70),
                        ],
                      ),
                    ),
                  ),

                  // Controls overlay
                  AnimatedOpacity(
                    opacity: _showControls ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: Column(
                      children: [
                        // Top bar
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    width: 34, height: 34,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.45),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Text('‹',
                                        style: TextStyle(
                                          fontSize: 22, fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        )),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(widget.category,
                                    style: const TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    )),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Centre play/pause + skip
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Rewind 10s
                            GestureDetector(
                              onTap: () => setState(() {
                                _elapsed = (_elapsed - 10).clamp(0, _totalSeconds);
                                _progress = _elapsed / _totalSeconds;
                              }),
                              child: Container(
                                width: 42, height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text('⏪',
                                    style: TextStyle(fontSize: 18))),
                              ),
                            ),
                            const SizedBox(width: 24),
                            // Play/Pause
                            GestureDetector(
                              onTap: _togglePlay,
                              child: Container(
                                width: 60, height: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.green.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.green.withOpacity(0.4),
                                      blurRadius: 20, spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: Text(
                                      _playing ? '⏸' : '▶',
                                      key: ValueKey(_playing),
                                      style: const TextStyle(
                                        fontSize: 26, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            // Forward 10s
                            GestureDetector(
                              onTap: () => setState(() {
                                _elapsed = (_elapsed + 10).clamp(0, _totalSeconds);
                                _progress = _elapsed / _totalSeconds;
                              }),
                              child: Container(
                                width: 42, height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text('⏩',
                                    style: TextStyle(fontSize: 18))),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Bottom seek bar
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: Column(
                            children: [
                              SliderTheme(
                                data: SliderThemeData(
                                  trackHeight: 3,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 14),
                                  activeTrackColor: AppColors.green,
                                  inactiveTrackColor: Colors.white.withOpacity(0.25),
                                  thumbColor: Colors.white,
                                  overlayColor: AppColors.green.withOpacity(0.25),
                                ),
                                child: Slider(
                                  value: _progress,
                                  onChanged: _seek,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_formatTime(_elapsed),
                                      style: const TextStyle(
                                        fontSize: 11, color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                      )),
                                    Text(_formatTime(_totalSeconds),
                                      style: const TextStyle(
                                        fontSize: 11, color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                      )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Info section ──
          Expanded(
            child: Container(
              color: AppColors.bg,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(widget.title,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18, fontWeight: FontWeight.w800,
                        color: AppColors.t1,
                      )),
                    const SizedBox(height: 8),

                    // Meta row
                    Row(
                      children: [
                        EcoTagPlain(label: widget.category),
                        const SizedBox(width: 8),
                        Text('${widget.views} • ${widget.duration}',
                          style: const TextStyle(
                            fontSize: 11, color: AppColors.t4,
                            fontWeight: FontWeight.w600,
                          )),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Actions row
                    Row(
                      children: [
                        _actionBtn(
                          icon: _liked ? '💚' : '🤍',
                          label: _liked ? 'Liked' : 'Like',
                          active: _liked,
                          onTap: () {
                            setState(() => _liked = !_liked);
                            if (_liked) _toast('Liked! 💚');
                          },
                        ),
                        const SizedBox(width: 9),
                        _actionBtn(
                          icon: _saved ? '🔖' : '➕',
                          label: _saved ? 'Saved' : 'Save',
                          active: _saved,
                          onTap: () {
                            setState(() => _saved = !_saved);
                            _toast(_saved ? 'Saved to library! 🔖' : 'Removed from library');
                          },
                        ),
                        const SizedBox(width: 9),
                        _actionBtn(
                          icon: '🔗',
                          label: 'Share',
                          active: false,
                          onTap: () => _toast('Link copied! 🔗'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 16),

                    // About section
                    const Text('About this video',
                      style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800,
                        color: AppColors.t1,
                      )),
                    const SizedBox(height: 8),
                    Text(
                      'In this EcoLiving video, we break down everything you need to know about "${widget.title}". '
                      'Practical tips, real data, and actionable steps you can take today to reduce your environmental impact. '
                      'Join ${widget.views} viewers who are already on the path to sustainable living.',
                      style: const TextStyle(
                        fontSize: 13, color: AppColors.t3, height: 1.6),
                    ),

                    const SizedBox(height: 20),

                    // Channel info
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.green.withOpacity(0.08),
                            blurRadius: 10, offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.green6, shape: BoxShape.circle),
                            child: const Center(
                              child: Text('🌿', style: TextStyle(fontSize: 22))),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('EcoLiving Channel',
                                  style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700,
                                    color: AppColors.t1,
                                  )),
                                Text('Sustainable living for everyone',
                                  style: TextStyle(
                                    fontSize: 11, color: AppColors.t4)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.green6,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('Follow',
                              style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700,
                                color: AppColors.green,
                              )),
                          ),
                        ],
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

  Widget _actionBtn({
    required String icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.green6 : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AppColors.green4 : AppColors.border),
          ),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 3),
              Text(label,
                style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w700,
                  color: active ? AppColors.green : AppColors.t3,
                )),
            ],
          ),
        ),
      ),
    );
  }
}

// Simple tag widget without context dependency
class EcoTagPlain extends StatelessWidget {
  final String label;
  const EcoTagPlain({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.green6,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
        style: const TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green)),
    );
  }
}
