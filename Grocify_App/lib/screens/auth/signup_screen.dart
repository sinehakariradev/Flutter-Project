// lib/screens/auth/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favourite_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import '../main_nav_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _cPassCtrl  = TextEditingController();
  bool _obscure = true, _obscure2 = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.register(
        _nameCtrl.text.trim(), _emailCtrl.text.trim(),
        _passCtrl.text, _phoneCtrl.text.trim());
    if (!mounted) return;
    if (ok) {
      await context.read<ProductProvider>().fetchAll();
      await context.read<CartProvider>().fetchCart();
      await context.read<FavouriteProvider>().fetchFavourites();
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const MainNavScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.center,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Create Account', style: TextStyle(fontSize: 22,
                      fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Poppins')),
                  Text('Fill in details to get started', style: TextStyle(
                      fontSize: 13, color: Colors.white70, fontFamily: 'Poppins')),
                ]),
              ]),
            ),
            // Form
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppConstants.bgLight,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(children: [
                      const SizedBox(height: 8),
                      _field(_nameCtrl, 'Full Name', Icons.person_outline, validator: (v) =>
                          v == null || v.isEmpty ? 'Enter your name' : null),
                      const SizedBox(height: 14),
                      _field(_emailCtrl, 'Email Address', Icons.email_outlined,
                          type: TextInputType.emailAddress,
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email' : null),
                      const SizedBox(height: 14),
                      _field(_phoneCtrl, 'Phone Number (optional)', Icons.phone_outlined,
                          type: TextInputType.phone),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl, obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppConstants.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined, color: AppConstants.textGrey),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _cPassCtrl, obscureText: _obscure2,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppConstants.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure2 ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined, color: AppConstants.textGrey),
                            onPressed: () => setState(() => _obscure2 = !_obscure2),
                          ),
                        ),
                        validator: (v) => v != _passCtrl.text ? 'Passwords do not match' : null,
                      ),
                      const SizedBox(height: 20),
                      Consumer<AuthProvider>(
                        builder: (_, auth, __) => Column(children: [
                          if (auth.error != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppConstants.accent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(auth.error!, style: const TextStyle(
                                  color: AppConstants.accent, fontFamily: 'Poppins', fontSize: 13)),
                            ),
                          GrocifyButton(label: 'Create Account',
                              loading: auth.loading, onPressed: _register),
                        ]),
                      ),
                      const SizedBox(height: 20),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('Already have an account? ', style: TextStyle(
                            color: AppConstants.textGrey, fontFamily: 'Poppins')),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text('Sign In', style: TextStyle(
                              color: AppConstants.primary, fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? type, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl, keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppConstants.primary),
      ),
      validator: validator,
    );
  }
}
