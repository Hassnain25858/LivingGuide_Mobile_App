// screens/eco_products_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';

class EcoProductsScreen extends StatefulWidget {
  const EcoProductsScreen({super.key});

  @override
  State<EcoProductsScreen> createState() => _EcoProductsScreenState();
}

class _EcoProductsScreenState extends State<EcoProductsScreen> {
  int    _chipIndex   = 0;
  bool   _loading     = true;
  List   _products    = [];
  String _searchQuery = '';

  // ── Wishlist ──
  final Set<String> _wishlist = {};
  bool _wishlistLoading = false;

  final _chips = ['All', 'Kitchen', 'Personal', 'Home', 'Travel', 'Zero Waste'];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _fetchWishlist();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Fetch Products ──
  Future<void> _fetchProducts() async {
    setState(() => _loading = true);
    try {
      final category = _chips[_chipIndex];
      final params   = <String, String>{};
      if (category != 'All') params['category'] = category;
      if (_searchQuery.isNotEmpty) params['search'] = _searchQuery;

      final uri = Uri.parse('${ApiService.baseUrl}/products')
          .replace(queryParameters: params);

      final res = await http.get(uri).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200 && mounted) {
        setState(() {
          _products = jsonDecode(res.body);
          _loading  = false;
        });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Fetch Wishlist ──
  Future<void> _fetchWishlist() async {
    try {
      final token = await ApiService.getToken();
      if (token == null) return;

      final res = await http.get(
        Uri.parse('${ApiService.baseUrl}/products/wishlist'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200 && mounted) {
        final List data = jsonDecode(res.body);
        setState(() {
          _wishlist.clear();
          for (final item in data) {
            _wishlist.add(item['productId']?.toString() ?? '');
          }
        });
      }
    } catch (_) {}
  }

  // ── Toggle Wishlist ──
  Future<void> _toggleWishlist(String productId, String productName) async {
    if (_wishlistLoading) return;
    final isWished = _wishlist.contains(productId);

    // Optimistic UI
    setState(() {
      isWished ? _wishlist.remove(productId) : _wishlist.add(productId);
    });

    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _toast('Please login to save wishlist');
        setState(() {
          isWished ? _wishlist.add(productId) : _wishlist.remove(productId);
        });
        return;
      }

      setState(() => _wishlistLoading = true);

      if (isWished) {
        // Remove from wishlist
        await http.delete(
          Uri.parse('${ApiService.baseUrl}/products/wishlist/$productId'),
          headers: {'Authorization': 'Bearer $token'},
        ).timeout(const Duration(seconds: 15));
        _toast('$productName removed from wishlist');
      } else {
        // Add to wishlist
        await http.post(
          Uri.parse('${ApiService.baseUrl}/products/wishlist'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'productId': productId}),
        ).timeout(const Duration(seconds: 15));
        _toast('$productName saved to wishlist ❤️');
      }
    } catch (_) {
      // Revert on error
      setState(() {
        isWished ? _wishlist.add(productId) : _wishlist.remove(productId);
      });
      _toast('Something went wrong');
    } finally {
      if (mounted) setState(() => _wishlistLoading = false);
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

          // ── Header ──
          EcoPageHeader(
            title: '🛍️ Eco Products',
            actions: const [],
          ),

          // ── Search ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                  color: AppColors.green.withOpacity(0.10),
                  blurRadius: 12, offset: const Offset(0, 2))]),
              child: Row(children: [
                const Text('🔍', style: TextStyle(fontSize: 17, color: AppColors.t4)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 13, color: AppColors.t1),
                    decoration: const InputDecoration(
                      hintText: 'Search eco products...',
                      hintStyle: TextStyle(color: AppColors.t4, fontSize: 13),
                      border: InputBorder.none, isDense: true,
                      contentPadding: EdgeInsets.zero),
                    onSubmitted: (val) {
                      _searchQuery = val;
                      _fetchProducts();
                    },
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    _searchQuery = _searchCtrl.text;
                    _fetchProducts();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.green6,
                      borderRadius: BorderRadius.circular(9)),
                    child: const Text('Search',
                      style: TextStyle(fontSize: 11.5,
                        fontWeight: FontWeight.w700, color: AppColors.green)),
                  ),
                ),
              ]),
            ),
          ),

          // ── Chips ──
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
                onTap: () {
                  setState(() => _chipIndex = i);
                  _fetchProducts();
                },
              ),
            ),
          ),

          const SizedBox(height: 4),

          // ── Product List ──
          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.green))
              : _products.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🌿', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text('No products found',
                          style: TextStyle(fontSize: 15,
                            fontWeight: FontWeight.w700, color: AppColors.t2)),
                      ],
                    ))
                : RefreshIndicator(
                    color: AppColors.green,
                    onRefresh: _fetchProducts,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      itemCount: _products.length,
                      itemBuilder: (_, i) {
                        final p          = _products[i];
                        final tags       = _parseList(p['tags']);
                        final hilts      = _parseList(p['highlights']);
                        final bg         = _bgColor(p['category']);
                        final price      = (p['price'] as num).toDouble();
                        final priceStr   = '\$${price.toStringAsFixed(2)}';
                        final productId  = p['id']?.toString() ?? '';
                        final isWished   = _wishlist.contains(productId);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => ProductDetailScreen(
                                product: EcoProduct(
                                  id:           productId,
                                  emoji:        p['emoji'] ?? '🌿',
                                  name:         p['name'] ?? '',
                                  price:        priceStr,
                                  priceValue:   price,
                                  bgColor:      bg,
                                  description:  p['description'] ?? '',
                                  tags:         tags,
                                  highlights:   hilts,
                                  category:     p['category'] ?? '',
                                  affiliateUrl: p['affiliateUrl'],
                                ),
                              ))),
                            child: EcoCard(
                              padding: EdgeInsets.zero,
                              child: Row(children: [

                                // ── Emoji Box ──
                                Stack(
                                  children: [
                                    Container(
                                      width: 90, height: 90,
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          bottomLeft: Radius.circular(20))),
                                      child: Center(child: Text(
                                        p['emoji'] ?? '🌿',
                                        style: const TextStyle(fontSize: 38)))),

                                    // ── Wishlist Heart ──
                                    Positioned(
                                      top: 6, right: 6,
                                      child: GestureDetector(
                                        onTap: () => _toggleWishlist(
                                          productId, p['name'] ?? ''),
                                        child: Container(
                                          width: 26, height: 26,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.9),
                                            shape: BoxShape.circle,
                                            boxShadow: [BoxShadow(
                                              color: Colors.black.withOpacity(0.08),
                                              blurRadius: 4)]),
                                          child: Center(
                                            child: Text(
                                              isWished ? '❤️' : '🤍',
                                              style: const TextStyle(fontSize: 13)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // ── Info ──
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(p['name'] ?? '',
                                          style: const TextStyle(fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.t1)),
                                        Text(p['description'] ?? '',
                                          style: const TextStyle(fontSize: 11,
                                            color: AppColors.t3, height: 1.4),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 5),
                                        Wrap(
                                          spacing: 4,
                                          children: tags.take(2)
                                              .map((t) => EcoTag(label: t))
                                              .toList(),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(children: [
                                          Text(priceStr,
                                            style: const TextStyle(fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.green)),
                                          const Spacer(),
                                          // ── View Button ──
                                          GestureDetector(
                                            onTap: () => Navigator.push(context,
                                              MaterialPageRoute(builder: (_) => ProductDetailScreen(
                                                product: EcoProduct(
                                                  id:           productId,
                                                  emoji:        p['emoji'] ?? '🌿',
                                                  name:         p['name'] ?? '',
                                                  price:        priceStr,
                                                  priceValue:   price,
                                                  bgColor:      bg,
                                                  description:  p['description'] ?? '',
                                                  tags:         tags,
                                                  highlights:   hilts,
                                                  category:     p['category'] ?? '',
                                                  affiliateUrl: p['affiliateUrl'],
                                                ),
                                              ))),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 11, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: AppColors.green6,
                                                borderRadius: BorderRadius.circular(9)),
                                              child: const Text('View',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.green)),
                                            ),
                                          ),
                                        ]),
                                      ],
                                    ),
                                  ),
                                ),
                              ]),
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
}