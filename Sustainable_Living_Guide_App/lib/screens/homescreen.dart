// screens/homescreen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';
import 'challenge_detail_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex  = 0;

  String _userName   = 'User';
  int    _ecoScore   = 0;
  bool   _userLoaded = false;

  List _challengesData    = [];
  bool _challengesLoading = true;

  // ── Live Products ──
  List _productsData    = [];
  bool _productsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchChallenges();
    _fetchProducts();
  }

  Future<void> _loadUser() async {
    final user = await ApiService.getUser();
    if (user != null && mounted) {
      setState(() {
        _userName   = user['name']     ?? 'User';
        _ecoScore   = user['ecoScore'] ?? 0;
        _userLoaded = true;
      });
    }
  }

  Future<void> _fetchChallenges() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiService.baseUrl}/challenges'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _challengesData    = jsonDecode(response.body);
          _challengesLoading = false;
        });
      } else {
        if (mounted) setState(() => _challengesLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _challengesLoading = false);
    }
  }

  // ── Fetch live products ──
  Future<void> _fetchProducts() async {
    try {
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/products'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _productsData    = jsonDecode(res.body);
          _productsLoading = false;
        });
      } else {
        if (mounted) setState(() => _productsLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _productsLoading = false);
    }
  }

  Color _bgColor(String? cat) {
    switch (cat?.toLowerCase()) {
      case 'kitchen':    return const Color(0xFFFFF3E0);
      case 'personal':   return const Color(0xFFFCE4EC);
      case 'home':       return const Color(0xFFE3F2FD);
      case 'travel':     return const Color(0xFFE8F5E9);
      case 'zero waste': return const Color(0xFFF1F8E9);
      default:           return const Color(0xFFE8F5E9);
    }
  }

  List<String> _parseList(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    try {
      final decoded = jsonDecode(raw.toString());
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return [];
  }

  List<Color> _categoryColors(String category) {
    switch (category) {
      case 'plastic':   return [const Color(0xFF1B5E20), const Color(0xFF2E7D32)];
      case 'food':      return [const Color(0xFF4A148C), const Color(0xFF7B1FA2)];
      case 'transport': return [const Color(0xFF0D47A1), const Color(0xFF1565C0)];
      case 'energy':    return [const Color(0xFFE65100), const Color(0xFFF57F17)];
      case 'water':     return [const Color(0xFF006064), const Color(0xFF00838F)];
      default:          return [const Color(0xFF33691E), const Color(0xFF558B2F)];
    }
  }

  final List<_Module> _modules = [
    _Module('🌡️', 'Carbon Tracker',     'Track daily emissions',  const Color(0xFFE8F5E9), '/carbon'),
    _Module('♻️', 'Waste Tracker',       'Monitor waste habits',   const Color(0xFFFFF3E0), '/waste'),
    _Module('🥦', 'Meal Planning',       'Plant-based meal plans', const Color(0xFFFCE4EC), '/meal'),
    _Module('⚡', 'Energy Tips',         'Save home energy',       const Color(0xFFFFFDE7), '/energy'),
    _Module('✈️', 'Eco Travel',          'Sustainable journeys',   const Color(0xFFE3F2FD), '/travel'),
    _Module('💬', 'Community Forum',     'Share your journey',     const Color(0xFFF3E5F5), '/forum'),
    _Module('📊', 'Progress Dashboard',  'Track your impact',      const Color(0xFFE8EAF6), '/dashboard'),
    _Module('🏷️', 'Green Labels',        'Certifications guide',   const Color(0xFFE0F7FA), '/labels'),
    _Module('🛍️', 'Eco Products',        'Sustainable shopping',   const Color(0xFFE8F5E9), '/products'),
    _Module('📚', 'Educational Content', 'Articles & videos',      const Color(0xFFFFF8E1), '/education'),
    _Module('🖼️', 'Image Gallery',       'Eco inspiration',        const Color(0xFFF1F8E9), '/gallery'),
    _Module('ℹ️', 'About Us',            'Our mission',            const Color(0xFFFCE4EC), '/about'),
    _Module('📞', 'Contact Us',          'Get in touch',           const Color(0xFFE3F2FD), '/contact'),
    _Module('🏆', 'Challenges',          'Weekly eco challenges',  const Color(0xFFFFFDE7), '/challenges'),
  ];

  void _navigateTo(String route) {
    Navigator.pushNamed(context, route).then((_) {
      _loadUser();
      _fetchChallenges();
    });
  }

  void _openChallengeDetail(Map c) {
    final id = c['id']?.toString() ?? '';
    Navigator.pushNamed(context, '/challenge/$id').then((_) {
      _loadUser();
      _fetchChallenges();
    });
  }

  void _openProductDetail(Map p) {
    final bg       = _bgColor(p['category']);
    final price    = (p['price'] as num).toDouble();
    final priceStr = '\$${price.toStringAsFixed(2)}';

    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ProductDetailScreen(
        product: EcoProduct(
          id:           p['id'] ?? '',
          emoji:        p['emoji'] ?? '🌿',
          name:         p['name'] ?? '',
          price:        priceStr,
          priceValue:   price,
          bgColor:      bg,
          description:  p['description'] ?? '',
          tags:         _parseList(p['tags']),
          highlights:   _parseList(p['highlights']),
          category:     p['category'] ?? '',
          affiliateUrl: p['affiliateUrl'],
        ),
      ),
    )).then((_) => _loadUser());
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/auth');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Column(children: [
            _buildHeader(),
            Expanded(child: _buildScrollContent()),
          ]),
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomNav()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1, -0.6), end: Alignment(1, 1),
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)]),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32))),
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Positioned(top: -70, right: -60,
            child: Container(width: 220, height: 220,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05)))),
          Positioned(bottom: -30, left: -20,
            child: Container(width: 110, height: 110,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_greeting(),
                    style: TextStyle(fontSize: 13,
                      color: Colors.white.withOpacity(0.65),
                      fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  _userLoaded
                    ? Text(_userName,
                        style: const TextStyle(fontFamily: 'Poppins',
                          fontSize: 22, fontWeight: FontWeight.w800,
                          color: Colors.white))
                    : Container(width: 140, height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6))),
                ]),
                const Spacer(),
                GestureDetector(
                  onTap: _showLogoutDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.20))),
                    child: Row(children: const [
                      Icon(Icons.logout_rounded, color: Colors.white, size: 15),
                      SizedBox(width: 5),
                      Text('Logout', style: TextStyle(
                        color: Colors.white, fontSize: 12,
                        fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              _buildEcoBar(),
            ]),
          ),
        ]),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Logout?',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.t1)),
        content: const Text('Kya aap logout karna chahte hain?',
          style: TextStyle(color: AppColors.t3, fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
              style: TextStyle(color: AppColors.t3, fontWeight: FontWeight.w600))),
          GestureDetector(
            onTap: () { Navigator.pop(ctx); _logout(); },
            child: Container(
              margin: const EdgeInsets.only(right: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.green, borderRadius: BorderRadius.circular(10)),
              child: const Text('Logout',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning ☀️';
    if (h < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  Widget _buildEcoBar() {
    final progress = (_ecoScore / 100).clamp(0.0, 1.0);
    final label = _ecoScore >= 80 ? 'Excellent! 🌟'
        : _ecoScore >= 50 ? 'Great Progress!'
        : _ecoScore >= 20 ? 'Keep Going! 💪'
        : 'Just Started 🌱';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
        borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        SizedBox(width: 60, height: 60,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(width: 60, height: 60,
              child: CircularProgressIndicator(
                value: progress, strokeWidth: 6,
                backgroundColor: Colors.white.withOpacity(0.10),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF81C784)))),
            _userLoaded
              ? Text('$_ecoScore',
                  style: const TextStyle(fontSize: 17,
                    fontWeight: FontWeight.w800, color: Colors.white))
              : Container(width: 28, height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(4))),
          ])),
        const SizedBox(width: 13),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Eco Score',
            style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.55))),
          Text(label, style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 1),
          Text(_ecoScore > 0 ? '↑ Keep it up, $_userName!' : 'Start your eco journey!',
            style: const TextStyle(fontSize: 11, color: Color(0xFFA5D6A7))),
        ]),
      ]),
    );
  }

  Widget _buildScrollContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 90),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionHeader('🏆 Sustainability Challenges',
          onSeeAll: () => _navigateTo('/challenges')),
        _buildChallengesRow(),
        _sectionHeader('🌍 App Modules'),
        _buildModulesGrid(),
        _sectionHeader('🛍️ Suggested Products',
          onSeeAll: () => _navigateTo('/products')),
        _buildProductsRow(),
        const SizedBox(height: 8),
      ]),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 9),
      child: Row(children: [
        Text(title, style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.t1)),
        const Spacer(),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See all',
              style: TextStyle(fontSize: 12,
                fontWeight: FontWeight.w700, color: AppColors.green)),
          ),
      ]),
    );
  }

  Widget _buildChallengesRow() {
    if (_challengesLoading) {
      return SizedBox(
        height: 168,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, __) => Container(
            width: 158,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20))),
        ),
      );
    }

    if (_challengesData.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(child: Text('No challenges available',
          style: TextStyle(color: AppColors.t4, fontSize: 13))));
    }

    final items = _challengesData.take(6).toList();

    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c        = items[i];
          final endDate  = DateTime.tryParse(c['endDate'] ?? '') ?? DateTime.now();
          final diff     = endDate.difference(DateTime.now()).inDays;
          final daysLeft = diff <= 0 ? 'Ending today'
              : diff == 1 ? 'Tomorrow' : '$diff days left';
          final colors   = _categoryColors(c['category'] ?? '');

          return GestureDetector(
            onTap: () => _openChallengeDetail(c),
            child: Container(
              width: 158,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: colors),
                borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['emoji'] ?? '🌿',
                    style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 7),
                  Text(c['title'] ?? '',
                    style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white, height: 1.3),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(daysLeft,
                    style: TextStyle(fontSize: 10.5,
                      color: Colors.white.withOpacity(0.6))),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: 0.0, minHeight: 3,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModulesGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _modules.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10, crossAxisSpacing: 10,
          childAspectRatio: 1.55),
        itemBuilder: (_, i) => _ModuleCard(
          item: _modules[i],
          onTap: () => _navigateTo(_modules[i].route)),
      ),
    );
  }

  // ── Live Products Row ──
  Widget _buildProductsRow() {
    if (_productsLoading) {
      return SizedBox(
        height: 178,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, __) => Container(
            width: 134,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18))),
        ),
      );
    }

    if (_productsData.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(child: Text('No products available',
          style: TextStyle(color: AppColors.t4, fontSize: 13))));
    }

    final items = _productsData.take(6).toList();

    return SizedBox(
      height: 178,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final p      = items[i];
          final bg     = _bgColor(p['category']);
          final price  = (p['price'] as num).toDouble();
          final priceStr = '\$${price.toStringAsFixed(2)}';

          return GestureDetector(
            onTap: () => _openProductDetail(p),
            child: Container(
              width: 134,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(
                  color: AppColors.green.withOpacity(0.10),
                  blurRadius: 12, offset: const Offset(0, 2))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 88, width: double.infinity,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(18),
                        topRight: Radius.circular(18))),
                    child: Center(child: Text(
                      p['emoji'] ?? '🌿',
                      style: const TextStyle(fontSize: 38)))),
                  Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p['name'] ?? '',
                          style: const TextStyle(fontSize: 12,
                            fontWeight: FontWeight.w700, color: AppColors.t1),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(priceStr,
                          style: const TextStyle(fontSize: 13,
                            fontWeight: FontWeight.w800, color: AppColors.green)),
                        const SizedBox(height: 1),
                        Text(p['category'] ?? '',
                          style: const TextStyle(fontSize: 10, color: AppColors.t4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    final items  = [('🏠','Home'),('🌡️','Carbon'),('🛍️','Products'),('💬','Forum'),('👤','Profile')];
    final routes = ['', '/carbon', '/products', '/forum', '/profile'];

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 16, offset: const Offset(0, -2))]),
      child: Row(
        children: List.generate(items.length, (i) {
          final on    = _navIndex == i;
          final isMid = i == 2;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _navIndex = i);
                final route = routes[i];
                if (route.isNotEmpty) _navigateTo(route);
              },
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isMid)
                    Container(
                      width: 52, height: 52,
                      margin: const EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.green, AppColors.green2],
                          begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: [BoxShadow(
                          color: AppColors.green.withOpacity(0.40),
                          blurRadius: 20, offset: const Offset(0, 6))]),
                      child: Center(child: Text(items[i].$1,
                        style: const TextStyle(fontSize: 24))))
                  else
                    Text(items[i].$1, style: const TextStyle(fontSize: 21)),
                  const SizedBox(height: 3),
                  Text(items[i].$2,
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700,
                      color: on ? AppColors.green : AppColors.t4)),
                  if (!isMid)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(top: 2),
                      width: on ? 4 : 0, height: on ? 4 : 0,
                      decoration: const BoxDecoration(
                        color: AppColors.green, shape: BoxShape.circle)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Supporting classes ──

class _Module {
  final String emoji, name, desc, route;
  final Color bgColor;
  const _Module(this.emoji, this.name, this.desc, this.bgColor, this.route);
}

class _ModuleCard extends StatefulWidget {
  final _Module item;
  final VoidCallback onTap;
  const _ModuleCard({required this.item, required this.onTap});
  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(
              color: AppColors.green.withOpacity(0.10),
              blurRadius: 12, offset: const Offset(0, 2))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: widget.item.bgColor,
                borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(widget.item.emoji,
                style: const TextStyle(fontSize: 20)))),
            const SizedBox(height: 7),
            Text(widget.item.name,
              style: const TextStyle(fontSize: 12,
                fontWeight: FontWeight.w700, color: AppColors.t1),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 1),
            Text(widget.item.desc,
              style: const TextStyle(fontSize: 10,
                color: AppColors.t4, height: 1.3),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}