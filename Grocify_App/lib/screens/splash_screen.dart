// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import 'auth/login_screen.dart';
import 'main_nav_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _fade;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.6, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    await auth.loadSession();

    if (auth.isLoggedIn) {
      await context.read<ProductProvider>().fetchAll();
      await context.read<CartProvider>().fetchCart();
    }

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    Navigator.pushReplacement(context, PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => auth.isLoggedIn
          ? const MainNavScreen() : const LoginScreen(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C), Color(0xFF43A047)],
          ),
        ),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Spacer(flex: 2),
            FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(children: [
                  // Logo
                  Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: const Center(
                      child: Text('🛒', style: TextStyle(fontSize: 52)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Grocify', style: TextStyle(
                      fontSize: 42, fontWeight: FontWeight.w800,
                      color: Colors.white, fontFamily: 'Poppins',
                      letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Text('Fresh. Fast. Delivered.', style: TextStyle(
                      fontSize: 16, color: Colors.white.withOpacity(0.85),
                      fontFamily: 'Poppins', letterSpacing: 0.5)),
                ]),
              ),
            ),
            const Spacer(flex: 2),
            FadeTransition(
              opacity: _fade,
              child: Column(children: [
                const SizedBox(
                  width: 36, height: 36,
                  child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
                ),
                const SizedBox(height: 16),
                Text('Loading your groceries...', style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13, fontFamily: 'Poppins')),
              ]),
            ),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}
