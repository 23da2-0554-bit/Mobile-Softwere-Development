// lib/widgets/shared_widgets.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/models.dart';

// Helper for profile image loading (supports Network URL and Base64 Data URL)
ImageProvider getProfileImageProvider(String url) {
  if (url.startsWith('data:image/')) {
    try {
      final base64String = url.split(',').last;
      return MemoryImage(base64.decode(base64String));
    } catch (e) {
      debugPrint('Error decoding base64 avatar: $e');
    }
  }
  return NetworkImage(url);
}

// ── Teal Divider ─────────────────────────────────────────────
class TealDivider extends StatelessWidget {
  const TealDivider({super.key});
  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [
        Colors.transparent,
        AppColors.tealLight,
        AppColors.tealBright,
        AppColors.tealLight,
        Colors.transparent,
      ]),
    ),
  );
}

// ── App Logo ─────────────────────────────────────────────────
class AsfaLogo extends StatelessWidget {
  final double size;
  const AsfaLogo({super.key, this.size = 14});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('✦ ', style: TextStyle(fontSize: size - 2, color: AppColors.tealBright)),
      Text('ASFA FASHION', style: TextStyle(
        fontSize: size, fontWeight: FontWeight.w900,
        color: AppColors.tealPale, letterSpacing: 2.5,
      )),
    ],
  );
}

// ── Tag Badge ─────────────────────────────────────────────────
class CopperTag extends StatelessWidget {
  final String label;
  final bool dark;
  const CopperTag({super.key, required this.label, this.dark = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: dark ? AppColors.tealMid : AppColors.rcPale,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(
          color: dark ? AppColors.rcNormal : AppColors.rcDark.withValues(alpha: 0.4)),
    ),
    child: Text(label, style: TextStyle(
      fontSize: 10, fontWeight: FontWeight.w800,
      color: dark ? AppColors.tealPale : AppColors.rcDark,
      letterSpacing: 1.5,
    )),
  );
}

// ── Primary Button ────────────────────────────────────────────
class PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool loading;
  const PrimaryBtn(
      {super.key, required this.label, required this.onTap, this.loading = false});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: loading ? null : onTap,
      child: loading
          ? const SizedBox(height: 20, width: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.tealPale))
          : Text(label),
    ),
  );
}

// ── Outline Button ────────────────────────────────────────────
class OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const OutlineBtn({super.key, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(onPressed: onTap, child: Text(label)),
  );
}

// ── Section Title ─────────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle({super.key, required this.title, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          Container(width: 3, height: 16,
            decoration: BoxDecoration(
                color: AppColors.rcNormal, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w900,
            color: AppColors.tealDark, letterSpacing: 1.2)),
        ]),
        if (action != null)
          GestureDetector(onTap: onAction,
            child: Text(action!, style: const TextStyle(
              fontSize: 11, color: AppColors.rcDark, fontWeight: FontWeight.w700))),
      ],
    ),
  );
}

// ── Error Banner ──────────────────────────────────────────────
class ErrBanner extends StatelessWidget {
  final String msg;
  const ErrBanner({super.key, required this.msg});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFEF9A9A))),
    child: Row(children: [
      const Icon(Icons.error_outline, color: Color(0xFFC62828), size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(msg,
          style: const TextStyle(color: Color(0xFFC62828), fontSize: 13))),
    ]),
  );
}

// ── Product Card ──────────────────────────────────────────────
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onCart;
  final bool wishlisted;
  final VoidCallback? onWishlist;

  const ProductCard({
    super.key, required this.product, required this.onTap,
    this.onCart, this.wishlisted = false, this.onWishlist,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ivoryDark, width: 0.5),
        boxShadow: [BoxShadow(
          color: AppColors.tealDeep.withValues(alpha: 0.08),
          blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: _img()),
          Positioned(bottom: 0, left: 0, right: 0,
            child: Container(height: 28,
              decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.bottomCenter, end: Alignment.topCenter,
                colors: [AppColors.tealDeep.withValues(alpha: 0.14), Colors.transparent])))),
          if (onWishlist != null)
            Positioned(top: 8, right: 8,
              child: GestureDetector(onTap: onWishlist,
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: Icon(
                    wishlisted ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: wishlisted ? Colors.redAccent : AppColors.textMid)))),
          if (product.isFeatured)
            Positioned(top: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: AppColors.rcDark,
                    borderRadius: BorderRadius.circular(4)),
                child: const Text('FEATURED', style: TextStyle(
                  fontSize: 8, fontWeight: FontWeight.w800,
                  color: Colors.white, letterSpacing: 1)))),
        ])),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, style: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.textDark),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Row(children: [
              const Icon(Icons.star, size: 11, color: AppColors.rcNormal),
              Text(' ${product.rating}', style: const TextStyle(
                  fontSize: 10, color: AppColors.textMid, fontWeight: FontWeight.w600)),
              Text(' (${product.reviews})', style: const TextStyle(
                  fontSize: 9, color: AppColors.textLight)),
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Rs ${product.price.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w900,
                    fontSize: 14, color: AppColors.tealDark)),
              if (onCart != null)
                GestureDetector(onTap: onCart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.tealMid,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('+ Bag', style: TextStyle(
                      color: AppColors.tealPale, fontSize: 10, fontWeight: FontWeight.w800)))),
            ]),
          ]),
        ),
      ]),
    ),
  );

  Widget _img() => _ProductImage(product: product);
}

// ── Product Image with smart fallback ────────────────────────
class _ProductImage extends StatefulWidget {
  final ProductModel product;
  const _ProductImage({required this.product});
  @override
  State<_ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<_ProductImage> {
  // Category-specific fallback images from reliable Unsplash IDs
  static const Map<String, String> _fallbacks = {
    'Gowns':       'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=600&q=80&auto=format&fit=crop',
    'Abayas':      'https://images.unsplash.com/photo-1550639525-c97d455acf70?w=600&q=80&auto=format&fit=crop',
    'Shararas':    'https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=600&q=80&auto=format&fit=crop',
    'Tops':        'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600&q=80&auto=format&fit=crop',
    'Accessories': 'https://images.unsplash.com/photo-1492707892479-7bc8d5a4ee93?w=600&q=80&auto=format&fit=crop',
    'Footwear':    'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600&q=80&auto=format&fit=crop',
  };
  static const String _genericFallback =
      'https://images.unsplash.com/photo-1445205170230-053b83016050?w=600&q=80&auto=format&fit=crop';

  bool _usedFallback = false;

  String get _fallbackUrl =>
      _fallbacks[widget.product.category] ?? _genericFallback;

  @override
  Widget build(BuildContext context) {
    final url = _usedFallback ? _fallbackUrl : widget.product.imageUrl;
    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppColors.ivoryMid,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppColors.tealBright,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null),
                const SizedBox(height: 6),
                const Icon(Icons.checkroom, size: 24, color: AppColors.tealBright),
              ],
            ),
          ),
        );
      },
      errorBuilder: (_, error, __) {
        // First failure: try the category fallback
        if (!_usedFallback) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _usedFallback = true);
          });
          return Container(color: AppColors.ivoryMid);
        }
        // Both failed: show styled placeholder
        return Container(
          color: AppColors.ivoryMid,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.checkroom, size: 36, color: AppColors.tealBright),
                const SizedBox(height: 6),
                Text(
                  widget.product.name.split(' ').first,
                  style: const TextStyle(fontSize: 10, color: AppColors.textLight,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Status Badge ──────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    late Color bg, fg;
    switch (status.toLowerCase()) {
      case 'delivered':  bg = const Color(0xFFE8F5E9); fg = const Color(0xFF2E7D32); break;
      case 'shipped':    bg = const Color(0xFFE3F2FD); fg = const Color(0xFF1565C0); break;
      case 'cancelled':  bg = const Color(0xFFFFEBEE); fg = const Color(0xFFC62828); break;
      default:           bg = AppColors.tealFaint;     fg = AppColors.tealNormal;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(status, style: TextStyle(
          color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}

// ── Bottom Nav ────────────────────────────────────────────────
class AppBottomNav extends StatelessWidget {
  final int current;
  const AppBottomNav({super.key, required this.current});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(border: Border(top: BorderSide(
        color: AppColors.tealBright.withValues(alpha: 0.22), width: 0.5))),
    child: BottomNavigationBar(
      currentIndex: current,
      onTap: (i) {
        switch (i) {
          case 0: Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false); break;
          case 1: Navigator.pushNamed(context, '/categories'); break;
          case 2: Navigator.pushNamed(context, '/wishlist'); break;
          case 3: Navigator.pushNamed(context, '/profile'); break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view), label: 'Catalog'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), activeIcon: Icon(Icons.favorite), label: 'Wishlist'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ],
    ),
  );
}
