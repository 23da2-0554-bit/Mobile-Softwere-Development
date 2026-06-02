// lib/services/order_service.dart
// Handles order placement and order history retrieval from Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  /// Place a new order.
  Future<void> placeOrder({
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required String deliveryAddress,
    required String deliveryName,
    required String deliveryCity,
    required String phone,
    required String paymentMethod,
  }) async {
    await _db.collection('orders').add({
      'userId': _userId,
      'items': items,
      'totalAmount': totalAmount,
      'deliveryName': deliveryName,
      'deliveryAddress': deliveryAddress,
      'deliveryCity': deliveryCity,
      'phone': phone,
      'paymentMethod': paymentMethod,
      'status': 'Processing',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get order history for the current user (most recent first).
  Stream<QuerySnapshot> getOrderHistory() {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
