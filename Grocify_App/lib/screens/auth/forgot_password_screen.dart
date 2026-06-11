// lib/screens/auth/forgot_password_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _tokenCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  int _step = 1; // 1=email, 2=reset
  bool _obscure = true;
  String? _message;
  bool    _success = false;

  Future<void> _sendToken() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final res  = await auth.forgotPassword(_emailCtrl.text.trim());
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() { _step = 2; _message = res['message']; });
    } else {
      setState(() => _message = res['message']);
    }
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final res  = await auth.resetPassword(_tokenCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    setState(() {
      _message  = res['message'];
      _success  = res['success'] == true;
    });
    if (_success) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) Navigator.pop(context);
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(width: 38, height: 38,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18)),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Forgot Password', style: TextStyle(fontSize: 22,
                      fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Poppins')),
                  Text(_step == 1 ? 'Enter your email to reset' : 'Enter the reset token',
                      style: const TextStyle(fontSize: 13, color: Colors.white70, fontFamily: 'Poppins')),
                ]),
              ]),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppConstants.bgLight,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(key: _formKey, child: Column(children: [
                    const SizedBox(height: 16),
                    // Step indicator
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _stepDot(1), const SizedBox(width: 8),
                      Container(width: 40, height: 2,
                          color: _step >= 2 ? AppConstants.primary : AppConstants.divider),
                      const SizedBox(width: 8),
                      _stepDot(2),
                    ]),
                    const SizedBox(height: 28),

                    if (_step == 1) ...[
                      const Icon(Icons.lock_reset_rounded, size: 64, color: AppConstants.primary),
                      const SizedBox(height: 16),
                      const Text('Reset Your Password', style: TextStyle(fontSize: 20,
                          fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: AppConstants.textDark)),
                      const SizedBox(height: 8),
                      const Text("Enter your email and we'll send you a reset token.",
                          textAlign: TextAlign.center, style: TextStyle(
                              color: AppConstants.textGrey, fontFamily: 'Poppins', fontSize: 14)),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined, color: AppConstants.primary)),
                        validator: (v) => v == null || !v.contains('@') ? 'Enter valid email' : null,
                      ),
                    ] else ...[
                      const Icon(Icons.vpn_key_rounded, size: 64, color: AppConstants.primary),
                      const SizedBox(height: 16),
                      const Text('Enter Reset Token', style: TextStyle(fontSize: 20,
                          fontWeight: FontWeight.w700, fontFamily: 'Poppins', color: AppConstants.textDark)),
                      const SizedBox(height: 8),
                      Text('Check your email (${_emailCtrl.text}) for the token.',
                          textAlign: TextAlign.center, style: const TextStyle(
                              color: AppConstants.textGrey, fontFamily: 'Poppins', fontSize: 14)),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _tokenCtrl,
                        decoration: const InputDecoration(labelText: 'Reset Token',
                            prefixIcon: Icon(Icons.token_outlined, color: AppConstants.primary)),
                        validator: (v) => v == null || v.isEmpty ? 'Enter reset token' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl, obscureText: _obscure,
                        decoration: InputDecoration(labelText: 'New Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppConstants.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined, color: AppConstants.textGrey),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
                      ),
                    ],

                    if (_message != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_success ? AppConstants.primaryPale : AppConstants.accent.withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [
                          Icon(_success ? Icons.check_circle_outline : Icons.error_outline,
                              color: _success ? AppConstants.primary : AppConstants.accent, size: 18),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_message!, style: TextStyle(
                              color: _success ? AppConstants.primary : AppConstants.accent,
                              fontFamily: 'Poppins', fontSize: 13))),
                        ]),
                      ),
                    ],

                    const SizedBox(height: 24),
                    Consumer<AuthProvider>(
                      builder: (_, auth, __) => GrocifyButton(
                        label: _step == 1 ? 'Send Reset Token' : 'Reset Password',
                        loading: auth.loading,
                        onPressed: _step == 1 ? _sendToken : _resetPassword,
                      ),
                    ),
                  ])),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stepDot(int step) => Container(
    width: 32, height: 32,
    decoration: BoxDecoration(
      color: _step >= step ? AppConstants.primary : AppConstants.divider,
      shape: BoxShape.circle,
    ),
    child: Center(child: Text('$step', style: TextStyle(
        color: _step >= step ? Colors.white : AppConstants.textGrey,
        fontWeight: FontWeight.w700, fontFamily: 'Poppins'))),
  );
}
