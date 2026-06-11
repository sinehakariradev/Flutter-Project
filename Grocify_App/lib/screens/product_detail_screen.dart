// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:grocify/providers/product_provider.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favourite_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: CustomScrollView(slivers: [
        // ── Hero image app bar ───────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppConstants.white,
          foregroundColor: AppConstants.textDark,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              GrocifyImage(url: product.imageUrl, fit: BoxFit.cover),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.05)],
                  ),
                ),
              ),
              // Discount badge
              if (product.hasDiscount)
                Positioned(bottom: 16, left: 16,
                    child: DiscountBadge(percent: product.discountPercent)),
            ]),
          ),
          actions: [
            Consumer<FavouriteProvider>(
              builder: (_, fav, __) => IconButton(
                onPressed: () => fav.toggle(product.id),
                icon: Icon(
                  fav.isFavourite(product.id)
                      ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: AppConstants.accent,
                ),
              ),
            ),
          ],
        ),

        // ── Details ─────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: AppConstants.bgLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: product.categoryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(product.categoryName ?? '',
                    style: TextStyle(color: product.categoryColor,
                        fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
              ),
              const SizedBox(height: 10),

              // Name
              Text(product.name, style: const TextStyle(fontSize: 24,
                  fontWeight: FontWeight.w800, color: AppConstants.textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 4),
              Text(product.unit, style: const TextStyle(
                  fontSize: 14, color: AppConstants.textGrey, fontFamily: 'Poppins')),
              const SizedBox(height: 10),

              // Rating
              Row(children: [
                RatingStars(rating: product.rating, count: product.reviewsCount, size: 16),
                const SizedBox(width: 8),
                Text('${product.rating}', style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppConstants.textDark,
                    fontFamily: 'Poppins', fontSize: 14)),
              ]),
              const SizedBox(height: 16),

              // Price row
              Row(children: [
                Text('Rs ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                        color: AppConstants.primary, fontFamily: 'Poppins')),
                if (product.hasDiscount) ...[
                  const SizedBox(width: 10),
                  Text('Rs ${product.originalPrice!.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 18, color: AppConstants.textLight,
                          decoration: TextDecoration.lineThrough, fontFamily: 'Poppins')),
                ],
              ]),
              const SizedBox(height: 4),

              // Stock
              Row(children: [
                Icon(
                  product.stockQty > 0 ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  size: 16,
                  color: product.stockQty > 0 ? AppConstants.primary : AppConstants.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  product.stockQty > 0 ? 'In Stock (${product.stockQty} available)' : 'Out of Stock',
                  style: TextStyle(
                    color: product.stockQty > 0 ? AppConstants.primary : AppConstants.accent,
                    fontSize: 13, fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                  ),
                ),
              ]),
              const SizedBox(height: 20),

              // Description
              if (product.description != null && product.description!.isNotEmpty) ...[
                const Text('About This Product', style: TextStyle(fontSize: 16,
                    fontWeight: FontWeight.w700, color: AppConstants.textDark, fontFamily: 'Poppins')),
                const SizedBox(height: 8),
                Text(product.description!, style: const TextStyle(
                    fontSize: 14, color: AppConstants.textGrey, height: 1.6, fontFamily: 'Poppins')),
                const SizedBox(height: 20),
              ],

              // Info cards
              Row(children: [
                _infoCard(Icons.local_shipping_outlined, 'Free Delivery', 'On orders above Rs 500'),
                const SizedBox(width: 10),
                _infoCard(Icons.verified_outlined, 'Quality Assured', '100% fresh & genuine'),
              ]),
              const SizedBox(height: 24),

              // Add to cart / quantity
              Consumer<CartProvider>(
                builder: (_, cart, __) {
                  final inCart = cart.isInCart(product.id);
                  final qty    = cart.qtyInCart(product.id);
                  final item   = cart.cartItem(product.id);

                  return Column(children: [
                    if (inCart) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryPale,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppConstants.primaryLight.withOpacity(0.3)),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('Quantity in Cart',
                              style: TextStyle(color: AppConstants.primary,
                                  fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
                          Row(children: [
                            _qBtn(Icons.remove_rounded, () async {
                              if (qty <= 1) await cart.removeItem(item!.id);
                              else await cart.updateQty(item!.id, qty - 1);
                            }),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text('$qty', style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800,
                                  color: AppConstants.primary, fontFamily: 'Poppins')),
                            ),
                            _qBtn(Icons.add_rounded, () => cart.updateQty(item!.id, qty + 1)),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(children: [
                      Expanded(
                        child: GrocifyButton(
                          label: inCart ? 'Update Cart' : 'Add to Cart',
                          icon: Icons.shopping_cart_outlined,
                          onPressed: product.stockQty > 0
                              ? () => cart.addToCart(product.id) : null,
                        ),
                      ),
                      if (inCart) ...[
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const CartScreen())),
                          child: Container(
                            height: 52, width: 52,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppConstants.primary, width: 1.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.shopping_bag_outlined, color: AppConstants.primary),
                          ),
                        ),
                      ],
                    ]),
                  ]);
                },
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _infoCard(IconData icon, String title, String sub) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppConstants.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppConstants.cardShadow, blurRadius: 8)],
      ),
      child: Column(children: [
        Icon(icon, color: AppConstants.primary, size: 24),
        const SizedBox(height: 6),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: AppConstants.textDark, fontFamily: 'Poppins')),
        Text(sub, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 10, color: AppConstants.textGrey, fontFamily: 'Poppins')),
      ]),
    ),
  );

  Widget _qBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34, height: 34,
      decoration: BoxDecoration(
        color: AppConstants.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    ),
  );
}
