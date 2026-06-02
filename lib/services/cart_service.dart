// lib/services/cart_service.dart
// Persists cart data in Firestore under users/{uid}/cart.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  CollectionReference get _cartRef =>
      _db.collection('users').doc(_userId).collection('cart');

  /// Get cart items as a real-time stream.
  Stream<QuerySnapshot> getCart() => _cartRef.snapshots();

  /// Add a product to the cart.
  /// If the same product+size already exists, increment quantity.
  Future<void> addToCart(Map<String, dynamic> product, String docId) async {
    final existing = await _cartRef.doc(docId).get();
    if (existing.exists) {
      await _cartRef.doc(docId).update({
        'quantity': FieldValue.increment(1),
      });
    } else {
      await _cartRef.doc(docId).set({
        ...product,
        'quantity': 1,
      });
    }
  }

  /// Remove a single item from the cart.
  Future<void> removeFromCart(String docId) async {
    await _cartRef.doc(docId).delete();
  }

  /// Update the quantity of a cart item.
  /// Auto-deletes the item if quantity drops to 0 or below.
  Future<void> updateQuantity(String docId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(docId);
    } else {
      await _cartRef.doc(docId).update({'quantity': quantity});
    }
  }

  /// Clear the entire cart (used after checkout).
  Future<void> clearCart() async {
    final snapshot = await _cartRef.get();
    final batch = _db.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
