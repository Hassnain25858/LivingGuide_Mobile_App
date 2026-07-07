// screens/product_detail_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../services/api_service.dart';

// ══════════════ PRODUCT DATA MODEL ══════════════
class EcoProduct {
  final String id;
  final String emoji;
  final String name;
  final String price;
  final double priceValue;
  final Color bgColor;
  final String description;
  final List<String> tags;
  final List<String> highlights;
  final String category;
  final String? affiliateUrl;

  const EcoProduct({
    required this.id,
    required this.emoji,
    required this.name,
    required this.price,
    required this.priceValue,
    required this.bgColor,
    required this.description,
    required this.tags,
    required this.highlights,
    required this.category,
    this.affiliateUrl,
  });
}

// ══════════════ PRODUCT DETAIL SCREEN ══════════════
class ProductDetailScreen extends StatefulWidget {
  final EcoProduct product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isWishlisted    = false;
  bool _wishlistLoading = false;

  @override
  void initState() {
    super.initState();
    _loadWishlistStatus();
  }

  Future<void> _loadWishlistStatus() async {
    try {
      final headers = await ApiService.authHeaders();
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/products/wishlist'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 && mounted) {
        final List data = jsonDecode(res.body);
        setState(() {
          _isWishlisted = data.any((item) => item['productId'] == widget.product.id);
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleWishlist() async {
    setState(() => _wishlistLoading = true);
    try {
      final headers = await ApiService.authHeaders();
      if (_isWishlisted) {
        await http.delete(
          Uri.parse('${ApiService.baseUrl}/products/wishlist/${widget.product.id}'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));
        if (mounted) setState(() { _isWishlisted = false; _wishlistLoading = false; });
        _toast('Removed from wishlist');
      } else {
        await http.post(
          Uri.parse('${ApiService.baseUrl}/products/wishlist'),
          headers: headers,
          body: jsonEncode({'productId': widget.product.id}),
        ).timeout(const Duration(seconds: 10));
        if (mounted) setState(() { _isWishlisted = true; _wishlistLoading = false; });
        _toast('Saved to wishlist 💚');
      }
    } catch (_) {
      if (mounted) setState(() => _wishlistLoading = false);
      _toast('Something went wrong');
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
    final p   = widget.product;
    final top = MediaQuery.of(context).padding.top;
    final bot = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [

          // ── Scrollable Content ──
          CustomScrollView(
            slivers: [

              // ── Hero Header ──
              SliverToBoxAdapter(
                child: Container(
                  color: AppColors.white,
                  padding: EdgeInsets.only(top: top),
                  child: Column(
                    children: [

                      // Back + Wishlist row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.pushReplacementNamed(context, '/products');
                                }
                              },
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.green7,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 6, offset: const Offset(0, 2))]),
                                child: const Center(
                                  child: Text('‹', style: TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.w700,
                                    color: AppColors.t1))),
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: _wishlistLoading ? null : _toggleWishlist,
                              child: Container(
                                width: 38, height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.green7,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 6, offset: const Offset(0, 2))]),
                                child: Center(
                                  child: _wishlistLoading
                                    ? const SizedBox(width: 16, height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2, color: AppColors.green))
                                    : Text(_isWishlisted ? '💚' : '🤍',
                                        style: const TextStyle(fontSize: 18)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Emoji box
                      const SizedBox(height: 24),
                      Container(
                        width: 110, height: 110,
                        decoration: BoxDecoration(
                          color: p.bgColor,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12, offset: const Offset(0, 4))]),
                        child: Center(
                          child: Text(p.emoji,
                            style: const TextStyle(fontSize: 60))),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // ── Body ──
              SliverToBoxAdapter(
                child: Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Product Info ──
                      EcoTag(label: p.category),
                      const SizedBox(height: 10),
                      Text(p.name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.t1)),
                      const SizedBox(height: 6),
                      if (p.description.isNotEmpty)
                        Text(p.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.t3,
                            height: 1.5)),
                      const SizedBox(height: 14),
                      Text(p.price,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green)),

                      // ── Divider ──
                      const SizedBox(height: 20),
                      Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 20),

                      // ── Eco Tags ──
                      if (p.tags.isNotEmpty) ...[
                        const Text('🏷️ Eco Tags',
                          style: TextStyle(fontSize: 13,
                            fontWeight: FontWeight.w800, color: AppColors.t1)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 7, runSpacing: 7,
                          children: p.tags.map((t) => EcoTag(label: t)).toList(),
                        ),
                        const SizedBox(height: 20),
                        Divider(color: AppColors.border, height: 1),
                        const SizedBox(height: 20),
                      ],

                      // ── Key Highlights ──
                      if (p.highlights.isNotEmpty) ...[
                        const Text('✅ Key Highlights',
                          style: TextStyle(fontSize: 13,
                            fontWeight: FontWeight.w800, color: AppColors.t1)),
                        const SizedBox(height: 12),
                        ...p.highlights.map((h) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22, height: 22,
                                margin: const EdgeInsets.only(top: 1, right: 10),
                                decoration: const BoxDecoration(
                                  color: AppColors.green6,
                                  shape: BoxShape.circle),
                                child: const Center(
                                  child: Text('✓', style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w800,
                                    color: AppColors.green)))),
                              Expanded(child: Text(h,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.t2,
                                  height: 1.5))),
                            ],
                          ),
                        )),
                        const SizedBox(height: 10),
                        Divider(color: AppColors.border, height: 1),
                        const SizedBox(height: 20),
                      ],

                      // ── Affiliate Link ──
                      if (p.affiliateUrl != null && p.affiliateUrl!.isNotEmpty) ...[
                        GestureDetector(
                          onTap: () => _toast('Opening product link...'),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: AppColors.green6,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.green, width: 1.5)),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('🔗', style: TextStyle(fontSize: 16)),
                                SizedBox(width: 8),
                                Text('View on Store',
                                  style: TextStyle(fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.green)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Space for bottom button
                      SizedBox(height: bot + 80),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Bottom Wishlist Button ──
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bot + 16),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1)),
                boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16, offset: const Offset(0, -3))]),
              child: GestureDetector(
                onTap: _wishlistLoading ? null : _toggleWishlist,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isWishlisted
                        ? [const Color(0xFFB71C1C), const Color(0xFFE53935)]
                        : [AppColors.green, AppColors.green2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(
                      color: (_isWishlisted
                        ? Colors.red : AppColors.green).withOpacity(0.25),
                      blurRadius: 16, offset: const Offset(0, 5))]),
                  child: _wishlistLoading
                    ? const Center(child: SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white)))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_isWishlisted ? '💚' : '🤍',
                            style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Text(
                            _isWishlisted
                              ? 'Remove from Wishlist'
                              : 'Save to Wishlist',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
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
}