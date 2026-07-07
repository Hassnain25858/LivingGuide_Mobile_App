import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';
import 'article_detail_screen.dart';

class EducationalContentScreen extends StatefulWidget {
  const EducationalContentScreen({super.key});

  @override
  State<EducationalContentScreen> createState() =>
      _EducationalContentScreenState();
}

class _EducationalContentScreenState extends State<EducationalContentScreen> {
  int _chipIndex = 0;
  final _chips = ['All', '📖 Articles', '📊 Infographics'];

  // ── State ──
  bool _loading = true;
  String? _error;

  List<_Article>     _articles     = [];
  List<_Infographic> _infographics = [];
  _Article?          _featured;

  @override
  void initState() {
    super.initState();
    _fetchContent();
  }

  // ── Fetch from API ──
  Future<void> _fetchContent() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        _fetchType('article'),
        _fetchType('infographic'),
      ]);

      final rawArticles     = results[0];
      final rawInfographics = results[1];

      final articles = rawArticles.map(_parseArticle).toList();
      final infographics = rawInfographics.map(_parseInfographic).toList();

      if (mounted) {
        setState(() {
          _articles     = articles;
          _infographics = infographics;
          // First article becomes featured (or null if empty)
          _featured     = articles.isNotEmpty ? articles.first : null;
          _loading      = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<List<Map<String, dynamic>>> _fetchType(String type) async {
    final uri = Uri.parse('${ApiService.baseUrl}/content?type=$type');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('Failed to load $type');
    final List data = jsonDecode(res.body);
    return data.cast<Map<String, dynamic>>();
  }

  // ── Parsers ──
  _Article _parseArticle(Map<String, dynamic> c) {
    final tag = c['tag'] ?? 'general';
    return _Article(
      id:       c['id'] ?? '',
      emoji:    _emojiForTag(tag),
      title:    c['title'] ?? '',
      desc:     c['summary'] ?? '',
      readTime: _readTime(c['body']),
      category: _labelForTag(tag),
      bg:       _bgForTag(tag),
      accent:   _accentForTag(tag),
      body:     c['body'] ?? '',
    );
  }

  _Infographic _parseInfographic(Map<String, dynamic> c) {
    final tag = c['tag'] ?? 'general';
    // Children as rows (if parent has children, use them; else empty)
    final children = (c['children'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    final rows = children.map((ch) => _InfRow(
      label: ch['title'] ?? '',
      value: ch['summary'] ?? '',
      bar:   0.5,
    )).toList();

    return _Infographic(
      id:    c['id'] ?? '',
      emoji: _emojiForTag(tag),
      title: c['title'] ?? '',
      desc:  c['summary'] ?? '',
      bg:    _bgForTag(tag),
      accent: _accentForTag(tag),
      rows:  rows,
    );
  }

  // ── Tag helpers ──
  String _emojiForTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'plastic':   return '♻️';
      case 'energy':    return '⚡';
      case 'food':      return '🥦';
      case 'transport': return '🚆';
      case 'water':     return '💧';
      default:          return '🌍';
    }
  }

  String _labelForTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'plastic':   return 'Plastic';
      case 'energy':    return 'Energy';
      case 'food':      return 'Food';
      case 'transport': return 'Transport';
      case 'water':     return 'Water';
      default:          return 'General';
    }
  }

  Color _bgForTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'plastic':   return const Color(0xFFE0F7FA);
      case 'energy':    return const Color(0xFFFFFDE7);
      case 'food':      return const Color(0xFFF1F8E9);
      case 'transport': return const Color(0xFFE3F2FD);
      case 'water':     return const Color(0xFFE0F7FA);
      default:          return AppColors.green6;
    }
  }

  Color _accentForTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'plastic':   return AppColors.teal;
      case 'energy':    return AppColors.amber;
      case 'food':      return AppColors.green;
      case 'transport': return AppColors.blue;
      case 'water':     return AppColors.teal;
      default:          return AppColors.green;
    }
  }

  String _readTime(String? body) {
    if (body == null || body.isEmpty) return '3 min read';
    final words = body.split(' ').length;
    final mins  = (words / 200).ceil();
    return '$mins min read';
  }

  // ── Open article — fetch full body if needed ──
  Future<void> _openArticle(_Article a) async {
    // If body is empty, fetch full item
    String body = a.body;
    if (body.isEmpty) {
      try {
        final res = await http
            .get(Uri.parse('${ApiService.baseUrl}/content/${a.id}'))
            .timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          body = data['body'] ?? '';
        }
      } catch (_) {}
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(
          emoji:    a.emoji,
          title:    a.title,
          desc:     a.desc,
          readTime: a.readTime,
          category: a.category,
          bg:       a.bg,
          accent:   a.accent,
          body:     body,
        ),
      ),
    );
  }

  void _openInfographic(_Infographic inf) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InfographicSheet(inf: inf),
    );
  }

  bool get _showFeatured     => _chipIndex == 0 && _featured != null;
  bool get _showArticles     => _chipIndex == 0 || _chipIndex == 1;
  bool get _showInfographics => _chipIndex == 0 || _chipIndex == 2;

  // ── Article list (skip featured on All tab) ──
  List<_Article> get _articleList =>
      _chipIndex == 0 && _articles.length > 1
          ? _articles.sublist(1)
          : _articles;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          EcoPageHeader(title: '📚 Educational Content'),

          // Chips
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) => EcoChip(
                label: _chips[i],
                selected: _chipIndex == i,
                onTap: () => setState(() => _chipIndex = i),
              ),
            ),
          ),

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
              const Text('Content load nahi ho saka',
                style: TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w700, color: AppColors.t1)),
              const SizedBox(height: 4),
              Text(_error!,
                style: const TextStyle(fontSize: 11, color: AppColors.t3),
                textAlign: TextAlign.center),
              const SizedBox(height: 16),
              GreenButton(label: 'Retry', onTap: _fetchContent),
            ],
          ),
        ),
      );
    }

    if (_articles.isEmpty && _infographics.isEmpty) {
      return const Center(
        child: Text('Koi content nahi mila',
          style: TextStyle(fontSize: 13, color: AppColors.t4)));
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _fetchContent,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Featured ──
            if (_showFeatured)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: GestureDetector(
                  onTap: () => _openArticle(_featured!),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _featured!.bg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _featured!.accent.withOpacity(0.2))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          EcoTag(
                            label: '⭐ Featured',
                            bg: _featured!.accent.withOpacity(0.15),
                            fg: _featured!.accent),
                          const Spacer(),
                          Text(_featured!.readTime,
                            style: const TextStyle(
                              fontSize: 11, color: AppColors.t4,
                              fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          Text(_featured!.emoji,
                            style: const TextStyle(fontSize: 36)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_featured!.title,
                                  style: const TextStyle(fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.t1)),
                                const SizedBox(height: 4),
                                Text(_featured!.desc,
                                  style: const TextStyle(fontSize: 12,
                                    color: AppColors.t3, height: 1.4),
                                  maxLines: 2),
                              ],
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        GreenButton(
                          label: 'Read Article →',
                          onTap: () => _openArticle(_featured!)),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Articles ──
            if (_showArticles && _articleList.isNotEmpty) ...[
              SectionHeader(
                title: '📖 Latest Articles',
                actionLabel: 'See all',
                onAction: () => setState(() => _chipIndex = 1),
                topPadding: _showFeatured ? 16 : 10,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: _articleList.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => _openArticle(a),
                      child: EcoCard(
                        padding: EdgeInsets.zero,
                        child: Row(children: [
                          Container(
                            width: 70, height: 80,
                            decoration: BoxDecoration(
                              color: a.bg,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                bottomLeft: Radius.circular(20))),
                            child: Center(child: Text(a.emoji,
                              style: const TextStyle(fontSize: 30)))),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.title,
                                    style: const TextStyle(fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.t1),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Text(a.desc,
                                    style: const TextStyle(fontSize: 11,
                                      color: AppColors.t3),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    EcoTag(label: a.category,
                                      bg: a.bg, fg: a.accent),
                                    const SizedBox(width: 5),
                                    Text(a.readTime,
                                      style: const TextStyle(fontSize: 10,
                                        color: AppColors.t4,
                                        fontWeight: FontWeight.w600)),
                                  ]),
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: Text('›', style: TextStyle(
                              fontSize: 22, color: AppColors.t4,
                              fontWeight: FontWeight.w700))),
                        ]),
                      ),
                    ),
                  )).toList(),
                ),
              ),
            ],

            // ── Infographics ──
            if (_showInfographics && _infographics.isNotEmpty) ...[
              SectionHeader(
                title: '📊 Infographics',
                actionLabel: 'See all',
                onAction: () => setState(() => _chipIndex = 2),
                topPadding: _showArticles ? 16 : 10,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: _infographics.map((inf) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => _openInfographic(inf),
                      child: EcoCard(
                        child: Row(children: [
                          Container(
                            width: 52, height: 52,
                            decoration: BoxDecoration(
                              color: inf.bg,
                              borderRadius: BorderRadius.circular(14)),
                            child: Center(child: Text(inf.emoji,
                              style: const TextStyle(fontSize: 26)))),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(inf.title,
                                  style: const TextStyle(fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.t1)),
                                const SizedBox(height: 3),
                                Text(inf.desc,
                                  style: const TextStyle(fontSize: 11,
                                    color: AppColors.t3),
                                  maxLines: 2),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: inf.accent.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(8)),
                            child: Text('View',
                              style: TextStyle(fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: inf.accent))),
                        ]),
                      ),
                    ),
                  )).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Skeleton loader ──
  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(children: [
        // Featured skeleton
        Container(
          height: 160, width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20))),
        const SizedBox(height: 20),
        // Article skeletons
        ...List.generate(4, (_) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            height: 80, width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20))),
        )),
      ]),
    );
  }
}

// ── Infographic bottom sheet ──
class _InfographicSheet extends StatelessWidget {
  final _Infographic inf;
  const _InfographicSheet({required this.inf});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 18),
          Row(children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: inf.bg,
                borderRadius: BorderRadius.circular(13)),
              child: Center(child: Text(inf.emoji,
                style: const TextStyle(fontSize: 22)))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(inf.title,
                    style: const TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w800, color: AppColors.t1)),
                  Text(inf.desc,
                    style: const TextStyle(fontSize: 11, color: AppColors.t3)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          if (inf.rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: Text('Koi data nahi mila',
                style: TextStyle(fontSize: 13, color: AppColors.t4))))
          else
            ...inf.rows.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(row.label,
                        style: const TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w700, color: AppColors.t1))),
                    Text(row.value,
                      style: TextStyle(fontSize: 12,
                        fontWeight: FontWeight.w800, color: inf.accent)),
                  ]),
                  const SizedBox(height: 5),
                  if (row.bar > 0)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: row.bar,
                        minHeight: 6,
                        backgroundColor: inf.accent.withOpacity(0.10),
                        valueColor: AlwaysStoppedAnimation<Color>(inf.accent))),
                ],
              ),
            )),
        ],
      ),
    );
  }
}

// ══════════════ DATA MODELS ══════════════
class _Article {
  final String id, emoji, title, desc, readTime, category, body;
  final Color bg, accent;
  const _Article({
    required this.id,
    required this.emoji,
    required this.title,
    required this.desc,
    required this.readTime,
    required this.category,
    required this.bg,
    required this.accent,
    required this.body,
  });
}

class _Infographic {
  final String id, emoji, title, desc;
  final Color bg, accent;
  final List<_InfRow> rows;
  const _Infographic({
    required this.id,
    required this.emoji,
    required this.title,
    required this.desc,
    required this.bg,
    required this.accent,
    required this.rows,
  });
}

class _InfRow {
  final String label, value;
  final double bar;
  const _InfRow({required this.label, required this.value, required this.bar});
}