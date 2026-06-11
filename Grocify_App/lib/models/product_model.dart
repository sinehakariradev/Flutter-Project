// lib/models/product_model.dart
import 'package:flutter/material.dart';

class CategoryModel {
  final int id;
  final String name;
  final String? iconUrl;
  final String colorHex;
  final String? description;

  CategoryModel({required this.id, required this.name,
    this.iconUrl, this.colorHex = '#4CAF50', this.description});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'], name: j['name'], iconUrl: j['icon_url'],
    colorHex: j['color_hex'] ?? '#4CAF50', description: j['description'],
  );

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

class ProductModel {
  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final double? originalPrice;
  final String? imageUrl;
  final String unit;
  final int stockQty;
  final bool isFeatured;
  final double rating;
  final int reviewsCount;
  final String? categoryName;
  final String? colorHex;

  ProductModel({
    required this.id, required this.categoryId, required this.name,
    this.description, required this.price, this.originalPrice,
    this.imageUrl, this.unit = 'piece', this.stockQty = 0,
    this.isFeatured = false, this.rating = 0.0, this.reviewsCount = 0,
    this.categoryName, this.colorHex,
  });

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
    id:            j['id'],
    categoryId:    j['category_id'],
    name:          j['name'],
    description:   j['description'],
    price:         double.parse(j['price'].toString()),
    originalPrice: j['original_price'] != null ? double.parse(j['original_price'].toString()) : null,
    imageUrl:      j['image_url'],
    unit:          j['unit'] ?? 'piece',
    stockQty:      j['stock_qty'] ?? 0,
    isFeatured:    j['is_featured'] == 1 || j['is_featured'] == true,
    rating:        double.parse((j['rating'] ?? 0).toString()),
    reviewsCount:  j['reviews_count'] ?? 0,
    categoryName:  j['category_name'],
    colorHex:      j['color_hex'],
  );

  bool get hasDiscount => originalPrice != null && originalPrice! > price;
  int get discountPercent => hasDiscount
      ? (((originalPrice! - price) / originalPrice!) * 100).round() : 0;

  Color get categoryColor {
    final hex = (colorHex ?? '4CAF50').replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

// ── Cart item model ───────────────────────────────────────────────────────────
class CartItemModel {
  final int id;
  final int productId;
  final String name;
  final double price;
  final String? imageUrl;
  final String unit;
  int quantity;
  final double subtotal;
  final int stockQty;

  CartItemModel({
    required this.id, required this.productId, required this.name,
    required this.price, this.imageUrl, this.unit = 'piece',
    required this.quantity, required this.subtotal, this.stockQty = 0,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> j) => CartItemModel(
    id:        j['id'],
    productId: j['product_id'],
    name:      j['name'],
    price:     double.parse(j['price'].toString()),
    imageUrl:  j['image_url'],
    unit:      j['unit'] ?? 'piece',
    quantity:  j['quantity'],
    subtotal:  double.parse(j['subtotal'].toString()),
    stockQty:  j['stock_qty'] ?? 0,
  );
}

// ── Order model ───────────────────────────────────────────────────────────────
class OrderModel {
  final int id;
  final double totalAmount;
  final double deliveryCharge;
  final double finalAmount;
  final String deliveryAddress;
  final String paymentMethod;
  final String paymentStatus;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id, required this.totalAmount, required this.deliveryCharge,
    required this.finalAmount, required this.deliveryAddress,
    required this.paymentMethod, required this.paymentStatus,
    required this.status, required this.createdAt, this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id:              j['id'],
    totalAmount:     double.parse(j['total_amount'].toString()),
    deliveryCharge:  double.parse(j['delivery_charge'].toString()),
    finalAmount:     double.parse(j['final_amount'].toString()),
    deliveryAddress: j['delivery_address'],
    paymentMethod:   j['payment_method'],
    paymentStatus:   j['payment_status'],
    status:          j['status'],
    createdAt:       DateTime.parse(j['created_at']),
    items:           j['items'] != null
        ? (j['items'] as List).map((i) => OrderItemModel.fromJson(i)).toList()
        : [],
  );
}

class OrderItemModel {
  final int id;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final String? imageUrl;

  OrderItemModel({required this.id, required this.productName,
    required this.unitPrice, required this.quantity,
    required this.subtotal, this.imageUrl});

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
    id:          j['id'],
    productName: j['product_name'],
    unitPrice:   double.parse(j['unit_price'].toString()),
    quantity:    j['quantity'],
    subtotal:    double.parse(j['subtotal'].toString()),
    imageUrl:    j['image_url'],
  );
}
