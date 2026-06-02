import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('MY BAG  (${cart.count})'),
        actions: [if (cart.items.isNotEmpty)
          IconButton(icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Clear Bag?'),
              content: const Text('Remove all items from your bag?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(onPressed: () { cart.clear(); Navigator.pop(context); },
                    child: const Text('Clear', style: TextStyle(color: Colors.red)))])))],
      ),
      body: cart.items.isEmpty ? _empty(context) : Column(children: [
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: cart.items.length,
          itemBuilder: (_, i) => _CartTile(item: cart.items[i]))),
        _summary(context, cart),
      ]),
    );
  }

  Widget _empty(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(width: 100, height: 100,
      decoration: const BoxDecoration(color: AppColors.tealFaint, shape: BoxShape.circle),
      child: const Icon(Icons.shopping_bag_outlined, size: 50, color: AppColors.tealNormal)),
    const SizedBox(height: 20),
    const Text('Your bag is empty', style: TextStyle(
        fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.tealDark)),
    const SizedBox(height: 8),
    const Text('Discover our exclusive collections',
        style: TextStyle(color: AppColors.textMid, fontSize: 13)),
    const SizedBox(height: 24),
    ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/products'),
        child: const Text('BROWSE COLLECTIONS'))],
  ));

  Widget _summary(BuildContext context, CartProvider cart) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.white,
      boxShadow: [BoxShadow(color: AppColors.tealDeep.withValues(alpha: 0.08),
          blurRadius: 16, offset: const Offset(0, -4))]),
    child: Column(children: [
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.tealFaint,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.tealBright.withValues(alpha: 0.3))),
        child: Column(children: [
          _r('Subtotal', 'Rs ${cart.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _r('Delivery', 'Rs ${cart.delivery.toStringAsFixed(0)}'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: TealDivider()),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.tealDark)),
            Text('Rs ${cart.total.toStringAsFixed(0)}', style: const TextStyle(
                fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.tealDark)),
          ])])),
      const SizedBox(height: 12),
      PrimaryBtn(label: 'PROCEED TO CHECKOUT  ✦',
          onTap: () => Navigator.pushNamed(context, '/checkout')),
    ]),
  );

  Widget _r(String l, String v) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(l, style: const TextStyle(fontSize: 13, color: AppColors.textMid)),
    Text(v, style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.w700))]);
}

class _CartTile extends StatelessWidget {
  final CartItemModel item;
  const _CartTile({required this.item});
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ivoryDark, width: 0.5),
        boxShadow: [BoxShadow(color: AppColors.tealDeep.withValues(alpha: 0.05), blurRadius: 6)]),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(10),
          child: Image.network(item.imageUrl, width: 72, height: 72, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(width: 72, height: 72,
                color: AppColors.ivoryMid,
                child: const Icon(Icons.image_outlined, color: AppColors.tealBright)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text('Size: ${item.selectedSize}', style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
          const SizedBox(height: 4),
          Text('Rs ${item.price.toStringAsFixed(0)}', style: const TextStyle(
              fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.tealDark)),
        ])),  
        Column(children: [
          Row(children: [
            _q(Icons.remove, () => cart.updateQty(item.productId, item.selectedSize, -1), cart),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            _q(Icons.add, () => cart.updateQty(item.productId, item.selectedSize, 1), cart),
          ]),
          const SizedBox(height: 8),
          GestureDetector(onTap: () => cart.remove(item.productId, item.selectedSize),
            child: const Icon(Icons.delete_outline, color: AppColors.ivoryDeep, size: 20)),
        ]),
      ]));
  }
  Widget _q(IconData ic, VoidCallback fn, CartProvider cart) => GestureDetector(onTap: fn,
    child: Container(width: 28, height: 28,
      decoration: BoxDecoration(color: AppColors.tealFaint,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.tealBright.withValues(alpha: 0.4))),
      child: Icon(ic, size: 14, color: AppColors.tealMid)));
}
