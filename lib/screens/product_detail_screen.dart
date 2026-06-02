import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});
  @override
  State<ProductDetailScreen> createState() => _PDState();
}

class _PDState extends State<ProductDetailScreen> {
  String _sz = '';
  String _color = '';
  bool _imageError = false;

  // Color hex map for swatch display
  static const Map<String, Color> _colorMap = {
    'Teal':         Color(0xFF4DB6AC),
    'Deep Teal':    Color(0xFF00695C),
    'Midnight Teal':Color(0xFF00897B),
    'Ivory':        Color(0xFFFFF8F0),
    'Pearl White':  Color(0xFFF5F0E8),
    'Champagne':    Color(0xFFF7E7CE),
    'Rose Copper':  Color(0xFFB87333),
    'Blush':        Color(0xFFFFB3BA),
    'Gold':         Color(0xFFFFD700),
    'Teal/Pearl':   Color(0xFF80CBC4),
  };

  @override
  Widget build(BuildContext context) {
    final p   = ModalRoute.of(context)!.settings.arguments as ProductModel;
    final wl  = context.watch<WishlistProvider>();
    if (_sz.isEmpty && p.sizes.isNotEmpty) _sz = p.sizes.first;
    if (_color.isEmpty && p.colors.isNotEmpty) _color = p.colors.first;

    final isLowStock = p.stock > 0 && p.stock <= 5;
    final isOutOfStock = p.stock == 0;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(slivers: [
        // ── Hero Image ────────────────────────────────────
        SliverAppBar(
          expandedHeight: 380,
          pinned: true,
          backgroundColor: AppColors.tealDeep,
          iconTheme: const IconThemeData(color: AppColors.tealPale),
          actions: [
            // Wishlist button in app bar
            GestureDetector(
              onTap: () => context.read<WishlistProvider>().toggle(p),
              child: Container(
                margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
                child: Icon(
                  wl.has(p.id) ? Icons.favorite : Icons.favorite_border,
                  color: wl.has(p.id) ? Colors.redAccent : AppColors.textMid,
                  size: 20),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              _imageError || p.imageUrl.isEmpty
                  ? _imagePlaceholder(p)
                  : Image.network(
                      p.imageUrl, fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : Container(color: AppColors.ivoryMid,
                              child: const Center(child: CircularProgressIndicator(
                                  color: AppColors.tealBright, strokeWidth: 1.5))),
                      errorBuilder: (_, __, ___) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() => _imageError = true);
                        });
                        return _imagePlaceholder(p);
                      }),
              // Gradient overlay
              Positioned(bottom: 0, left: 0, right: 0, height: 120,
                child: Container(decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [AppColors.tealDeep.withValues(alpha: 0.85), Colors.transparent])))),
              // Featured badge
              if (p.isFeatured)
                Positioned(bottom: 16, left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.rcDark, borderRadius: BorderRadius.circular(6)),
                    child: const Text('✦ FEATURED PIECE', style: TextStyle(
                      fontSize: 9, fontWeight: FontWeight.w900,
                      color: Colors.white, letterSpacing: 1.5)))),
              // Category chip bottom right
              Positioned(bottom: 16, right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.tealMid.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(6)),
                  child: Text(p.category, style: const TextStyle(
                    fontSize: 9, fontWeight: FontWeight.w800,
                    color: Colors.white, letterSpacing: 1)))),
            ]),
          ),
        ),

        SliverToBoxAdapter(child: Column(children: [
          // ── Main Info ─────────────────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Name + Price row
              Row(crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Text(p.name, style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.tealDark, height: 1.2))),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Rs ${p.price.toStringAsFixed(0)}', style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.rcDark)),
                  Text('Incl. taxes', style: TextStyle(
                    fontSize: 10, color: AppColors.textLight.withValues(alpha: 0.8))),
                ]),
              ]),
              const SizedBox(height: 10),
              // Rating row
              Row(children: [
                ...List.generate(5, (i) => Icon(
                  i < p.rating.floor() ? Icons.star
                    : (i < p.rating ? Icons.star_half : Icons.star_border),
                  size: 15, color: AppColors.rcNormal)),
                const SizedBox(width: 6),
                Text('${p.rating}', style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.rcDark)),
                Text('  ·  ${p.reviews} reviews', style: const TextStyle(
                  fontSize: 12, color: AppColors.textLight)),
              ]),
              const SizedBox(height: 12),
              // Stock indicator
              _stockBadge(p.stock, isLowStock, isOutOfStock),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Highlights ───────────────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _SectionLabel('PRODUCT HIGHLIGHTS'),
              const SizedBox(height: 12),
              _highlights(p),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Description ──────────────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _SectionLabel('DESCRIPTION'),
              const SizedBox(height: 10),
              Text(p.description, style: const TextStyle(
                fontSize: 14, color: AppColors.textMid, height: 1.85)),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Color Selection ──────────────────────────
          if (p.colors.isNotEmpty)
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const _SectionLabel('COLOUR'),
                  const SizedBox(width: 8),
                  Text('— $_color', style: const TextStyle(
                    fontSize: 12, color: AppColors.tealBright, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 10, runSpacing: 10,
                  children: p.colors.map((c) {
                    final sel = _color == c;
                    final swatch = _colorMap[c] ?? AppColors.tealBright;
                    final isDark = swatch.computeLuminance() < 0.4;
                    return GestureDetector(
                      onTap: () => setState(() => _color = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? swatch : AppColors.ivory,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? swatch : AppColors.ivoryDark,
                            width: sel ? 0 : 1),
                          boxShadow: sel ? [BoxShadow(
                            color: swatch.withValues(alpha: 0.35),
                            blurRadius: 8, offset: const Offset(0, 3))] : [],
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(width: 12, height: 12,
                            decoration: BoxDecoration(
                              color: swatch,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)])),
                          const SizedBox(width: 6),
                          Text(c, style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: sel ? (isDark ? Colors.white : AppColors.tealDark)
                                       : AppColors.textMid)),
                        ]),
                      ),
                    );
                  }).toList()),
              ]),
            ),

          if (p.colors.isNotEmpty) const SizedBox(height: 8),

          // ── Size Selection ───────────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _SectionLabel('SELECT SIZE'),
                Text('Size Guide', style: TextStyle(
                  fontSize: 12, color: AppColors.tealBright,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.tealBright)),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10,
                children: p.sizes.map((s) {
                  final sel = _sz == s;
                  return GestureDetector(
                    onTap: () => setState(() => _sz = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: sel ? AppColors.tealMid : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? AppColors.tealBright : AppColors.ivoryDark,
                          width: sel ? 1.5 : 1),
                        boxShadow: sel ? [BoxShadow(
                          color: AppColors.tealBright.withValues(alpha: 0.3),
                          blurRadius: 8, offset: const Offset(0, 3))] : [],
                      ),
                      child: Center(child: Text(s, style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13,
                        color: sel ? AppColors.tealPale : AppColors.tealDark)))));
                }).toList()),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Delivery & Returns ───────────────────────
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _SectionLabel('DELIVERY & RETURNS'),
              const SizedBox(height: 12),
              _deliveryRow(Icons.local_shipping_outlined, 'Free delivery on orders over Rs 5,000',
                  'Standard: 3–5 business days', AppColors.tealBright),
              const SizedBox(height: 10),
              _deliveryRow(Icons.replay_outlined, '14-day easy returns',
                  'Unworn items in original packaging', AppColors.rcNormal),
              const SizedBox(height: 10),
              _deliveryRow(Icons.verified_outlined, 'Authenticity guaranteed',
                  'Every piece is quality-checked', AppColors.tealMid),
            ]),
          ),

          const SizedBox(height: 100), // bottom nav breathing room
        ])),
      ]),

      // ── Bottom Action Bar ────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(
              color: AppColors.tealBright.withValues(alpha: 0.15)))),
          child: Row(children: [
            Expanded(child: ElevatedButton.icon(
              onPressed: isOutOfStock ? null : () {
                if (FirebaseAuth.instance.currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please login to add items to your bag.')));
                  Navigator.pushNamed(context, '/login');
                  return;
                }
                context.read<CartProvider>().add(p, _sz);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Row(children: [
                    const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text('${p.name} added to bag!'),
                  ]),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.tealMid,
                ));
              },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(isOutOfStock ? 'OUT OF STOCK' : 'ADD TO BAG'),
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.ivoryDark,
                disabledForegroundColor: AppColors.textLight,
              ),
            )),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => context.read<WishlistProvider>().toggle(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: wl.has(p.id) ? const Color(0xFFFFEBEE) : AppColors.rcFaint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: wl.has(p.id) ? Colors.redAccent : AppColors.rcNormal,
                    width: 1.5)),
                child: Icon(
                  wl.has(p.id) ? Icons.favorite : Icons.favorite_border,
                  color: wl.has(p.id) ? Colors.redAccent : AppColors.textMid))),
          ]),
        ),
      ),
    );
  }

  Widget _imagePlaceholder(ProductModel p) => Container(
    color: AppColors.ivoryMid,
    child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.checkroom, size: 80, color: AppColors.tealBright),
      const SizedBox(height: 12),
      Text(p.name, style: const TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textLight)),
    ])));

  Widget _stockBadge(int stock, bool isLow, bool isOut) {
    if (isOut) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(8)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.remove_circle_outline, size: 14, color: Color(0xFFC62828)),
          SizedBox(width: 6),
          Text('Out of Stock', style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFC62828))),
        ]));
    }
    if (isLow) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.warning_amber_outlined, size: 14, color: Color(0xFFE65100)),
          const SizedBox(width: 6),
          Text('Only $stock left in stock!', style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFE65100))),
        ]));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF2E7D32)),
        SizedBox(width: 6),
        Text('In Stock · Ready to ship', style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32))),
      ]));
  }

  Widget _highlights(ProductModel p) {
    final highlights = _buildHighlights(p);
    return Column(children: highlights.map((h) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 5, right: 10),
          decoration: const BoxDecoration(color: AppColors.tealBright, shape: BoxShape.circle)),
        Expanded(child: Text(h, style: const TextStyle(
          fontSize: 13, color: AppColors.textMid, height: 1.5))),
      ]),
    )).toList());
  }

  List<String> _buildHighlights(ProductModel p) {
    final list = <String>[];
    if (p.category == 'Gowns') {
      list.addAll(['Premium silk-blend fabrication', 'Hand-finished seams & embellishments',
          'Lined interior for comfortable wear', 'Dry clean recommended']);
    } else if (p.category == 'Abayas') {
      list.addAll(['Lightweight breathable fabric', 'Modest full-length silhouette',
          'Subtle embroidery detailing', 'Available in multiple sizes']);
    } else if (p.category == 'Shararas') {
      list.addAll(['3-piece ensemble: kurta, sharara & dupatta', 'Intricate hand-embroidery',
          'Premium organza / crepe fabric', 'Perfect for weddings & festivities']);
    } else if (p.category == 'Tops') {
      list.addAll(['Versatile everyday style', 'Breathable natural-blend fabric',
          'Easy-care machine washable', 'Pair with wide-leg trousers or jeans']);
    } else if (p.category == 'Accessories') {
      list.addAll(['Premium vegan leather / metal construction', 'Tonal stitching & hardware',
          'Dust bag included', 'Handcrafted limited edition']);
    } else if (p.category == 'Footwear') {
      list.addAll(['Cushioned insole for all-day comfort', 'Slip-resistant outer sole',
          'Premium upper material', 'True-to-size fit']);
    } else {
      list.addAll(['Premium quality materials', 'Handcrafted with attention to detail',
          'Exclusive ASFA Fashion piece']);
    }
    return list;
  }

  Widget _deliveryRow(IconData icon, String title, String sub, Color color) =>
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: color)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
        const SizedBox(height: 2),
        Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
      ])),
    ]);
}

// ── Shared section label ─────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(
    fontSize: 11, fontWeight: FontWeight.w900,
    color: AppColors.tealDark, letterSpacing: 1.8));
}
