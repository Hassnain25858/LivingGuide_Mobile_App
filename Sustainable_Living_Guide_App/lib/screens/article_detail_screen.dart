import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class ArticleDetailScreen extends StatefulWidget {
  final String emoji;
  final String title;
  final String desc;
  final String readTime;
  final String category;
  final Color bg;
  final Color accent;
  final String body;

  const ArticleDetailScreen({
    super.key,
    required this.emoji,
    required this.title,
    required this.desc,
    required this.readTime,
    required this.category,
    required this.bg,
    required this.accent,
    required this.body,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _bookmarked = false;
  bool _liked = false;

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
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero banner ──
            Container(
              color: widget.bg,
              child: Stack(
                children: [
                  // Decorative blob
                  Positioned(
                    top: -40, right: -40,
                    child: Container(
                      width: 180, height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.accent.withOpacity(0.08),
                      ),
                    ),
                  ),

                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top bar: back + bookmark
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Center(
                                  child: Text('‹',
                                    style: TextStyle(
                                      fontSize: 24, fontWeight: FontWeight.w700,
                                      color: AppColors.t2,
                                    )),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() => _bookmarked = !_bookmarked);
                                _toast(_bookmarked ? 'Bookmarked! 🔖' : 'Bookmark removed');
                              },
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Center(
                                  child: Text(_bookmarked ? '🔖' : '🔗',
                                    style: const TextStyle(fontSize: 17)),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Emoji
                        Text(widget.emoji,
                          style: const TextStyle(fontSize: 72)),

                        const SizedBox(height: 12),

                        // Category + read time
                        Row(
                          children: [
                            EcoTag(
                              label: widget.category,
                              bg: widget.accent.withOpacity(0.15),
                              fg: widget.accent,
                            ),
                            const SizedBox(width: 8),
                            Text(widget.readTime,
                              style: const TextStyle(
                                fontSize: 11, color: AppColors.t3,
                                fontWeight: FontWeight.w600,
                              )),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Title
                        Text(widget.title,
                          style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800,
                            color: AppColors.t1, height: 1.3,
                          )),

                        const SizedBox(height: 8),

                        // Description
                        Text(widget.desc,
                          style: TextStyle(
                            fontSize: 13, color: AppColors.t2.withOpacity(0.8),
                            height: 1.5,
                          )),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Author row ──
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.green6, shape: BoxShape.circle),
                    child: const Center(
                      child: Text('🌿', style: TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 9),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('EcoLiving Editorial',
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppColors.t1,
                        )),
                      Text('Published · ${widget.readTime}',
                        style: const TextStyle(
                          fontSize: 10, color: AppColors.t4)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 2),

            // ── Article body ──
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: _buildBody(widget.body),
            ),

            const SizedBox(height: 8),

            // ── Like & Share ──
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() => _liked = !_liked);
                      if (_liked) _toast('Thanks for the like! 💚');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: _liked ? AppColors.green6 : AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _liked ? AppColors.green4 : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Text(_liked ? '💚' : '🤍',
                            style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(_liked ? 'Liked!' : 'Like',
                            style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700,
                              color: _liked ? AppColors.green : AppColors.t3,
                            )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _toast('Article link copied! 🔗'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Text('🔗', style: TextStyle(fontSize: 16)),
                          SizedBox(width: 6),
                          Text('Share',
                            style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700,
                              color: AppColors.t3,
                            )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ── Render body: ## headings, • bullets, normal text ──
  Widget _buildBody(String body) {
    // Split lines and filter consecutive empty lines into one
    final rawLines = body.split('\n');
    final lines = <String>[];
    bool lastWasEmpty = false;
    for (final line in rawLines) {
      final isEmpty = line.trim().isEmpty;
      if (isEmpty) {
        if (!lastWasEmpty) lines.add('');
        lastWasEmpty = true;
      } else {
        lines.add(line);
        lastWasEmpty = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        if (line.startsWith('## ')) {
          return Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 8),
            child: Text(line.substring(3),
              style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800,
                color: widget.accent,
              )),
          );
        } else if (line.startsWith('• ')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6, height: 6,
                  margin: const EdgeInsets.only(top: 8, right: 10),
                  decoration: BoxDecoration(
                    color: widget.accent, shape: BoxShape.circle),
                ),
                Expanded(
                  child: Text(line.substring(2),
                    style: const TextStyle(
                      fontSize: 13.5, color: AppColors.t2, height: 1.6)),
                ),
              ],
            ),
          );
        } else if (line.isEmpty) {
          return const SizedBox(height: 6);
        } else {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(line,
              style: const TextStyle(
                fontSize: 13.5, color: AppColors.t2, height: 1.7)),
          );
        }
      }).toList(),
    );
  }
}