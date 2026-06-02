import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'product_management_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN DASHBOARD'),
        backgroundColor: AppColors.tealDeep,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _adminCard(
            context,
            'Products',
            'Manage inventory and seed data',
            Icons.inventory_2,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductManagementScreen())),
          ),
          _adminCard(
            context,
            'Orders',
            'Track and update order status',
            Icons.shopping_cart,
            () => Navigator.pushNamed(context, '/admin-orders'),
          ),
          _adminCard(
            context,
            'Users',
            'View registered customers',
            Icons.people,
            () => Navigator.pushNamed(context, '/admin-users'),
          ),
        ],
      ),
    );
  }

  Widget _adminCard(BuildContext context, String title, String sub, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(color: AppColors.tealPale, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.tealDeep),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(sub),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
