// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favourite_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';
import '../main_nav_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      await context.read<ProductProvider>().fetchAll();
      await context.read<CartProvider>().fetchCart();
      await context.read<FavouriteProvider>().fetchFavourites();
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const MainNavScreen()));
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(children: [
                const Text('🛒', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 8),
                const Text('Welcome Back!', style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w800,
                    color: Colors.white, fontFamily: 'Poppins')),
                const SizedBox(height: 4),
                Text('Sign in to continue shopping', style: TextStyle(
                    fontSize: 14, color: Colors.white.withOpacity(0.8), fontFamily: 'Poppins')),
              ]),
            ),
            // Form card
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
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const SizedBox(height: 8),
                      const Text('Sign In', style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins', color: AppConstants.textDark)),
                      const SizedBox(height: 24),

                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined, color: AppConstants.primary),
                        ),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppConstants.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined, color: AppConstants.textGrey),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 6
                            ? 'Minimum 6 characters' : null,
                      ),
                      const SizedBox(height: 8),

                      // Forgot password
                      Align(alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                          child: const Text('Forgot Password?',
                              style: TextStyle(color: AppConstants.primary, fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Error
                      Consumer<AuthProvider>(
                        builder: (_, auth, __) => auth.error != null
                            ? Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: AppConstants.accent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppConstants.accent.withOpacity(0.3)),
                                ),
                                child: Row(children: [
                                  const Icon(Icons.error_outline, color: AppConstants.accent, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(auth.error!,
                                      style: const TextStyle(color: AppConstants.accent,
                                          fontSize: 13, fontFamily: 'Poppins'))),
                                ]),
                              )
                            : const SizedBox.shrink(),
                      ),

                      // Login button
                      Consumer<AuthProvider>(
                        builder: (_, auth, __) => GrocifyButton(
                          label: 'Sign In', loading: auth.loading, onPressed: _login,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Sign up link
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text("Don't have an account? ", style: TextStyle(
                            color: AppConstants.textGrey, fontFamily: 'Poppins')),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const SignUpScreen())),
                          child: const Text('Sign Up', style: TextStyle(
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
}
