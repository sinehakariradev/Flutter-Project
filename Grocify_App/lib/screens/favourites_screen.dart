// lib/screens/favourites_screen.dart
import 'package:flutter/material.dart';
import 'package:grocify/providers/product_provider.dart';
import 'package:provider/provider.dart';
import '../providers/favourite_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<FavouriteProvider>().fetchFavourites());
  }

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavouriteProvider>();
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        title: const Text('My Favourites'),
        actions: [
          if (fav.favourites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppConstants.primaryPale,
                  borderRadius: BorderRadius.circular(20)),
                child: Text('${fav.favourites.length} items',
                    style: const TextStyle(color: AppConstants.primary,
                        fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
              )),
            ),
        ],
      ),
      body: fav.loading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primary))
          : fav.favourites.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_outline_rounded,
                  title: 'No Favourites Yet',
                  subtitle: 'Tap the heart icon on any product to save it here.',
                  buttonLabel: 'Explore Products',
                  onButton: () => Navigator.pop(context),
                )
              : RefreshIndicator(
                  color: AppConstants.primary,
                  onRefresh: () => fav.fetchFavourites(),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, childAspectRatio: 0.72,
                        crossAxisSpacing: 12, mainAxisSpacing: 12),
                    itemCount: fav.favourites.length,
                    itemBuilder: (_, i) => ProductCard(product: fav.favourites[i]),
                  ),
                ),
    );
  }
}
