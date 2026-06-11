// lib/providers/product_provider.dart
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel>   _products   = [];
  List<ProductModel>   _featured   = [];
  List<CategoryModel>  _categories = [];
  bool   _loading = false;
  String? _error;

  List<ProductModel>  get products   => _products;
  List<ProductModel>  get featured   => _featured;
  List<CategoryModel> get categories => _categories;
  bool                get loading    => _loading;
  String?             get error      => _error;

  Future<void> fetchAll() async {
    _loading = true; notifyListeners();
    try {
      final res  = await ApiService.get('/products');
      final catR = await ApiService.get('/products/categories');
      if (res['success']  == true) _products   = (res['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
      if (catR['success'] == true) _categories = (catR['categories'] as List).map((c) => CategoryModel.fromJson(c)).toList();
      _featured = _products.where((p) => p.isFeatured).toList();
    } catch (e) { _error = 'Failed to load products.'; }
    _loading = false; notifyListeners();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final res = await ApiService.get('/products?search=$query');
      if (res['success'] == true)
        return (res['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
    } catch (_) {}
    return [];
  }

  Future<List<ProductModel>> getByCategory(int catId) async {
    try {
      final res = await ApiService.get('/products/categories/$catId');
      if (res['success'] == true)
        return (res['products'] as List).map((p) => ProductModel.fromJson(p)).toList();
    } catch (_) {}
    return [];
  }

  Future<ProductModel?> getProduct(int id) async {
    try {
      final res = await ApiService.get('/products/$id');
      if (res['success'] == true) return ProductModel.fromJson(res['product']);
    } catch (_) {}
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/providers/favourite_provider.dart
// ─────────────────────────────────────────────────────────────────────────────
class FavouriteProvider extends ChangeNotifier {
  List<ProductModel> _favourites = [];
  Set<int>           _favIds     = {};
  bool               _loading    = false;

  List<ProductModel> get favourites => _favourites;
  bool               get loading    => _loading;
  bool isFavourite(int id) => _favIds.contains(id);

  Future<void> fetchFavourites() async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.get('/favourites', auth: true);
      if (res['success'] == true) {
        _favourites = (res['favourites'] as List).map((p) => ProductModel.fromJson(p)).toList();
        _favIds     = _favourites.map((p) => p.id).toSet();
      }
    } catch (_) {}
    _loading = false; notifyListeners();
  }

  Future<bool> toggle(int productId) async {
    try {
      if (_favIds.contains(productId)) {
        final res = await ApiService.delete('/favourites/$productId', auth: true);
        if (res['success'] == true) {
          _favIds.remove(productId);
          _favourites.removeWhere((p) => p.id == productId);
          notifyListeners(); return false;
        }
      } else {
        final res = await ApiService.post('/favourites', {'product_id': productId}, auth: true);
        if (res['success'] == true) {
          _favIds.add(productId);
          notifyListeners(); return true;
        }
      }
    } catch (_) {}
    return _favIds.contains(productId);
  }

  void clear() { _favourites = []; _favIds = {}; notifyListeners(); }
}
