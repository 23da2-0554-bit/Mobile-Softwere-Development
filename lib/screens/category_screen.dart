import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';
import '../models/providers.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  // Subtle per-category metadata
  static const Map<String, _CatMeta> _meta = {
    'Gowns':       _CatMeta('Elegant floor-length silhouettes', Icons.auto_awesome, Color(0xFF4DB6AC)),
    'Abayas':      _CatMeta('Modest luxury redefined', Icons.star_border_outlined, Color(0xFF80CBC4)),
    'Shararas':    _CatMeta('Traditional fusion couture', Icons.diamond_outlined, Color(0xFFB2DFDB)),
    'Tops':        _CatMeta('Versatile everyday elegance', Icons.checkroom_outlined, Color(0xFF26A69A)),
    'Accessories': _CatMeta('Complete your look', Icons.watch_outlined, Color(0xFFB87333)),
    'Footwear':    _CatMeta('Step into luxury', Icons.directions_walk_outlined, Color(0xFFD4A574)),
  };

  @override
  Widget build(BuildContext context) {
    const categories = AppCategories.all;
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AsfaLogo(),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Header banner ──────────────────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              AppColors.tealDeep, AppColors.tealMid.withValues(alpha: 0.9),
            ]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.rcDark, borderRadius: BorderRadius.circular(4)),
                  child: const Text('COLLECTIONS ✦', style: TextStyle(
                    fontSize: 8, fontWeight: FontWeight.w900,
                    color: Colors.white, letterSpacing: 1.5)),
                ),
                const SizedBox(height: 8),
                const Text('Shop By Style', style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
                const SizedBox(height: 4),
                Text('${categories.length} curated collections',
                  style: TextStyle(fontSize: 12, color: AppColors.tealPale.withValues(alpha: 0.9))),
              ]),
            ),
            const Icon(Icons.grid_view_rounded, color: Colors.white38, size: 48),
          ]),
        ),
        const SizedBox(height: 14),
        // ── Category list ──────────────────────────────────
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: categories.length,
            itemBuilder: (_, i) => _CategoryTile(cat: categories[i]),
          ),
        ),
      ]),
      bottomNavigationBar: const AppBottomNav(current: 1),
    );
  }
}

class _CatMeta {
  final String subtitle;
  final IconData icon;
  final Color accent;
  const _CatMeta(this.subtitle, this.icon, this.accent);
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel cat;
  const _CategoryTile({required this.cat});

  static const Map<String, _CatMeta> _meta = CategoryScreen._meta;

  @override
  Widget build(BuildContext context) {
    final meta = _meta[cat.name] ?? const _CatMeta('Discover pieces', Icons.checkroom_outlined, AppColors.tealBright);
    final count = context.watch<ProductProvider>().byCategory(cat.name).length;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/products', arguments: {'category': cat.name}),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.ivoryDark, width: 0.5),
          boxShadow: [BoxShadow(
            color: AppColors.tealDeep.withValues(alpha: 0.07),
            blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(17), bottomLeft: Radius.circular(17)),
            child: SizedBox(
              width: 100, height: 100,
              child: _CategoryImage(imageUrl: cat.imageUrl ?? '', fallbackColor: meta.accent),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Name + icon
              Row(children: [
                Icon(meta.icon, size: 14, color: meta.accent),
                const SizedBox(width: 6),
                Text(cat.name, style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              ]),
              const SizedBox(height: 4),
              Text(meta.subtitle, style: const TextStyle(
                fontSize: 12, color: AppColors.textLight)),
              const SizedBox(height: 8),
              // Count badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: meta.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('$count ${count == 1 ? 'piece' : 'pieces'}',
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: meta.accent)),
              ),
            ],
          )),
          // Arrow
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              width: 30, height: 30,
              decoration: const BoxDecoration(
                color: AppColors.ivoryMid, shape: BoxShape.circle),
              child: const Icon(Icons.chevron_right, color: AppColors.textMid, size: 18)),
          ),
        ]),
      ),
    );
  }
}

class _CategoryImage extends StatefulWidget {
  final String imageUrl;
  final Color fallbackColor;
  const _CategoryImage({required this.imageUrl, required this.fallbackColor});
  @override
  State<_CategoryImage> createState() => _CategoryImageState();
}

class _CategoryImageState extends State<_CategoryImage> {
  bool _error = false;
  @override
  Widget build(BuildContext context) {
    if (_error || widget.imageUrl.isEmpty) {
      return Container(
        color: widget.fallbackColor.withValues(alpha: 0.15),
        child: Center(child: Icon(Icons.checkroom, color: widget.fallbackColor, size: 36)));
    }
    return Image.network(
      widget.imageUrl,
      width: 100, height: 100, fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _error = true);
        });
        return Container(
          color: widget.fallbackColor.withValues(alpha: 0.15),
          child: Center(child: Icon(Icons.checkroom, color: widget.fallbackColor, size: 36)));
      },
    );
  }
}
