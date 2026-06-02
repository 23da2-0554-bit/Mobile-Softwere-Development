import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/providers.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';
import '../screens.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final _firestore = FirestoreService();

  void _confirmDelete(ProductModel p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Are you sure you want to delete ${p.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              context.read<ProductProvider>().deleteProduct(p.id);
              Navigator.pop(ctx);
            },
            child: const Text('DELETE', style: TextStyle(color: AppColors.rcDark)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().all;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PRODUCT MANAGEMENT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.tealPale),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await _firestore.seedProducts(AppProducts.all);
              await _firestore.seedCategories(AppCategories.all);
              messenger.showSnackBar(
                const SnackBar(content: Text('Products & Categories re-seeded successfully!'))
              );
            },
            tooltip: 'Re-seed Data',
          )
        ],
      ),
      body: products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.ivoryDark),
                  const SizedBox(height: 16),
                  const Text('No products found in Firestore',
                      style: TextStyle(color: AppColors.textMid)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _firestore.seedProducts(AppProducts.all),
                    child: const Text('SEED INITIAL PRODUCTS'),
                  )
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Image.network(p.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${p.category} • ${p.price} AED'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: AppColors.tealMid),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProductScreen(product: p))),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.rcNormal),
                          onPressed: () => _confirmDelete(p),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProductScreen(product: p))),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProductScreen())),
        backgroundColor: AppColors.tealDeep,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
