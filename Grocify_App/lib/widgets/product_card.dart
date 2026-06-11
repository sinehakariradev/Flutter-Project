// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:grocify/providers/product_provider.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favourite_provider.dart';
import '../screens/product_detail_screen.dart';
import '../utils/constants.dart';
import 'common_widgets.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool showFavourite;

  const ProductCard({super.key, required this.product, this.showFavourite = true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product))),
      child: Container(
        decoration: BoxDecoration(
          color: AppConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppConstants.cardShadow,
              blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Image
          Stack(children: [
            GrocifyImage(url: product.imageUrl, height: 130, width: double.infinity,
                fit: BoxFit.cover, radius: const BorderRadius.vertical(top: Radius.circular(16))),
            // Discount badge
            if (product.hasDiscount)
              Positioned(top: 8, left: 8,
                  child: DiscountBadge(percent: product.discountPercent)),
            // Favourite
            if (showFavourite)
              Positioned(top: 6, right: 6,
                  child: _FavButton(productId: product.id)),
          ]),
          // Info
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      color: AppConstants.textDark, fontFamily: 'Poppins')),
              const SizedBox(height: 2),
              Text(product.unit, style: const TextStyle(fontSize: 11,
                  color: AppConstants.textGrey, fontFamily: 'Poppins')),
              const SizedBox(height: 4),
              RatingStars(rating: product.rating, count: product.reviewsCount, size: 12),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rs ${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                          color: AppConstants.primary, fontFamily: 'Poppins')),
                  if (product.hasDiscount)
                    Text('Rs ${product.originalPrice!.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11, color: AppConstants.textLight,
                            decoration: TextDecoration.lineThrough, fontFamily: 'Poppins')),
                ]),
                _AddToCartBtn(product: product),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _FavButton extends StatelessWidget {
  final int productId;
  const _FavButton({required this.productId});

  @override
  Widget build(BuildContext context) {
    return Consumer<FavouriteProvider>(
      builder: (_, fav, __) => GestureDetector(
        onTap: () => fav.toggle(productId),
        child: Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
            color: fav.isFavourite(productId)
                ? AppConstants.accent.withOpacity(0.15)
                : Colors.white.withOpacity(0.85),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Icon(
            fav.isFavourite(productId) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: AppConstants.accent, size: 16,
          ),
        ),
      ),
    );
  }
}

class _AddToCartBtn extends StatelessWidget {
  final ProductModel product;
  const _AddToCartBtn({required this.product});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (_, cart, __) {
        final inCart = cart.isInCart(product.id);
        final qty    = cart.qtyInCart(product.id);
        final item   = cart.cartItem(product.id);

        if (!inCart) {
          return GestureDetector(
            onTap: () => cart.addToCart(product.id),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppConstants.primary, AppConstants.primaryLight]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
            ),
          );
        }

        return Row(children: [
          _qBtn(Icons.remove_rounded, () async {
            if (qty <= 1) await cart.removeItem(item!.id);
            else await cart.updateQty(item!.id, qty - 1);
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('$qty', style: const TextStyle(fontSize: 13,
                fontWeight: FontWeight.w700, color: AppConstants.primary, fontFamily: 'Poppins')),
          ),
          _qBtn(Icons.add_rounded, () => cart.updateQty(item!.id, qty + 1)),
        ]);
      },
    );
  }

  Widget _qBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 26, height: 26,
      decoration: BoxDecoration(
        color: AppConstants.primaryPale,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppConstants.primaryLight.withOpacity(0.3)),
      ),
      child: Icon(icon, size: 14, color: AppConstants.primary),
    ),
  );
}

// ── Horizontal featured card ───────────────────────────────────────────────────
class FeaturedProductCard extends StatelessWidget {
  final ProductModel product;
  const FeaturedProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product))),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppConstants.cardShadow,
              blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            GrocifyImage(url: product.imageUrl, height: 120, width: 180,
                fit: BoxFit.cover,
                radius: const BorderRadius.vertical(top: Radius.circular(16))),
            if (product.hasDiscount)
              Positioned(top: 8, left: 8, child: DiscountBadge(percent: product.discountPercent)),
            Positioned(top: 6, right: 6, child: _FavButton(productId: product.id)),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins', color: AppConstants.textDark)),
              Text(product.unit, style: const TextStyle(fontSize: 11,
                  color: AppConstants.textGrey, fontFamily: 'Poppins')),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Rs ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppConstants.primary, fontFamily: 'Poppins')),
                _AddToCartBtn(product: product),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
