import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../models/models.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _PLState();
}

class _PLState extends State<ProductListScreen> {
  String _sort = 'All';

  List<ProductModel> _apply(List<ProductModel> src) {
    switch (_sort) {
      case 'Popular':
        return [...src]..sort((a, b) => b.reviews.compareTo(a.reviews));
      case 'Top Rated':
        return [...src]..sort((a, b) => b.rating.compareTo(a.rating));
      case 'Price ↑':
        return [...src]..sort((a, b) => a.price.compareTo(b.price));
      case 'Price ↓':
        return [...src]..sort((a, b) => b.price.compareTo(a.price));
      case 'New':
        return src.reversed.toList();
      default:
        return src;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final cat = args?['category'] as String?;
    final raw = context.watch<ProductProvider>().byCategory(cat ?? 'All');
    final items = _apply(raw);

    const sorts = ['All', 'New', 'Popular', 'Top Rated', 'Price ↑', 'Price ↓'];

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text(cat?.toUpperCase() ?? 'ALL PIECES'),
        actions: [
          // Item count
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${items.length} pieces',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.tealPale,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Column(children: [
        // ── Sort chips ──────────────────────────────────────
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 34,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sorts.length,
              itemBuilder: (_, i) {
                final s = sorts[i];
                final sel = _sort == s;
                return GestureDetector(
                  onTap: () => setState(() => _sort = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.tealMid : AppColors.ivory,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: sel ? AppColors.tealMid : AppColors.ivoryDark,
                          width: sel ? 0 : 1),
                    ),
                    child: Text(s,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel
                                ? AppColors.tealPale
                                : AppColors.textMid)),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 1),
        // ── Product Grid ────────────────────────────────────
        Expanded(
          child: items.isEmpty
              ? _empty(cat)
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return ProductCard(
                      product: p,
                      onTap: () => Navigator.pushNamed(
                          context, '/product-detail',
                          arguments: p),
                      onCart: () {
                        context
                            .read<CartProvider>()
                            .add(p, p.sizes.first);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('${p.name} added!'),
                            duration: const Duration(seconds: 1)));
                      },
                      wishlisted:
                          context.watch<WishlistProvider>().has(p.id),
                      onWishlist: () =>
                          context.read<WishlistProvider>().toggle(p),
                    );
                  },
                ),
        ),
      ]),
      bottomNavigationBar: const AppBottomNav(current: 1),
    );
  }

  Widget _empty(String? cat) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checkroom_outlined,
                size: 64, color: AppColors.tealBright.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(
              cat != null ? 'No $cat pieces yet' : 'No pieces found',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMid),
            ),
            const SizedBox(height: 8),
            const Text('Check back soon for new arrivals',
                style: TextStyle(fontSize: 13, color: AppColors.textLight)),
          ],
        ),
      );
}
