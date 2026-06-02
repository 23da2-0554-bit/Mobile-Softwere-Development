import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final wl = context.watch<WishlistProvider>();
    final products = context.watch<ProductProvider>().all;
    final wishlistItems = products.where((p) => wl.has(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('MY WISHLIST')),
      body: wishlistItems.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.favorite_border, size: 64, color: AppColors.ivoryDark),
              const SizedBox(height: 16),
              const Text('Your wishlist is empty',
                  style: TextStyle(fontSize: 16, color: AppColors.textMid)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/products'),
                child: const Text('DISCOVER PIECES'))
            ]))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12,
                mainAxisSpacing: 12, childAspectRatio: 0.7),
              itemCount: wishlistItems.length,
              itemBuilder: (_, i) {
                final p = wishlistItems[i];
                return ProductCard(
                  product: p,
                  onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: p),
                  onCart: () {
                    context.read<CartProvider>().add(p, p.sizes.first);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('${p.name} added!'), duration: const Duration(seconds: 1)));
                  },
                  wishlisted: true,
                  onWishlist: () => wl.toggle(p));
              }),
      bottomNavigationBar: const AppBottomNav(current: 2),
    );
  }
}
