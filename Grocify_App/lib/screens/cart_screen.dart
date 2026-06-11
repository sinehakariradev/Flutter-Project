// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<CartProvider>().fetchCart());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => cart.items.isNotEmpty
                ? TextButton.icon(
                    onPressed: () => _confirmClear(context, cart),
                    icon: const Icon(Icons.delete_outline_rounded, color: AppConstants.accent, size: 18),
                    label: const Text('Clear', style: TextStyle(color: AppConstants.accent,
                        fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.loading) return const Center(
              child: CircularProgressIndicator(color: AppConstants.primary));

          if (cart.items.isEmpty) return EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Cart is Empty',
            subtitle: 'Add some delicious groceries to your cart.',
            buttonLabel: 'Shop Now',
            onButton: () => Navigator.pop(context),
          );

          return Column(children: [
            // Items list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                itemCount: cart.items.length,
                itemBuilder: (_, i) => _CartItemTile(
                  item: cart.items[i], cart: cart),
              ),
            ),

            // Order summary
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConstants.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppConstants.cardShadow,
                    blurRadius: 12, offset: const Offset(0, -4))],
              ),
              child: Column(children: [
                _summaryRow('Subtotal', 'Rs ${cart.total.toStringAsFixed(0)}'),
                const SizedBox(height: 6),
                _summaryRow('Delivery',
                    cart.total >= 500 ? 'FREE' : 'Rs 50',
                    valueColor: cart.total >= 500 ? AppConstants.primary : null),
                if (cart.total < 500) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryPale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Add Rs ${(500 - cart.total).toStringAsFixed(0)} more for FREE delivery!',
                      style: const TextStyle(color: AppConstants.primary, fontSize: 12,
                          fontFamily: 'Poppins', fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                Divider(height: 20, color: AppConstants.divider),
                _summaryRow(
                  'Total',
                  'Rs ${(cart.total + (cart.total >= 500 ? 0 : 50)).toStringAsFixed(0)}',
                  bold: true, valueColor: AppConstants.primary,
                ),
                const SizedBox(height: 14),
                GrocifyButton(
                  label: 'Proceed to Checkout',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool bold = false, Color? valueColor}) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(
            fontSize: bold ? 16 : 14, color: AppConstants.textGrey,
            fontFamily: 'Poppins', fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        Text(value, style: TextStyle(
            fontSize: bold ? 18 : 14, fontFamily: 'Poppins',
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? AppConstants.textDark)),
      ]);

  Future<void> _confirmClear(BuildContext context, CartProvider cart) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Cart?', style: TextStyle(fontFamily: 'Poppins',
            fontWeight: FontWeight.w700)),
        content: const Text('Remove all items from your cart?',
            style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: AppConstants.textGrey, fontFamily: 'Poppins'))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear', style: TextStyle(color: AppConstants.accent, fontFamily: 'Poppins', fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true && mounted) await cart.clearCart();
  }
}

class _CartItemTile extends StatelessWidget {
  final dynamic item;
  final CartProvider cart;
  const _CartItemTile({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('cart_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppConstants.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppConstants.accent, size: 28),
      ),
      onDismissed: (_) => cart.removeItem(item.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppConstants.cardShadow, blurRadius: 8)],
        ),
        child: Row(children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: item.imageUrl != null
                ? Image.network(item.imageUrl, width: 72, height: 72, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 72, height: 72, color: AppConstants.primaryPale,
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: AppConstants.textLight)))
                : Container(width: 72, height: 72, color: AppConstants.primaryPale,
                    child: const Icon(Icons.image_not_supported_outlined, color: AppConstants.textLight)),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins', color: AppConstants.textDark)),
              const SizedBox(height: 2),
              Text(item.unit, style: const TextStyle(fontSize: 12,
                  color: AppConstants.textGrey, fontFamily: 'Poppins')),
              const SizedBox(height: 6),
              Text('Rs ${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 13, color: AppConstants.primary,
                      fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
            ]),
          ),
          // Quantity & subtotal
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Rs ${item.subtotal.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                    color: AppConstants.textDark, fontFamily: 'Poppins')),
            const SizedBox(height: 8),
            Row(children: [
              _qBtn(Icons.remove_rounded, () async {
                if (item.quantity <= 1) await cart.removeItem(item.id);
                else await cart.updateQty(item.id, item.quantity - 1);
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${item.quantity}', style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700,
                    color: AppConstants.textDark, fontFamily: 'Poppins')),
              ),
              _qBtn(Icons.add_rounded, () => cart.updateQty(item.id, item.quantity + 1)),
            ]),
          ]),
        ]),
      ),
    );
  }

  Widget _qBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: AppConstants.primaryPale,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppConstants.primaryLight.withOpacity(0.3)),
      ),
      child: Icon(icon, size: 14, color: AppConstants.primary),
    ),
  );
}
