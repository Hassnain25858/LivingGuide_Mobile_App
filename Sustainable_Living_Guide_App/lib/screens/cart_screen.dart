import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';
import '../models/cart_model.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _orderPlaced = false;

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
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // ── Header ──
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              left: 20, right: 20, bottom: 16,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.green7,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Center(
                      child: Text('‹',
                        style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700,
                          color: AppColors.t2,
                        )),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('🛒 My Cart',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 19, fontWeight: FontWeight.w800,
                      color: AppColors.t1,
                    )),
                ),
                // Clear all button
                ValueListenableBuilder<List<CartItem>>(
                  valueListenable: CartProvider.of(context),
                  builder: (context, items, _) {
                    if (items.isEmpty) return const SizedBox();
                    return GestureDetector(
                      onTap: () {
                        CartProvider.of(context).clear();
                        _toast('Cart cleared');
                      },
                      child: const Text('Clear',
                        style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700,
                          color: AppColors.green,
                        )),
                    );
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: ValueListenableBuilder<List<CartItem>>(
              valueListenable: CartProvider.of(context),
              builder: (context, items, _) {
                if (_orderPlaced) return _buildSuccess();
                if (items.isEmpty) return _buildEmpty();
                return _buildCart(items);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCart(List<CartItem> items) {
    final cart = CartProvider.of(context);
    final subtotal = cart.totalPrice;
    const delivery = 2.99;
    const discount = 1.50;
    final total = subtotal + delivery - discount;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 200),
          children: [
            // ── Item count badge ──
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.green6,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${items.length} item${items.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 11.5, fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      )),
                  ),
                ],
              ),
            ),

            // ── Cart Items ──
            ...items.map((item) => _cartItemCard(item, cart)),

            const SizedBox(height: 12),

            // ── Promo Code ──
            EcoCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Text('🏷️', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Apply promo code',
                      style: TextStyle(
                        fontSize: 13, color: AppColors.t3,
                        fontWeight: FontWeight.w600,
                      )),
                  ),
                  GestureDetector(
                    onTap: () => _toast('ECOLIVING10 applied! 🎉'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.green6,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Text('Apply',
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: AppColors.green,
                        )),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Order Summary ──
            EcoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📋 Order Summary',
                    style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800,
                      color: AppColors.t1,
                    )),
                  const SizedBox(height: 12),
                  _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}', false),
                  const SizedBox(height: 7),
                  _summaryRow('Delivery', '\$${delivery.toStringAsFixed(2)}', false),
                  const SizedBox(height: 7),
                  _summaryRow('Eco Discount', '-\$${discount.toStringAsFixed(2)}', true),
                  const Divider(color: AppColors.border, height: 20),
                  _summaryRow('Total', '\$${total.toStringAsFixed(2)}', false, isTotal: true),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Eco benefit badge ──
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.green7,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.green5),
              ),
              child: const Row(
                children: [
                  Text('🌿', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This order saves ~2.4kg of plastic from landfills!',
                      style: TextStyle(
                        fontSize: 12, color: AppColors.green,
                        fontWeight: FontWeight.w600, height: 1.4,
                      )),
                  ),
                ],
              ),
            ),
          ],
        ),

        // ── Checkout bar ──
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 16, offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total to Pay',
                      style: TextStyle(fontSize: 12, color: AppColors.t4)),
                    Text('\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800,
                        color: AppColors.green,
                      )),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    cart.clear();
                    setState(() => _orderPlaced = true);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.green, AppColors.green2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.green.withOpacity(0.32),
                          blurRadius: 20, offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🌿', style: TextStyle(fontSize: 16)),
                        SizedBox(width: 8),
                        Text('Place Eco Order',
                          style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: Colors.white,
                          )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _cartItemCard(CartItem item, CartController cart) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withOpacity(0.08),
            blurRadius: 10, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Emoji image
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: item.bgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(item.emoji, style: const TextStyle(fontSize: 32))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                  style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppColors.t1,
                  )),
                const SizedBox(height: 3),
                Text(item.price,
                  style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  )),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Qty controls
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.green7,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _miniBtn('−', () => cart.decrement(item)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('${item.quantity}',
                              style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w800,
                                color: AppColors.t1,
                              )),
                          ),
                          _miniBtn('+', () => cart.increment(item)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Delete
                    GestureDetector(
                      onTap: () {
                        cart.removeItem(item);
                        _toast('${item.name} removed');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCE4EC),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Text('🗑️',
                          style: TextStyle(fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: label == '+' ? AppColors.green : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(label,
            style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: label == '+' ? Colors.white : AppColors.t2,
            )),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, bool isDiscount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
          style: TextStyle(
            fontSize: isTotal ? 14 : 12.5,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            color: isTotal ? AppColors.t1 : AppColors.t3,
          )),
        Text(value,
          style: TextStyle(
            fontSize: isTotal ? 15 : 12.5,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w700,
            color: isDiscount ? AppColors.green : (isTotal ? AppColors.green : AppColors.t1),
          )),
      ],
    );
  }

  // ── Empty state ──
  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(
                color: AppColors.green6, shape: BoxShape.circle,
              ),
              child: const Center(child: Text('🛒', style: TextStyle(fontSize: 44))),
            ),
            const SizedBox(height: 20),
            const Text('Your Cart is Empty',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.t1,
              )),
            const SizedBox(height: 8),
            const Text(
              'Browse our eco-friendly products\nand add them to your cart.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: AppColors.t3, height: 1.6),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.green, AppColors.green2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withOpacity(0.32),
                      blurRadius: 20, offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text('Browse Products 🌿',
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white,
                  )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Order success state ──
  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(
                color: AppColors.green6, shape: BoxShape.circle,
              ),
              child: const Center(child: Text('✅', style: TextStyle(fontSize: 44))),
            ),
            const SizedBox(height: 20),
            const Text('Order Placed! 🎉',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.t1,
              )),
            const SizedBox(height: 8),
            const Text(
              'Thank you for your eco-friendly purchase!\nYou saved ~2.4kg of plastic. 🌿',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: AppColors.t3, height: 1.6),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.green7,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🌍 +15 Eco Points earned!',
                    style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    )),
                ],
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.green, AppColors.green2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withOpacity(0.32),
                      blurRadius: 20, offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text('Continue Shopping',
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white,
                  )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
