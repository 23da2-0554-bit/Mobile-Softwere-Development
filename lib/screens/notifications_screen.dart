import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override State<NotificationsScreen> createState() => _NotifState();
}
class _NotifState extends State<NotificationsScreen> {
  final List<Map<String,dynamic>> _notifs = [
    {'icon': Icons.local_shipping_outlined, 'title': 'Order Shipped!',
     'body': 'Your order #AF-123 is on its way. Expected in 2–3 days.', 'time': '2 hrs ago', 'unread': true},
    {'icon': Icons.star_outline, 'title': 'New Teal Collection',
     'body': 'The Teal & Rose Copper festive collection is now live. Shop now!', 'time': '1 day ago', 'unread': true},
    {'icon': Icons.card_giftcard_outlined, 'title': 'Exclusive Member Offer',
     'body': 'Elite Member benefit: 20% off your next purchase. Limited time!', 'time': '2 days ago', 'unread': false},
    {'icon': Icons.reviews_outlined, 'title': 'Rate Your Purchase',
     'body': 'How was your Maroon Silk Maxi Gown? Leave a review and earn points.', 'time': '3 days ago', 'unread': false},
    {'icon': Icons.inventory_2_outlined, 'title': 'Back in Stock!',
     'body': 'The Champagne Silk Abaya (Size M) from your wishlist is back.', 'time': '5 days ago', 'unread': false},
    {'icon': Icons.percent_outlined, 'title': 'Sale Ends Tonight!',
     'body': 'Up to 40% off on selected Gowns & Abayas. Sale ends at midnight.', 'time': '8 hrs ago', 'unread': true},
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NOTIFICATIONS'),
      actions: [
        TextButton(onPressed: () => setState(() { for (final n in _notifs) { n['unread'] = false; } }),
          child: const Text('Mark all read', style: TextStyle(
              color: AppColors.tealPale, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    body: ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _notifs.length,
      itemBuilder: (_, i) {
        final n = _notifs[i];
        final unread = n['unread'] as bool;
        return GestureDetector(
          onTap: () => setState(() => _notifs[i]['unread'] = false),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: unread ? AppColors.tealFaint : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: unread
                  ? AppColors.tealBright.withValues(alpha: 0.5) : AppColors.ivoryDark,
                  width: unread ? 1 : 0.5),
              boxShadow: [BoxShadow(color: AppColors.tealDeep.withValues(alpha: 0.05), blurRadius: 6)]),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 44, height: 44,
                decoration: BoxDecoration(
                  color: unread ? AppColors.tealMid : AppColors.ivoryMid,
                  borderRadius: BorderRadius.circular(12)),
                child: Icon(n['icon'] as IconData, size: 22,
                    color: unread ? AppColors.tealPale : AppColors.textMid)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(n['title'] as String, style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14,
                    color: unread ? AppColors.tealDark : AppColors.textDark))),
                  if (unread) Container(width: 8, height: 8,
                      decoration: const BoxDecoration(
                          color: AppColors.rcNormal, shape: BoxShape.circle)),
                ]),
                const SizedBox(height: 4),
                Text(n['body'] as String, style: const TextStyle(
                    fontSize: 12, color: AppColors.textMid, height: 1.5)),
                const SizedBox(height: 6),
                Text(n['time'] as String, style: const TextStyle(
                    fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w500)),
              ])),
            ]),
          ));
      }),
  );
}
