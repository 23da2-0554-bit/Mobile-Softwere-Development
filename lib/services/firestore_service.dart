import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── User Profiles ──────────────────────────────────────────────
  Future<void> saveUserProfile(String uid, UserModel user) async {
    await _db.collection('users').doc(uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }

  // ── Products ───────────────────────────────────────────────────
  Stream<List<ProductModel>> getProductsStream() {
    return _db.collection('products').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  Future<bool> productsExist() async {
    final snapshot = await _db.collection('products').limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> addProduct(ProductModel product) async {
    // If id is empty or 'p1', 'p2' etc (mock ids), let Firestore generate one
    if (product.id.isEmpty || product.id.startsWith('p')) {
      await _db.collection('products').add(product.toMap());
    } else {
      await _db.collection('products').doc(product.id).set(product.toMap());
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db.collection('products').doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  // ── Categories ────────────────────────────────────────────────
  Stream<List<CategoryModel>> getCategoriesStream() {
    return _db.collection('categories').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList());
  }

  Future<void> seedCategories(List<CategoryModel> categories) async {
    debugPrint('Seeding ${categories.length} categories...');
    final batch = _db.batch();
    for (var cat in categories) {
      final docRef = _db.collection('categories').doc(cat.id);
      batch.set(docRef, cat.toMap());
    }
    await batch.commit();
    debugPrint('Categories seeded successfully.');
  }

  // ── Products by Category ───────────────────────────────────────
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    if (category == 'All') return getProductsStream();
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  // ── Distinct Categories ───────────────────────────────────────
  Future<List<String>> getAllCategories() async {
    final snapshot = await _db.collection('categories').get();
    if (snapshot.docs.isEmpty) {
      // Fallback to extraction from products if categories collection is empty
      final prodSnapshot = await _db.collection('products').get();
      return prodSnapshot.docs
          .map((doc) => doc.get('category') as String)
          .toSet()
          .toList();
    }
    return snapshot.docs.map((doc) => doc.get('name') as String).toList();
  }

  // ── User Profile Update ───────────────────────────────────────
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  // ── Admin: All Users & All Orders ──────────────────────────────
  Stream<List<UserModel>> getAllUsersStream() {
    return _db.collection('users').orderBy('createdAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  Stream<List<OrderModel>> getAllOrdersStream() {
    return _db.collection('orders').orderBy('createdAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }

  // ── Place Order from Cart ───────────────────────────────────────
  Future<void> placeOrderFromCart(String uid, OrderModel order) async {
    // Save order
    await placeOrder(order);
    // Clear cart after order placed
    await clearCart(uid);
  }

  Future<void> seedProducts(List<ProductModel> products) async {
    debugPrint('Seeding ${products.length} products...');
    final batch = _db.batch();
    for (var product in products) {
      final docRef = _db.collection('products').doc(product.id);
      batch.set(docRef, product.toMap());
    }
    await batch.commit();
    debugPrint('Products seeded successfully.');
  }

  // ── Cart ───────────────────────────────────────────────────────
  Stream<List<CartItemModel>> getCartStream(String uid) {
    return _db.collection('users').doc(uid).collection('cart').snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => CartItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addToCart(String uid, CartItemModel item) async {
    // Use a combination of productId and selectedSize as the document ID for uniqueness
    final docId = '${item.productId}_${item.selectedSize}';
    await _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(docId)
        .set(item.toMap(), SetOptions(merge: true));
  }

  Future<void> updateCartQty(String uid, String docId, int quantity) async {
    if (quantity <= 0) {
      await _db.collection('users').doc(uid).collection('cart').doc(docId).delete();
    } else {
      await _db
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc(docId)
          .update({'quantity': quantity});
    }
  }

  Future<void> removeFromCart(String uid, String docId) async {
    await _db.collection('users').doc(uid).collection('cart').doc(docId).delete();
  }

  Future<void> clearCart(String uid) async {
    final cartDocs = await _db.collection('users').doc(uid).collection('cart').get();
    final batch = _db.batch();
    for (var doc in cartDocs.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Wishlist ───────────────────────────────────────────────────
  Stream<List<String>> getWishlistStream(String uid) {
    return _db.collection('users').doc(uid).collection('wishlist').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  Future<void> toggleWishlist(String uid, String productId, bool isAdding) async {
    final docRef = _db.collection('users').doc(uid).collection('wishlist').doc(productId);
    if (isAdding) {
      await docRef.set({'addedAt': FieldValue.serverTimestamp()});
    } else {
      await docRef.delete();
    }
  }

  // ── Orders ─────────────────────────────────────────────────────
  Stream<List<OrderModel>> getOrdersStream(String uid) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  Future<void> placeOrder(OrderModel order) async {
    await _db.collection('orders').doc(order.id).set(order.toMap());
  }

  // ── Support Tickets ─────────────────────────────────────────────
  Future<void> submitSupportTicket({
    required String uid,
    required String email,
    required String name,
    required String category,
    required String subject,
    required String message,
  }) async {
    await _db.collection('tickets').add({
      'userId': uid,
      'email': email,
      'name': name,
      'category': category,
      'subject': subject,
      'message': message,
      'status': 'Open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Delivery Addresses ──────────────────────────────────────────
  Stream<List<AddressModel>> getAddressesStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AddressModel.fromFirestore(doc)).toList());
  }

  Future<void> addAddress(String uid, AddressModel address) async {
    final docRef = _db.collection('users').doc(uid).collection('addresses').doc();
    
    // If this is set as default, unset other defaults first
    if (address.isDefault) {
      await _clearOtherDefaults(uid, '');
      // Also update root user profile
      await updateUserProfile(uid, {
        'address': '${address.addressLine}, ${address.city}',
        'phone': address.phone,
      });
    }
    
    await docRef.set(address.toMap());
  }

  Future<void> updateAddress(String uid, AddressModel address) async {
    final docRef = _db.collection('users').doc(uid).collection('addresses').doc(address.id);
    
    if (address.isDefault) {
      await _clearOtherDefaults(uid, address.id);
      // Also update root user profile
      await updateUserProfile(uid, {
        'address': '${address.addressLine}, ${address.city}',
        'phone': address.phone,
      });
    }
    
    await docRef.update(address.toMap());
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    await _db.collection('users').doc(uid).collection('addresses').doc(addressId).delete();
  }

  Future<void> setDefaultAddress(String uid, AddressModel address) async {
    final batch = _db.batch();
    
    // 1. Clear all other defaults
    final addressesRef = _db.collection('users').doc(uid).collection('addresses');
    final query = await addressesRef.get();
    for (var doc in query.docs) {
      if (doc.id == address.id) {
        batch.update(doc.reference, {'isDefault': true});
      } else if (doc.data()['isDefault'] == true) {
        batch.update(doc.reference, {'isDefault': false});
      }
    }
    
    // 2. Update root user profile
    final userRef = _db.collection('users').doc(uid);
    batch.update(userRef, {
      'address': '${address.addressLine}, ${address.city}',
      'phone': address.phone,
    });
    
    await batch.commit();
  }

  Future<void> _clearOtherDefaults(String uid, String excludeId) async {
    final query = await _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .where('isDefault', isEqualTo: true)
        .get();
        
    final batch = _db.batch();
    for (var doc in query.docs) {
      if (doc.id != excludeId) {
        batch.update(doc.reference, {'isDefault': false});
      }
    }
    await batch.commit();
  }
}
