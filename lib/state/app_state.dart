import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class AppState extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  final List<CartItem> _cart = [];
  List<Product> _products = [];
  bool _isLoading = false;

  UnmodifiableListView<Product> get products => UnmodifiableListView(_products);
  UnmodifiableListView<CartItem> get cart => UnmodifiableListView(_cart);
  bool get isLoading => _isLoading;

  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);
  double get cartTotal => _cart.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> initialize() async {
    await _databaseHelper.database;
    await refreshProducts();
  }

  Future<void> refreshProducts({bool includeInactive = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = await _databaseHelper.getProducts(
        includeInactive: includeInactive,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Product> productsByCategory(String category) {
    return _products
        .where((product) => product.category == category && product.isActive)
        .toList();
  }

  void addToCart(Product product, {int quantity = 1}) {
    if (quantity < 1) return;

    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _cart[index].quantity += quantity;
    } else {
      _cart.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void increaseQuantity(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity <= 1) {
      _cart.remove(item);
    } else {
      item.quantity--;
    }
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _cart.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<int> placeOrder({
    required String customerName,
    required String phone,
    required String address,
    required String deliveryType,
    required String paymentMethod,
  }) async {
    final orderId = await _databaseHelper.createOrder(
      customerName: customerName,
      phone: phone,
      address: address,
      deliveryType: deliveryType,
      paymentMethod: paymentMethod,
      items: List<CartItem>.from(_cart),
    );
    clearCart();
    return orderId;
  }
}
