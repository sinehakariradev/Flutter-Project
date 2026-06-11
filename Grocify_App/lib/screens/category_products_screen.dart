// lib/screens/category_products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';

class CategoryProductsScreen extends StatefulWidget {
  final CategoryModel category;
  const CategoryProductsScreen({super.key, required this.category});
  @override State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  List<ProductModel> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await context.read<ProductProvider>().getByCategory(widget.category.id);
    if (mounted) setState(() { _products = res; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 150,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(cat.name, style: const TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: Colors.white)),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [cat.color, cat.color.withOpacity(0.7)],
                ),
              ),
              child: Center(child: Image.network(cat.iconUrl ?? '', height: 80,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.category_rounded, color: Colors.white, size: 64))),
            ),
          ),
          backgroundColor: cat.color,
          foregroundColor: Colors.white,
        ),
        SliverToBoxAdapter(
          child: _loading
              ? const Padding(padding: EdgeInsets.only(top: 60),
                  child: Center(child: CircularProgressIndicator(color: AppConstants.primary)))
              : _products.isEmpty
                  ? const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No Products',
                      subtitle: 'No products available in this category yet.',
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text('${_products.length} products',
                              style: const TextStyle(color: AppConstants.textGrey,
                                  fontFamily: 'Poppins', fontSize: 13)),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, childAspectRatio: 0.72,
                              crossAxisSpacing: 12, mainAxisSpacing: 12),
                          itemCount: _products.length,
                          itemBuilder: (_, i) => ProductCard(product: _products[i]),
                        ),
                      ]),
                    ),
        ),
      ]),
    );
  }
}
