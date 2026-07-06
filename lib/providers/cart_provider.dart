import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get deliveryFee => subtotal >= 500 ? 0 : 50;
  double get total => subtotal + deliveryFee;
  bool get isEmpty => _items.isEmpty;

  CartProvider() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString('cart');
    if (cartJson != null) {
      final List<dynamic> decoded = jsonDecode(cartJson);
      _items = decoded.map((e) => CartItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = jsonEncode(_items.map((e) => e.toJson()).toList());
    await prefs.setString('cart', cartJson);
  }

  void addToCart(ProductModel product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere((item) => item.productId == product.id);

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      final newQuantity = existingItem.quantity + quantity;
      
      if (newQuantity <= product.stockQuantity) {
        _items[existingIndex] = existingItem.copyWith(quantity: newQuantity);
      } else {
        return;
      }
    } else {
      if (quantity <= product.stockQuantity) {
        _items.add(CartItem(
          productId: product.id,
          name: product.name,
          price: product.finalPrice,
          quantity: quantity,
          image: product.thumbnail ?? (product.images.isNotEmpty ? product.images.first : ''),
          maxStock: product.stockQuantity,
        ));
      } else {
        return;
      }
    }

    _saveCart();
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(productId);
      } else if (quantity <= _items[index].maxStock) {
        _items[index] = _items[index].copyWith(quantity: quantity);
        _saveCart();
        notifyListeners();
      }
    }
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  bool isInCart(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  int getQuantity(String productId) {
    final item = _items.firstWhere(
      (item) => item.productId == productId,
      orElse: () => CartItem(
        productId: '', name: '', price: 0, quantity: 0, image: '', maxStock: 0,
      ),
    );
    return item.quantity;
  }
}