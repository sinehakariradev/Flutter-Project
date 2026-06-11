// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'category_products_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pp = context.read<ProductProvider>();
      if (pp.products.isEmpty) pp.fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pp   = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppConstants.primary,
          onRefresh: () => context.read<ProductProvider>().fetchAll(),
          child: CustomScrollView(
            slivers: [
              // ── App bar ────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(children: [
                    // Top row
                    Row(children: [
                      // Location
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            const Icon(Icons.location_on_rounded, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            Text('Deliver to', style: TextStyle(
                                color: Colors.white.withOpacity(0.75), fontSize: 12, fontFamily: 'Poppins')),
                          ]),
                          Text(auth.user?.address ?? 'Your Location',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white,
                                  fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                        ]),
                      ),
                      // Cart button
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CartScreen())),
                        child: Stack(children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                            child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 22),
                          ),
                          if (cart.itemCount > 0)
                            Positioned(
                              top: 0, right: 0,
                              child: Container(
                                width: 18, height: 18,
                                decoration: const BoxDecoration(
                                  color: AppConstants.accent, shape: BoxShape.circle),
                                child: Center(child: Text('${cart.itemCount}',
                                    style: const TextStyle(color: Colors.white,
                                        fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins'))),
                              ),
                            ),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    // Greeting
                    Align(alignment: Alignment.centerLeft,
                      child: Text('Hello, ${auth.user?.name.split(' ').first ?? 'there'}! 👋',
                          style: const TextStyle(color: Colors.white, fontSize: 20,
                              fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                    ),
                    const SizedBox(height: 4),
                    const Align(alignment: Alignment.centerLeft,
                      child: Text('What groceries do you need today?',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontFamily: 'Poppins'))),
                    const SizedBox(height: 16),
                    // Search bar
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SearchScreen())),
                      child: Container(
                        height: 48, padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1),
                              blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: Row(children: [
                          const Icon(Icons.search_rounded, color: AppConstants.textGrey, size: 20),
                          const SizedBox(width: 10),
                          const Text('Search fruits, vegetables...',
                              style: TextStyle(color: AppConstants.textLight,
                                  fontSize: 14, fontFamily: 'Poppins')),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryPale,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.tune_rounded, color: AppConstants.primary, size: 16),
                          ),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),

              // ── Content ────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: pp.loading
                    ? const Padding(padding: EdgeInsets.only(top: 60),
                        child: Center(child: CircularProgressIndicator(color: AppConstants.primary)))
                    : Column(children: [
                        const SizedBox(height: 20),
                        // Categories
                        SectionHeader(title: 'Categories', actionLabel: 'See All',
                          onAction: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const AllCategoriesScreen()))),
                        _CategoriesRow(categories: pp.categories),
                        const SizedBox(height: 8),
                        // Featured Today
                        SectionHeader(title: 'Featured Today 🔥', actionLabel: 'See All',
                          onAction: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => AllProductsScreen(
                                  title: 'Featured Today', products: pp.featured)))),
                        _FeaturedList(products: pp.featured),
                        const SizedBox(height: 8),
                        // All Products
                        SectionHeader(title: 'All Products', actionLabel: 'See All',
                          onAction: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => AllProductsScreen(
                                  title: 'All Products', products: pp.products)))),
                        _ProductGrid(products: pp.products.take(8).toList()),
                        const SizedBox(height: 24),
                      ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Categories horizontal row ─────────────────────────────────────────────────
class _CategoriesRow extends StatelessWidget {
  final List<CategoryModel> categories;
  const _CategoriesRow({required this.categories});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 100,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final cat = categories[i];
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => CategoryProductsScreen(category: cat))),
          child: Container(
            width: 72, margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 58, height: 58,
                decoration: BoxDecoration(
                  color: cat.color.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: cat.color.withOpacity(0.25), width: 1.5),
                ),
                child: ClipOval(child: Image.network(cat.iconUrl ?? '',
                    width: 32, height: 32, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(Icons.category_rounded,
                        color: cat.color, size: 28))),
              ),
              const SizedBox(height: 6),
              Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                      color: AppConstants.textDark, fontFamily: 'Poppins')),
            ]),
          ),
        );
      },
    ),
  );
}

// ── Featured horizontal list ──────────────────────────────────────────────────
class _FeaturedList extends StatelessWidget {
  final List<ProductModel> products;
  const _FeaturedList({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const Padding(
        padding: EdgeInsets.all(16), child: Center(child: Text('No featured products.')));
    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        itemBuilder: (_, i) => FeaturedProductCard(product: products[i]),
      ),
    );
  }
}

// ── Product grid ──────────────────────────────────────────────────────────────
class _ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  const _ProductGrid({required this.products});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.72,
        crossAxisSpacing: 12, mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (_, i) => ProductCard(product: products[i]),
    ),
  );
}

// ── All Categories screen (popup from See All) ────────────────────────────────
class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<ProductProvider>().categories;
    return Scaffold(
      appBar: AppBar(title: const Text('All Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 0.9),
        itemCount: cats.length,
        itemBuilder: (_, i) {
          final cat = cats[i];
          return GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => CategoryProductsScreen(category: cat))),
            child: Container(
              decoration: BoxDecoration(
                color: cat.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cat.color.withOpacity(0.2)),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Image.network(cat.iconUrl ?? '', height: 44, width: 44,
                    errorBuilder: (_, __, ___) => Icon(Icons.category, color: cat.color, size: 40)),
                const SizedBox(height: 8),
                Text(cat.name, textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: cat.color, fontFamily: 'Poppins')),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ── All products screen ────────────────────────────────────────────────────────
class AllProductsScreen extends StatelessWidget {
  final String title;
  final List<ProductModel> products;
  const AllProductsScreen({super.key, required this.title, required this.products});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.72,
          crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: products.length,
      itemBuilder: (_, i) => ProductCard(product: products[i]),
    ),
  );
}
