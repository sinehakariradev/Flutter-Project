// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  List<ProductModel> _results = [];
  bool _searching = false;

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) { setState(() => _results = []); return; }
    setState(() => _searching = true);
    final res = await context.read<ProductProvider>().searchProducts(q.trim());
    if (mounted) setState(() { _results = res; _searching = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.bgLight,
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: _search,
          decoration: InputDecoration(
            hintText: 'Search fruits, vegetables...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            hintStyle: const TextStyle(color: AppConstants.textLight, fontFamily: 'Poppins'),
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppConstants.textGrey),
                    onPressed: () { _ctrl.clear(); _search(''); })
                : null,
          ),
        ),
      ),
      body: _searching
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primary))
          : _results.isEmpty && _ctrl.text.isEmpty
              ? _EmptySearch()
              : _results.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.search_off_rounded, size: 64, color: AppConstants.textLight),
                      const SizedBox(height: 12),
                      Text('No results for "${_ctrl.text}"',
                          style: const TextStyle(color: AppConstants.textGrey, fontFamily: 'Poppins', fontSize: 16)),
                    ]))
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Text('${_results.length} result${_results.length == 1 ? '' : 's'} found',
                            style: const TextStyle(color: AppConstants.textGrey, fontFamily: 'Poppins', fontSize: 13)),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, childAspectRatio: 0.72,
                              crossAxisSpacing: 12, mainAxisSpacing: 12),
                          itemCount: _results.length,
                          itemBuilder: (_, i) => ProductCard(product: _results[i]),
                        ),
                      ),
                    ]),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final List<String> _suggestions = ['Fruits', 'Milk', 'Bread', 'Chicken', 'Yogurt', 'Snacks'];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Popular Searches', style: TextStyle(fontSize: 16,
          fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: AppConstants.textDark)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: _suggestions.map((s) => GestureDetector(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppConstants.primaryPale,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppConstants.primaryLight.withOpacity(0.3)),
          ),
          child: Text(s, style: const TextStyle(color: AppConstants.primary,
              fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 13)),
        ),
      )).toList()),
    ]),
  );
}
