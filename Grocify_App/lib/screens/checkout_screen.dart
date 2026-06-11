// lib/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _addrCtrl   = TextEditingController();
  String _payment   = 'cod';
  bool   _placing   = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user?.address != null) _addrCtrl.text = user!.address!;
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _placing = true);
    try {
      final res = await ApiService.post('/orders', {
        'delivery_address': _addrCtrl.text.trim(),
        'payment_method':   _payment,
      }, auth: true);

      if (!mounted) return;
      if (res['success'] == true) {
        context.read<CartProvider>().clear();
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => _OrderSuccessScreen(
                orderId: res['order']['id'],
                total:   res['order']['final_amount'].toString())));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['message'] ?? 'Order failed'),
          backgroundColor: AppConstants.accent,
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: AppConstants.accent));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final deliveryCharge = cart.total >= 500 ? 0.0 : 50.0;
    final finalTotal     = cart.total + deliveryCharge;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Order summary card
            _sectionCard('Order Summary', [
              ...cart.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text('${item.name} x${item.quantity}',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                          color: AppConstants.textDark))),
                  Text('Rs ${item.subtotal.toStringAsFixed(0)}',
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                          fontWeight: FontWeight.w600, color: AppConstants.textDark)),
                ]),
              )),
              Divider(height: 16, color: AppConstants.divider),
              _row('Subtotal',  'Rs ${cart.total.toStringAsFixed(0)}'),
              _row('Delivery',  deliveryCharge == 0 ? 'FREE' : 'Rs 50',
                  valueColor: deliveryCharge == 0 ? AppConstants.primary : null),
              _row('Total',     'Rs ${finalTotal.toStringAsFixed(0)}',
                  bold: true, valueColor: AppConstants.primary),
            ]),
            const SizedBox(height: 16),

            // Delivery address
            _sectionCard('Delivery Address', [
              TextFormField(
                controller: _addrCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter your full delivery address',
                  prefixIcon: Icon(Icons.location_on_outlined, color: AppConstants.primary),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Address is required' : null,
              ),
            ]),
            const SizedBox(height: 16),

            // Payment method
            _sectionCard('Payment Method', [
              _paymentOption('cod',    Icons.money_rounded, 'Cash on Delivery',
                  'Pay when your order arrives'),
              _paymentOption('card',   Icons.credit_card_rounded, 'Credit / Debit Card',
                  'Secure card payment'),
              _paymentOption('wallet', Icons.account_balance_wallet_rounded, 'Digital Wallet',
                  'Pay via mobile wallet'),
            ]),
            const SizedBox(height: 24),

            GrocifyButton(
              label: 'Place Order — Rs ${finalTotal.toStringAsFixed(0)}',
              loading: _placing,
              onPressed: _placeOrder,
              icon: Icons.check_circle_outline_rounded,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppConstants.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: AppConstants.cardShadow, blurRadius: 8)],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
          fontFamily: 'Poppins', color: AppConstants.textDark)),
      const SizedBox(height: 12),
      ...children,
    ]),
  );

  Widget _row(String label, String value, {bool bold = false, Color? valueColor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(fontFamily: 'Poppins', fontSize: bold ? 15 : 13,
              color: AppConstants.textGrey, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          Text(value, style: TextStyle(fontFamily: 'Poppins', fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? AppConstants.textDark)),
        ]),
      );

  Widget _paymentOption(String value, IconData icon, String title, String sub) =>
      GestureDetector(
        onTap: () => setState(() => _payment = value),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _payment == value ? AppConstants.primaryPale : AppConstants.bgLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _payment == value ? AppConstants.primary : AppConstants.divider,
              width: _payment == value ? 1.5 : 1,
            ),
          ),
          child: Row(children: [
            Icon(icon, color: _payment == value ? AppConstants.primary : AppConstants.textGrey, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: _payment == value ? AppConstants.primary : AppConstants.textDark,
                  fontFamily: 'Poppins')),
              Text(sub, style: const TextStyle(fontSize: 11, color: AppConstants.textGrey, fontFamily: 'Poppins')),
            ])),
            if (_payment == value)
              const Icon(Icons.check_circle_rounded, color: AppConstants.primary, size: 20),
          ]),
        ),
      );
}

// ── Order Success Screen ───────────────────────────────────────────────────────
class _OrderSuccessScreen extends StatelessWidget {
  final int orderId;
  final String total;
  const _OrderSuccessScreen({required this.orderId, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFFE8F5E9)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 64),
                ),
                const SizedBox(height: 24),
                const Text('Order Placed! 🎉', style: TextStyle(fontSize: 28,
                    fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Poppins')),
                const SizedBox(height: 8),
                Text('Order #$orderId', style: TextStyle(
                    color: Colors.white.withOpacity(0.8), fontSize: 16, fontFamily: 'Poppins')),
                const SizedBox(height: 4),
                Text('Total: Rs $total', style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Your order has been placed successfully!\nWe will deliver it to you soon. 🚚',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontFamily: 'Poppins',
                        fontSize: 14, height: 1.5),
                  ),
                ),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/', (_) => false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('Continue Shopping', style: TextStyle(
                        color: AppConstants.primary, fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins', fontSize: 16)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
