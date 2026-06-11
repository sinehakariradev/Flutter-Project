// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favourite_provider.dart';
import '../providers/product_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      body: CustomScrollView(slivers: [
        // Header
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 28),
            child: Column(children: [
              // Avatar
              CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white.withOpacity(0.2),
                backgroundImage: user?.avatarUrl != null
                    ? NetworkImage(user!.avatarUrl!) : null,
                child: user?.avatarUrl == null
                    ? Text(
                        user?.name.isNotEmpty == true
                            ? user!.name[0].toUpperCase() : 'G',
                        style: const TextStyle(fontSize: 36, color: Colors.white,
                            fontWeight: FontWeight.w700, fontFamily: 'Poppins'))
                    : null,
              ),
              const SizedBox(height: 12),
              Text(user?.name ?? 'Guest', style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800,
                  color: Colors.white, fontFamily: 'Poppins')),
              const SizedBox(height: 2),
              Text(user?.email ?? '', style: TextStyle(
                  color: Colors.white.withOpacity(0.75), fontSize: 13, fontFamily: 'Poppins')),
              if (user?.phone != null) ...[
                const SizedBox(height: 2),
                Text(user!.phone!, style: TextStyle(
                    color: Colors.white.withOpacity(0.65), fontSize: 12, fontFamily: 'Poppins')),
              ],
              const SizedBox(height: 16),
              // Edit profile button
              GestureDetector(
                onTap: () => _editProfile(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: const Text('Edit Profile', style: TextStyle(
                      color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              const SizedBox(height: 4),
              // My Orders
              _section('My Orders', [
                _tile(Icons.receipt_long_outlined, 'Order History', 'View all your orders',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen()))),
              ]),
              const SizedBox(height: 12),

              // Account
              _section('Account', [
                _tile(Icons.lock_outline_rounded, 'Change Password', 'Update your password',
                    onTap: () => _changePasswordDialog(context)),
                _tile(Icons.location_on_outlined, 'Saved Addresses', 'Manage delivery addresses',
                    onTap: () => _editProfile(context)),
              ]),
              const SizedBox(height: 12),

              // App
              _section('App', [
                _tile(Icons.notifications_outlined, 'Notifications', 'Manage alerts'),
                _tile(Icons.help_outline_rounded, 'Help & Support', 'FAQs and contact'),
                _tile(Icons.info_outline_rounded, 'About Grocify', 'Version 1.0.0'),
              ]),
              const SizedBox(height: 16),

              // Logout
              GestureDetector(
                onTap: () => _confirmLogout(context),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppConstants.accent.withOpacity(0.2)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.logout_rounded, color: AppConstants.accent, size: 20),
                    const SizedBox(width: 8),
                    const Text('Sign Out', style: TextStyle(
                        color: AppConstants.accent, fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins', fontSize: 15)),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _section(String title, List<Widget> tiles) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: const TextStyle(fontSize: 13, color: AppConstants.textGrey,
            fontFamily: 'Poppins', fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),
      Container(
        decoration: BoxDecoration(
          color: AppConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppConstants.cardShadow, blurRadius: 8)],
        ),
        child: Column(children: tiles),
      ),
    ],
  );

  Widget _tile(IconData icon, String title, String subtitle, {VoidCallback? onTap}) =>
      ListTile(
        onTap: onTap,
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: AppConstants.primaryPale, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppConstants.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 14, fontWeight: FontWeight.w600, color: AppConstants.textDark)),
        subtitle: Text(subtitle, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 12, color: AppConstants.textGrey)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppConstants.textLight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  void _editProfile(BuildContext context) {
    final auth      = context.read<AuthProvider>();
    final nameCtrl  = TextEditingController(text: auth.user?.name);
    final phoneCtrl = TextEditingController(text: auth.user?.phone);
    final addrCtrl  = TextEditingController(text: auth.user?.address);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppConstants.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
              fontFamily: 'Poppins', color: AppConstants.textDark)),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline, color: AppConstants.primary))),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined, color: AppConstants.primary))),
          const SizedBox(height: 12),
          TextField(controller: addrCtrl, maxLines: 2,
              decoration: const InputDecoration(labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined, color: AppConstants.primary))),
          const SizedBox(height: 20),
          GrocifyButton(
            label: 'Save Changes',
            onPressed: () async {
              await auth.updateProfile({
                'name': nameCtrl.text, 'phone': phoneCtrl.text, 'address': addrCtrl.text,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ]),
      ),
    );
  }

  void _changePasswordDialog(BuildContext context) {
    final currCtrl = TextEditingController();
    final newCtrl  = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Change Password', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: currCtrl, obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password',
                  prefixIcon: Icon(Icons.lock_outline, color: AppConstants.primary))),
          const SizedBox(height: 12),
          TextField(controller: newCtrl, obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_outline, color: AppConstants.primary))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppConstants.textGrey, fontFamily: 'Poppins'))),
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final res  = await auth.changePassword(currCtrl.text, newCtrl.text);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(res['message'] ?? ''),
                  backgroundColor: res['success'] == true ? AppConstants.primary : AppConstants.accent,
                ));
              }
            },
            child: const Text('Update', style: TextStyle(color: AppConstants.primary,
                fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out?', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppConstants.textGrey, fontFamily: 'Poppins'))),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final auth = context.read<AuthProvider>();
              final cart = context.read<CartProvider>();
              final fav  = context.read<FavouriteProvider>();
              await auth.logout();
              cart.clear();
              fav.clear();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: AppConstants.accent,
                fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Orders Screen ─────────────────────────────────────────────────────────────
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/orders', auth: true);
      if (mounted && res['success'] == true) setState(() => _orders = res['orders']);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order History')),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppConstants.primary))
        : _orders.isEmpty
            ? const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No Orders Yet',
                subtitle: 'Your order history will appear here.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _orders.length,
                itemBuilder: (_, i) {
                  final o = _orders[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppConstants.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: AppConstants.cardShadow, blurRadius: 8)],
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('Order #${o['id']}', style: const TextStyle(
                            fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                            fontSize: 15, color: AppConstants.textDark)),
                        _StatusBadge(status: o['status']),
                      ]),
                      const SizedBox(height: 4),
                      Text('Rs ${o['final_amount']}', style: const TextStyle(
                          fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700,
                          color: AppConstants.primary)),
                      const SizedBox(height: 4),
                      Text(o['delivery_address'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                              color: AppConstants.textGrey)),
                    ]),
                  );
                },
              ),
  );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  Color get _color {
    switch (status) {
      case 'placed':     return AppConstants.accentYellow;
      case 'confirmed':  return AppConstants.primaryLight;
      case 'packed':     return Colors.blue;
      case 'shipped':    return Colors.indigo;
      case 'delivered':  return AppConstants.primary;
      case 'cancelled':  return AppConstants.accent;
      default:           return AppConstants.textGrey;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: _color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _color.withOpacity(0.3)),
    ),
    child: Text(status[0].toUpperCase() + status.substring(1),
        style: TextStyle(color: _color, fontSize: 11,
            fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
  );
}
