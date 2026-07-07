import 'package:flutter/material.dart';

// ══════════════ CART ITEM MODEL ══════════════
class CartItem {
  final String emoji;
  final String name;
  final String price;
  final double priceValue;
  final Color bgColor;
  int quantity;

  CartItem({
    required this.emoji,
    required this.name,
    required this.price,
    required this.priceValue,
    required this.bgColor,
    this.quantity = 1,
  });
}

// ══════════════ CART CONTROLLER (ValueNotifier) ══════════════
class CartController extends ValueNotifier<List<CartItem>> {
  CartController() : super([]);

  List<CartItem> get items => value;

  int get totalCount => value.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => value.fold(0.0, (sum, item) => sum + (item.priceValue * item.quantity));

  void addItem(CartItem newItem) {
    final existing = value.where((i) => i.name == newItem.name).firstOrNull;
    if (existing != null) {
      existing.quantity++;
    } else {
      value.add(newItem);
    }
    notifyListeners();
  }

  void removeItem(CartItem item) {
    value.remove(item);
    notifyListeners();
  }

  void increment(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decrement(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      value.remove(item);
    }
    notifyListeners();
  }

  void clear() {
    value.clear();
    notifyListeners();
  }
}

// ══════════════ INHERITED CART (provides cart to widget tree) ══════════════
class CartProvider extends InheritedNotifier<CartController> {
  const CartProvider({
    super.key,
    required CartController cart,
    required super.child,
  }) : super(notifier: cart);

  static CartController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<CartProvider>();
    assert(provider != null, 'No CartProvider found in widget tree. Wrap your app with CartProvider.');
    return provider!.notifier!;
  }
}
