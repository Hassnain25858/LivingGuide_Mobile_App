import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

// ── Eco Emoji Pack ──
const List<String> _ecoEmojis = [
  '🌿', '🌱', '♻️', '🌍', '🌎', '🌏', '🌳', '🌲', '🌾', '🍃',
  '🌻', '🌸', '🌺', '🌼', '🍀', '🌵', '🎋', '🎍', '🍂', '🍁',
  '🌊', '💧', '☀️', '🌤️', '⚡', '🔋', '🚲', '🚶', '🥦', '🥕',
  '🍎', '🍋', '🌽', '🐝', '🦋', '🐢', '🦜', '🐋', '🌙', '⭐',
];

class CommunityForumScreen extends StatefulWidget {
  const CommunityForumScreen({super.key});

  @override
  State<CommunityForumScreen> createState() => _CommunityForumScreenState();
}

class _CommunityForumScreenState extends State<CommunityForumScreen> {
  int _tabIndex = 0;

  List _allPosts = [];
  List _myPosts  = [];
  bool _loading  = true;

  // Server se aaya liked status track karne ke liye
  final Set<String> _likedIds = {};

  String _activeFilter = 'All';
  final _filters = ['All', 'Plastic-Free', 'Zero Waste', 'Transport', 'Recipes', 'Energy', 'General'];

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  Future<void> _fetchAll() async {
    setState(() => _loading = true);
    await Future.wait([_fetchPosts(), _fetchMyPosts()]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _fetchPosts() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiService.baseUrl}/forumposts?pageSize=50'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && mounted) {
        final body = jsonDecode(response.body);
        final posts = body['data'] ?? [];
        _allPosts = posts;
        // Server se isLikedByMe sync karo
        for (final p in posts) {
          final id = p['id']?.toString() ?? '';
          if (p['isLikedByMe'] == true) {
            _likedIds.add(id);
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchMyPosts() async {
    try {
      final headers = await ApiService.authHeaders();
      final response = await http
          .get(Uri.parse('${ApiService.baseUrl}/forumposts/my'), headers: headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && mounted) {
        final body = jsonDecode(response.body);
        _myPosts = body['data'] ?? [];
      } else if (response.statusCode == 401 && mounted) {
        _toast('Session expire ho gayi. Dobara login karein.');
      }
    } catch (_) {}
  }

  List get _visiblePosts {
    List base;
    if (_tabIndex == 0) {
      base = _allPosts;
    } else if (_tabIndex == 1) {
      base = [..._allPosts]..sort((a, b) =>
          (b['likes'] ?? 0).compareTo(a['likes'] ?? 0));
    } else {
      base = _myPosts;
    }
    if (_activeFilter == 'All') return base;
    return base.where((p) =>
        (p['category'] ?? '').toLowerCase() ==
        _activeFilter.toLowerCase()).toList();
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    if (diff.inDays < 7)     return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  // ── Like / Unlike (one per user) ──
  Future<void> _toggleLike(Map post) async {
    final id      = post['id']?.toString() ?? '';
    final isLiked = _likedIds.contains(id);

    // Optimistic update
    setState(() {
      if (isLiked) {
        _likedIds.remove(id);
        post['likes'] = (post['likes'] ?? 1) - 1;
      } else {
        _likedIds.add(id);
        post['likes'] = (post['likes'] ?? 0) + 1;
      }
    });

    try {
      final headers = await ApiService.authHeaders();
      final endpoint = isLiked ? 'unlike' : 'like';
      final res = await http.post(
        Uri.parse('${ApiService.baseUrl}/forumposts/$id/$endpoint'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 401) {
        // Revert
        setState(() {
          if (isLiked) {
            _likedIds.add(id);
            post['likes'] = (post['likes'] ?? 0) + 1;
          } else {
            _likedIds.remove(id);
            post['likes'] = (post['likes'] ?? 1) - 1;
          }
        });
        _toast('Session expire ho gayi. Dobara login karein.');
      } else if (res.statusCode == 400) {
        // Already liked — revert silently
        setState(() {
          if (isLiked) {
            _likedIds.add(id);
            post['likes'] = (post['likes'] ?? 0) + 1;
          } else {
            _likedIds.remove(id);
            post['likes'] = (post['likes'] ?? 1) - 1;
          }
        });
      } else if (res.statusCode == 200) {
        // Sync actual count from server
        final data = jsonDecode(res.body);
        setState(() => post['likes'] = data['likes'] ?? post['likes']);
      }
    } catch (_) {
      // Revert on error
      setState(() {
        if (isLiked) {
          _likedIds.add(id);
          post['likes'] = (post['likes'] ?? 0) + 1;
        } else {
          _likedIds.remove(id);
          post['likes'] = (post['likes'] ?? 1) - 1;
        }
      });
    }
  }

  // ── Delete ──
  Future<void> _deletePost(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Post?',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.t1)),
        content: const Text('Yeh post delete ho jayegi.',
          style: TextStyle(fontSize: 13, color: AppColors.t3)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
              style: TextStyle(color: AppColors.t3, fontWeight: FontWeight.w600))),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              margin: const EdgeInsets.only(right: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade400,
                borderRadius: BorderRadius.circular(10)),
              child: const Text('Delete',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      final headers = await ApiService.authHeaders();
      final res = await http.delete(
        Uri.parse('${ApiService.baseUrl}/forumposts/$id'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        _toast('Post deleted');
        _fetchAll();
      } else if (res.statusCode == 401) {
        _toast('Session expire ho gayi. Dobara login karein.');
      } else if (res.statusCode == 403) {
        _toast('Yeh post delete karne ki permission nahi.');
      }
    } catch (_) {
      _toast('Delete nahi hua. Try again.');
    }
  }

  // ── Eco Emoji Picker ──
  void _showEmojiPicker(TextEditingController ctrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2))),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(children: [
                Text('🌿 Eco Emojis',
                  style: TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w800, color: AppColors.t1)),
              ]),
            ),
            const Divider(color: AppColors.border, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Wrap(
                spacing: 6, runSpacing: 6,
                children: _ecoEmojis.map((emoji) => GestureDetector(
                  onTap: () {
                    final text  = ctrl.text;
                    final sel   = ctrl.selection;
                    final start = sel.start < 0 ? text.length : sel.start;
                    final newText = text.substring(0, start) + emoji + text.substring(start);
                    ctrl.value = TextEditingValue(
                      text: newText,
                      selection: TextSelection.collapsed(offset: start + emoji.length),
                    );
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.green7,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border)),
                    child: Center(
                      child: Text(emoji,
                        style: const TextStyle(fontSize: 22)))),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Compose ──
  void _openCompose() {
    final titleCtrl = TextEditingController();
    final bodyCtrl  = TextEditingController();
    String selectedTag = _activeFilter == 'All' ? 'General' : _activeFilter;
    final categories = ['General', 'Plastic-Free', 'Zero Waste', 'Transport', 'Recipes', 'Energy'];
    bool posting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                    child: Row(children: [
                      Container(
                        width: 38, height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.green, shape: BoxShape.circle),
                        child: const Center(
                          child: Text('👤', style: TextStyle(fontSize: 20)))),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('You', style: TextStyle(fontSize: 14,
                            fontWeight: FontWeight.w700, color: AppColors.t1)),
                          Text('Posting to Community',
                            style: TextStyle(fontSize: 11, color: AppColors.t4)),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded,
                          color: AppColors.t3, size: 22)),
                    ]),
                  ),

                  const Divider(color: AppColors.border, height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: titleCtrl,
                      style: const TextStyle(fontSize: 17,
                        fontWeight: FontWeight.w700, color: AppColors.t1),
                      decoration: const InputDecoration(
                        hintText: 'Post title (optional)',
                        hintStyle: TextStyle(fontSize: 17,
                          fontWeight: FontWeight.w700, color: AppColors.t4),
                        border: InputBorder.none, isDense: true,
                        contentPadding: EdgeInsets.zero),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: bodyCtrl,
                      maxLines: 5, minLines: 3,
                      style: const TextStyle(fontSize: 14,
                        color: AppColors.t2, height: 1.5),
                      decoration: const InputDecoration(
                        hintText: 'Share your eco journey, tips, or ask the community...',
                        hintStyle: TextStyle(fontSize: 14,
                          color: AppColors.t4, height: 1.5),
                        border: InputBorder.none, isDense: true,
                        contentPadding: EdgeInsets.zero),
                    ),
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: AppColors.border),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SELECT CATEGORY',
                          style: TextStyle(fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.t4, letterSpacing: 1)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 7, runSpacing: 7,
                          children: categories.map((cat) {
                            final on = selectedTag == cat;
                            return GestureDetector(
                              onTap: () => setSheetState(() => selectedTag = cat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13, vertical: 7),
                                decoration: BoxDecoration(
                                  color: on ? AppColors.green : AppColors.green7,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: on ? AppColors.green : AppColors.border,
                                    width: 1.5)),
                                child: Text(cat,
                                  style: TextStyle(fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: on ? Colors.white : AppColors.t3)),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Row(children: [
                      // ── Eco Emoji Button ──
                      _sheetAction(
                        Icons.eco_outlined, 'Eco Emoji',
                        () => _showEmojiPicker(bodyCtrl),
                      ),
                      const SizedBox(width: 8),
                      _sheetAction(Icons.image_outlined, 'Photo',
                          () => _toast('Photo upload — coming soon!')),
                      const Spacer(),
                      GestureDetector(
                        onTap: posting ? null : () async {
                          final body = bodyCtrl.text.trim();
                          if (body.isEmpty) {
                            _toast('Kuch likho pehle! ✍️');
                            return;
                          }
                          setSheetState(() => posting = true);

                          try {
                            final headers = await ApiService.authHeaders();
                            final res = await http.post(
                              Uri.parse('${ApiService.baseUrl}/forumposts'),
                              headers: headers,
                              body: jsonEncode({
                                'title':    titleCtrl.text.trim().isEmpty ? 'Post' : titleCtrl.text.trim(),
                                'body':     body,
                                'category': selectedTag,
                                'avatar':   '👤',
                              }),
                            ).timeout(const Duration(seconds: 15));

                            if (res.statusCode == 201) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Post share ho gaya! 🌿',
                                    style: TextStyle(fontWeight: FontWeight.w600)),
                                  backgroundColor: AppColors.t1,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13)),
                                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              Navigator.pop(ctx);
                              setState(() => _tabIndex = 2);
                              _fetchAll();
                            } else if (res.statusCode == 401) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Session expire ho gayi. Dobara login karein. 🔒',
                                    style: TextStyle(fontWeight: FontWeight.w600)),
                                  backgroundColor: Colors.orange.shade700,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13)),
                                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                              Navigator.pop(ctx);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error ${res.statusCode}: ${res.body}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                  backgroundColor: Colors.red.shade400,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13)),
                                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e',
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                                backgroundColor: Colors.red.shade400,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13)),
                                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                          setSheetState(() => posting = false);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.green, AppColors.green2]),
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [BoxShadow(
                              color: AppColors.green.withOpacity(0.30),
                              blurRadius: 14, offset: const Offset(0, 4))]),
                          child: posting
                            ? const SizedBox(width: 16, height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                            : const Text('Post 🌿',
                                style: TextStyle(fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _sheetAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.green7,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Icon(icon, size: 16, color: AppColors.t3),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.t3)),
        ]),
      ),
    );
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
    final posts = _visiblePosts;

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCompose,
        backgroundColor: AppColors.green,
        elevation: 6,
        icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
        label: const Text('New Post',
          style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 13)),
      ),
      body: Column(
        children: [
          EcoPageHeader(title: '💬 Community Forum'),

          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.green7,
              borderRadius: BorderRadius.circular(13)),
            child: Row(children: [
              _tab('Feed', 0),
              _tab('Trending', 1),
              _tab('My Posts', 2),
            ]),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final on = _activeFilter == _filters[i];
                return GestureDetector(
                  onTap: () => setState(() => _activeFilter = _filters[i]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: on ? AppColors.green : Colors.white,
                      border: Border.all(
                        color: on ? AppColors.green : AppColors.border,
                        width: 1.5),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(_filters[i],
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                        color: on ? Colors.white : AppColors.t3)),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchAll,
                  child: posts.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                        itemCount: posts.length,
                        itemBuilder: (_, i) {
                          final post    = posts[i];
                          final id      = post['id']?.toString() ?? '';
                          final isLiked = _likedIds.contains(id);
                          final isMine  = _tabIndex == 2;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: EcoCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Container(
                                      width: 38, height: 38,
                                      decoration: const BoxDecoration(
                                        color: AppColors.green6,
                                        shape: BoxShape.circle),
                                      child: Center(child: Text(
                                        post['authorAvatar'] ?? '👤',
                                        style: const TextStyle(fontSize: 18)))),
                                    const SizedBox(width: 9),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(post['authorName'] ?? 'User',
                                          style: const TextStyle(fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.t1)),
                                        Text(_timeAgo(post['createdAt']),
                                          style: const TextStyle(
                                            fontSize: 11, color: AppColors.t4)),
                                      ],
                                    ),
                                    const Spacer(),
                                    if (post['category'] != null)
                                      EcoTag(label: post['category']),
                                    if (isMine) ...[
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _deletePost(id),
                                        child: const Icon(Icons.delete_outline_rounded,
                                          size: 18, color: AppColors.t4)),
                                    ],
                                  ]),

                                  const SizedBox(height: 10),

                                  if ((post['title'] ?? '').isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(post['title'],
                                        style: const TextStyle(fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.t1)),
                                      ),

                                  Text(post['body'] ?? '',
                                    style: const TextStyle(fontSize: 13,
                                      color: AppColors.t2, height: 1.5)),

                                  const SizedBox(height: 12),
                                  const Divider(color: AppColors.border, height: 1),
                                  const SizedBox(height: 8),

                                  Row(children: [
                                    // ── Like button (one per user) ──
                                    GestureDetector(
                                      onTap: () => _toggleLike(post),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: isLiked
                                            ? AppColors.green.withOpacity(0.12)
                                            : Colors.transparent,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: isLiked
                                              ? AppColors.green
                                              : AppColors.border,
                                            width: 1.2)),
                                        child: Row(children: [
                                          Text(isLiked ? '💚' : '🤍',
                                            style: const TextStyle(fontSize: 15)),
                                          const SizedBox(width: 4),
                                          Text('${post['likes'] ?? 0}',
                                            style: TextStyle(fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isLiked
                                                ? AppColors.green : AppColors.t4)),
                                        ]),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    GestureDetector(
                                      onTap: () => _toast('Comments coming soon 💬'),
                                      child: const Row(children: [
                                        Text('💬', style: TextStyle(fontSize: 16)),
                                        SizedBox(width: 4),
                                        Text('0', style: TextStyle(fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.t4)),
                                      ]),
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: () => _toast('Post link copied! 🔗'),
                                      child: const Text('🔗',
                                        style: TextStyle(fontSize: 16)),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    final isMyPosts = _tabIndex == 2;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(isMyPosts ? '✍️' : '🔍',
            style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            isMyPosts
              ? 'No posts yet\nTap "New Post" to share!'
              : 'No posts for "$_activeFilter"',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14,
              fontWeight: FontWeight.w700, color: AppColors.t2)),
          const SizedBox(height: 16),
          if (isMyPosts)
            GestureDetector(
              onTap: _openCompose,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(12)),
                child: const Text('Write First Post 🌿',
                  style: TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            )
          else
            GestureDetector(
              onTap: () => setState(() => _activeFilter = 'All'),
              child: const Text('Clear filter',
                style: TextStyle(fontSize: 12,
                  fontWeight: FontWeight.w700, color: AppColors.green)),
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
              ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)]
              : []),
          child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
              color: on ? AppColors.green : AppColors.t3)),
        ),
      ),
    );
  }
}