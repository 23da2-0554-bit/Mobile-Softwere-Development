// lib/services/product_service.dart
// Handles all Firestore operations for the products collection.
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Get all products as a real-time stream.
  Stream<QuerySnapshot> getAllProducts() {
    return _db.collection('products').snapshots();
  }

  /// Get only featured products.
  Stream<QuerySnapshot> getFeaturedProducts() {
    return _db
        .collection('products')
        .where('isFeatured', isEqualTo: true)
        .snapshots();
  }

  /// Get products filtered by category.
  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  /// Get a single product by ID.
  Future<DocumentSnapshot> getProduct(String productId) {
    return _db.collection('products').doc(productId).get();
  }

  /// Seed / overwrite products (batch write for efficiency).
  Future<void> seedProducts(List<Map<String, dynamic>> products) async {
    final batch = _db.batch();
    for (var product in products) {
      final docRef = _db.collection('products').doc(product['id']);
      batch.set(docRef, product);
    }
    await batch.commit();
  }
}
