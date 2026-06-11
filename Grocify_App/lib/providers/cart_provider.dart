// lib/providers/cart_provider.dart
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItemModel> _items  = [];
  double              _total  = 0.0;
  bool                _loading = false;
  String?             _error;

  List<CartItemModel> get items   => _items;
  double              get total   => _total;
  bool                get loading => _loading;
  String?             get error   => _error;
  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);

  void _parse(Map<String, dynamic> res) {
    if (res['success'] == true) {
      _items = (res['items'] as List).map((i) => CartItemModel.fromJson(i)).toList();
      _total = double.tryParse(res['total'].toString()) ?? 0.0;
    }
  }

  Future<void> fetchCart() async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.get('/cart', auth: true);
      _parse(res);
    } catch (e) { _error = 'Failed to load cart.'; }
    _loading = false; notifyListeners();
  }

  Future<bool> addToCart(int productId, {int qty = 1}) async {
    try {
      final res = await ApiService.post('/cart', {'product_id': productId, 'quantity': qty}, auth: true);
      _parse(res); notifyListeners();
      return res['success'] == true;
    } catch (e) { return false; }
  }

  Future<bool> updateQty(int cartItemId, int qty) async {
    try {
      final res = await ApiService.put('/cart/$cartItemId', {'quantity': qty}, auth: true);
      _parse(res); notifyListeners();
      return res['success'] == true;
    } catch (e) { return false; }
  }

  Future<bool> removeItem(int cartItemId) async {
    try {
      final res = await ApiService.delete('/cart/$cartItemId', auth: true);
      _parse(res); notifyListeners();
      return res['success'] == true;
    } catch (e) { return false; }
  }

  Future<bool> clearCart() async {
    try {
      final res = await ApiService.delete('/cart', auth: true);
      if (res['success'] == true) { _items = []; _total = 0; notifyListeners(); return true; }
      return false;
    } catch (e) { return false; }
  }

  bool isInCart(int productId) => _items.any((i) => i.productId == productId);
  int  qtyInCart(int productId) {
    final match = _items.where((i) => i.productId == productId);
    return match.isEmpty ? 0 : match.first.quantity;
  }
  CartItemModel? cartItem(int productId) {
    final match = _items.where((i) => i.productId == productId);
    return match.isEmpty ? null : match.first;
  }

  void clear() { _items = []; _total = 0; notifyListeners(); }
}
