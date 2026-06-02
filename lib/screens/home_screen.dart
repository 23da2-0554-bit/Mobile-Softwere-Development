import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeState();
}
class _HomeState extends State<HomeScreen> {
  String _cat = 'All';
  final _cats = ['All', 'Gowns', 'Abayas', 'Shararas', 'Tops', 'Accessories', 'Footwear'];
  final _search = TextEditingController();
  @override void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final prodProv = context.watch<ProductProvider>();
    final products = prodProv.byCategory(_cat).where((p) {
      final query = _search.text.toLowerCase();
      return p.name.toLowerCase().contains(query) || 
             p.category.toLowerCase().contains(query) ||
             p.description.toLowerCase().contains(query);
    }).toList();
    final featured = prodProv.featured;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AsfaLogo(),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppColors.tealPale),
            onPressed: () => Navigator.pushNamed(context, '/notifications')),
          Stack(children: [
            IconButton(
              icon: const Icon(Icons.shopping_bag_outlined, color: AppColors.tealPale),
              onPressed: () => Navigator.pushNamed(context, '/cart')),
            if (cart.count > 0)
              Positioned(right: 6, top: 6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: AppColors.rcNormal, shape: BoxShape.circle),
                  child: Text('${cart.count}', style: const TextStyle(
                    fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white)))),
          ]),
        ],
      ),
      body: SingleChildScrollView(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(controller: _search,
            onChanged: (v) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search luxury pieces...',
              hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: AppColors.textMid),
              suffixIcon: Container(
                margin: const EdgeInsets.all(7), padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.tealMid,
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.tune, color: AppColors.tealPale, size: 15)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12)))),
        // Hero Banner
        _hero(context),
        // Collections chips
        SectionTitle(title: 'COLLECTIONS', action: 'See All',
            onAction: () => Navigator.pushNamed(context, '/categories')),
        SizedBox(height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _cats.length,
            itemBuilder: (_, i) {
              final c = _cats[i]; final sel = _cat == c;
              return GestureDetector(
                onTap: () => setState(() => _cat = c),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.tealMid : AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: sel ? AppColors.tealMid : AppColors.ivoryDark)),
                  child: Text(c, style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: sel ? AppColors.tealPale : AppColors.textMid))));
            })),
        const SizedBox(height: 4),
        // Featured horizontal scroll
        SectionTitle(title: 'FEATURED', action: 'View All',
            onAction: () => Navigator.pushNamed(context, '/products')),
        SizedBox(height: 228,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: featured.length,
            itemBuilder: (_, i) {
              final p = featured[i];
              return SizedBox(width: 152,
                child: Padding(padding: const EdgeInsets.only(right: 12),
                  child: ProductCard(
                    product: p,
                    onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: p),
                    onCart: () {
                      context.read<CartProvider>().add(p, p.sizes.first);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${p.name} added!'),
                            duration: const Duration(seconds: 1)));
                    },
                    wishlisted: context.watch<WishlistProvider>().has(p.id),
                    onWishlist: () => context.read<WishlistProvider>().toggle(p))));
            })),
        // Search results / New Arrivals grid
        SectionTitle(
            title: _search.text.isEmpty
                ? (_cat == 'All' ? 'NEW ARRIVALS' : _cat.toUpperCase())
                : 'SEARCH RESULTS',
            action: 'See All',
            onAction: () => Navigator.pushNamed(
                  context,
                  '/products',
                  arguments: _cat == 'All' ? null : {'category': _cat},
                )),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 12,
            mainAxisSpacing: 12, childAspectRatio: 0.7),
          itemCount: products.length > 6 ? 6 : products.length,
          itemBuilder: (_, i) {
            final p = products[i];
            return ProductCard(
              product: p,
              onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: p),
              onCart: () => context.read<CartProvider>().add(p, p.sizes.first),
              wishlisted: context.watch<WishlistProvider>().has(p.id),
              onWishlist: () => context.read<WishlistProvider>().toggle(p));
          }),
        const SizedBox(height: 24),
      ])),
      bottomNavigationBar: const AppBottomNav(current: 0),
    );
  }

  Widget _hero(BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    height: 170,
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20), color: AppColors.tealMid),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(children: [
        Container(color: AppColors.tealMid),
        Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [
          AppColors.tealDeep.withValues(alpha: 0.96),
          AppColors.tealDeep.withValues(alpha: 0.12)]))),
        Positioned.fill(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.rcDark, borderRadius: BorderRadius.circular(4)),
                child: const Text('NEW SEASON ✦', style: TextStyle(
                    fontSize: 8, fontWeight: FontWeight.w900,
                    color: Colors.white, letterSpacing: 1.5))),
              const SizedBox(height: 6),
              const Text('Teal & Couture', style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900,
                  color: Colors.white, height: 1.2)),
              const SizedBox(height: 4),
              const Text('Exclusive collections up to 40% OFF',
                  style: TextStyle(fontSize: 11, color: AppColors.tealPale)),
              const SizedBox(height: 10),
              SizedBox(height: 32,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/products'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.rcDark, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
                    elevation: 0),
                  child: const Text('EXPLORE NOW'))),
            ]),
        )),
      ]),
    ),
  );
}
