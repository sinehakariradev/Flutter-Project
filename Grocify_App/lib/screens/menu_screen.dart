// lib/screens/menu_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import 'category_products_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        title: const Text('Menu'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: AppConstants.divider)),
      ),
      body: pp.loading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primary))
          : pp.categories.isEmpty
              ? const Center(child: Text('No categories found.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisSpacing: 14,
                      crossAxisSpacing: 14, childAspectRatio: 1.1),
                  itemCount: pp.categories.length,
                  itemBuilder: (_, i) {
                    final cat = pp.categories[i];
                    return GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => CategoryProductsScreen(category: cat))),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                            colors: [cat.color.withOpacity(0.15), cat.color.withOpacity(0.05)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cat.color.withOpacity(0.2)),
                          boxShadow: [BoxShadow(color: cat.color.withOpacity(0.1),
                              blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Container(
                            width: 64, height: 64,
                            decoration: BoxDecoration(
                              color: cat.color.withOpacity(0.15), shape: BoxShape.circle),
                            child: Image.network(cat.iconUrl ?? '', width: 40, height: 40,
                                errorBuilder: (_, __, ___) =>
                                    Icon(Icons.category_rounded, color: cat.color, size: 36)),
                          ),
                          const SizedBox(height: 10),
                          Text(cat.name, textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                                  color: cat.color, fontFamily: 'Poppins')),
                          const SizedBox(height: 2),
                          Text('Tap to explore', style: TextStyle(fontSize: 11,
                              color: cat.color.withOpacity(0.7), fontFamily: 'Poppins')),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// lib/screens/favourites_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
