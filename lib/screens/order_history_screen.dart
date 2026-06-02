import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('ORDER HISTORY')),
      body: orders.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.receipt_long_outlined, size: 80, color: AppColors.tealPale),
              const SizedBox(height: 12),
              const Text('No orders yet', style: TextStyle(fontSize: 16, color: AppColors.textMid)),
              const SizedBox(height: 14),
              ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/products'),
                  child: const Text('START SHOPPING'))]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    shape: const RoundedRectangleBorder(side: BorderSide.none),
                    collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('#${o.id}', style: const TextStyle(
                            fontWeight: FontWeight.w800, color: AppColors.tealDark, fontSize: 13)),
                        StatusBadge(status: o.status)
                      ],
                    ),
                    subtitle: Text('${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year} · Rs ${o.total.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            const Text('ORDERED ITEMS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1, color: AppColors.textLight)),
                            const SizedBox(height: 8),
                            ...o.items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(item.imageUrl, width: 45, height: 45, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(width: 45, height: 45, color: AppColors.ivoryMid),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                        Text('${item.selectedSize} · Rs ${item.price} x ${item.quantity}', style: const TextStyle(fontSize: 11, color: AppColors.textMid)),
                                      ],
                                    ),
                                  ),
                                  Text('Rs ${item.price * item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.tealMid)),
                                ],
                              ),
                            )),
                            const Divider(height: 24),
                            const Text('SHIPPING DETAILS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1, color: AppColors.textLight)),
                            const SizedBox(height: 8),
                            Text(o.deliveryName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            Text('${o.deliveryAddress}, ${o.deliveryCity}', style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
                            Text('Phone: ${o.phone}', style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Payment Mode', style: TextStyle(fontSize: 12, color: AppColors.textMid)),
                                Text(o.paymentMethod, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.tealDark)),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }),
    );
  }
}
