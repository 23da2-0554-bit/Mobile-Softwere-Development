import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';

class AdminOrderManagementScreen extends StatelessWidget {
  const AdminOrderManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('ORDER MANAGEMENT')),
      body: StreamBuilder<List<OrderModel>>(
        stream: firestore.getAllOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  title: Text('Order ${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Total: ${order.total} AED • ${order.status}'),
                  trailing: _statusChip(order.status),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customer: ${order.deliveryName}'),
                          Text('Phone: ${order.phone}'),
                          Text('Address: ${order.deliveryAddress}, ${order.deliveryCity}'),
                          const Divider(),
                          ...order.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.name} (x${item.quantity})'),
                                Text('${item.price * item.quantity} AED'),
                              ],
                            ),
                          )),
                          const Divider(),
                          const Text('Update Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statusButton(context, firestore, order.id, 'Processing'),
                              _statusButton(context, firestore, order.id, 'Shipped'),
                              _statusButton(context, firestore, order.id, 'Delivered'),
                              _statusButton(context, firestore, order.id, 'Cancelled'),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'Delivered': color = Colors.green; break;
      case 'Shipped': color = Colors.blue; break;
      case 'Cancelled': color = Colors.red; break;
      default: color = Colors.orange;
    }
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 10)),
      backgroundColor: color,
    );
  }

  Widget _statusButton(BuildContext context, FirestoreService firestore, String orderId, String status) {
    return ElevatedButton(
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        await firestore.updateOrderStatus(orderId, status);
        messenger.showSnackBar(SnackBar(content: Text('Order updated to $status')));
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        textStyle: const TextStyle(fontSize: 10),
      ),
      child: Text(status),
    );
  }
}
