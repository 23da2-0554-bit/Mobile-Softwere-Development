import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import '../services/firestore_service.dart';

// ── Auth Provider ─────────────────────────────────────────────
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String _error = '';
  bool _loggedIn = false;
  bool _initialized = false;

  final FirestoreService _firestore = FirestoreService();

  UserModel? get user          => _user;
  bool   get isLoggedIn        => _loggedIn;
  bool   get loading           => _loading;
  String get error             => _error;
  bool   get isInitialized     => _initialized;

  AuthProvider() {
    FirebaseAuth.instance.authStateChanges().listen((User? firebaseUser) async {
      try {
        if (firebaseUser != null) {
          _loggedIn = true;
          UserModel? dbUser = await _firestore.getUserProfile(firebaseUser.uid);
          if (dbUser != null) {
            _user = dbUser;
          } else {
            // If this is a new user, generate a unique Customer ID
            final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
            int userCount = usersSnapshot.docs.length;
            String customerId = 'ASFA-${1000 + userCount + 1}';
            
            _user = UserModel(
              name: firebaseUser.displayName ?? 'User',
              email: firebaseUser.email ?? '',
              phone: firebaseUser.phoneNumber ?? '',
              customerId: customerId,
              isAdmin: userCount == 0, // Auto-admin for the very first user
            );
            await _firestore.saveUserProfile(firebaseUser.uid, _user!);
            debugPrint('User initialized in Firestore. ID: $customerId, Admin: ${userCount == 0}');
          }
        } else {
          _loggedIn = false;
          _user = null;
        }
      } catch (e) {
        debugPrint('Error loading user profile: $e');
        _loggedIn = false;
        _user = null;
      } finally {
        _initialized = true;
        notifyListeners();
      }
    });
  }

  Future<bool> login(String email, String password) async {
    _loading = true; _error = ''; notifyListeners();
    try {
      if (email.isEmpty || password.length < 6) {
        _error = 'Invalid email or password (min 6 chars)';
        _loading = false; notifyListeners(); return false;
      }
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _loading = false; notifyListeners(); return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'An error occurred during login';
      _loading = false; notifyListeners(); return false;
    } catch (e) {
      _error = e.toString();
      _loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register(String name, String email, String pw, String phone) async {
    _loading = true; _error = ''; notifyListeners();
    try {
      if (name.isEmpty || email.isEmpty || pw.length < 6) {
        _error = 'Please fill all fields correctly';
        _loading = false; notifyListeners(); return false;
      }
      UserCredential credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pw,
      );
      await credential.user?.updateDisplayName(name);
      
      UserModel newUser = UserModel(
        name: name, 
        email: email, 
        phone: phone,
        customerId: 'ASFA-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}',
      );
      await _firestore.saveUserProfile(credential.user!.uid, newUser);
      
      _loading = false; notifyListeners(); return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'An error occurred during registration';
      _loading = false; notifyListeners(); return false;
    } catch (e) {
      _error = e.toString();
      _loading = false; notifyListeners(); return false;
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> updateProfile(String name, String phone, String address) async {
    if (_user == null || FirebaseAuth.instance.currentUser == null) return;
    _user!.name = name; _user!.phone = phone; _user!.address = address;
    await _firestore.saveUserProfile(FirebaseAuth.instance.currentUser!.uid, _user!);
    notifyListeners();
  }

  Future<void> updateProfileImage(String url) async {
    if (_user == null || FirebaseAuth.instance.currentUser == null) return;
    _user!.profileImageUrl = url;
    // Use targeted field update instead of full doc save to avoid overwriting createdAt
    // and to reduce payload size (important for base64 images)
    await _firestore.updateUserProfile(
      FirebaseAuth.instance.currentUser!.uid,
      {'profileImageUrl': url},
    );
    notifyListeners();
  }
}

// ── Product Provider ───────────────────────────────────────────
class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  List<ProductModel> _products = [];
  StreamSubscription? _sub;

  List<ProductModel> get all => _products;
  List<ProductModel> get featured => _products.where((p) => p.isFeatured && p.imageUrl.isNotEmpty).toList();

  ProductProvider() {
    _sub = _firestore.getProductsStream().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  List<ProductModel> byCategory(String cat) {
    final list = cat == 'All' ? _products : _products.where((p) => p.category == cat).toList();
    return list.where((p) => p.imageUrl.isNotEmpty).toList();
  }

  Future<void> addProduct(ProductModel p) async {
    await _firestore.addProduct(p);
  }

  Future<void> updateProduct(ProductModel p) async {
    await _firestore.updateProduct(p);
  }

  Future<void> deleteProduct(String id) async {
    await _firestore.deleteProduct(id);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── Cart Provider ─────────────────────────────────────────────
class CartProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  List<CartItemModel> _items = [];
  StreamSubscription? _sub;

  List<CartItemModel> get items => _items;
  int    get count    => _items.fold(0, (s, i) => s + i.quantity);
  double get subtotal => _items.fold(0, (s, i) => s + i.price * i.quantity);
  double get delivery => _items.isEmpty ? 0 : 300;
  double get total    => subtotal + delivery;

  CartProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _sub?.cancel();
      if (user != null) {
        _sub = _firestore.getCartStream(user.uid).listen((items) {
          _items = items;
          notifyListeners();
        });
      } else {
        _items = [];
        notifyListeners();
      }
    });
  }

  Future<void> add(ProductModel p, String size) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final existing = _items.where((i) => i.productId == p.id && i.selectedSize == size).toList();
    if (existing.isNotEmpty) {
      final item = existing.first;
      final docId = '${item.productId}_${item.selectedSize}';
      await _firestore.updateCartQty(uid, docId, item.quantity + 1);
    } else {
      final newItem = CartItemModel(
        productId: p.id, name: p.name,
        imageUrl: p.imageUrl, price: p.price, selectedSize: size,
      );
      await _firestore.addToCart(uid, newItem);
    }
  }

  Future<void> remove(String id, String size) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _firestore.removeFromCart(uid, '${id}_$size');
  }

  Future<void> updateQty(String id, String size, int delta) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    
    final existing = _items.where((i) => i.productId == id && i.selectedSize == size).toList();
    if (existing.isNotEmpty) {
      final item = existing.first;
      final newQty = item.quantity + delta;
      await _firestore.updateCartQty(uid, '${id}_$size', newQty);
    }
  }

  Future<void> clear() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _firestore.clearCart(uid);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── Wishlist Provider ─────────────────────────────────────────
class WishlistProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  List<String> _itemIds = [];
  StreamSubscription? _sub;

  List<String> get itemIds => _itemIds;
  bool has(String id) => _itemIds.contains(id);

  WishlistProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _sub?.cancel();
      if (user != null) {
        _sub = _firestore.getWishlistStream(user.uid).listen((ids) {
          _itemIds = ids;
          notifyListeners();
        });
      } else {
        _itemIds = [];
        notifyListeners();
      }
    });
  }

  Future<void> toggle(ProductModel p) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _firestore.toggleWishlist(uid, p.id, !has(p.id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

// ── Orders Provider ───────────────────────────────────────────
class OrdersProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();
  List<OrderModel> _orders = [];
  StreamSubscription? _sub;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  OrdersProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _sub?.cancel();
      if (user != null) {
        _sub = _firestore.getOrdersStream(user.uid).listen((ordersList) {
          _orders = ordersList;
          notifyListeners();
        });
      } else {
        _orders = [];
        notifyListeners();
      }
    });
  }

  Future<void> placeOrder({
    required List<CartItemModel> items,
    required double total,
    required String name,
    required String address,
    required String city,
    required String phone,
    required String payment,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final newOrder = OrderModel(
      id: 'AF-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: uid,
      status: 'Processing',
      deliveryName: name,
      deliveryAddress: address,
      deliveryCity: city,
      phone: phone,
      items: List.from(items),
      total: total,
      paymentMethod: payment,
      createdAt: DateTime.now(),
    );

    await _firestore.placeOrder(newOrder);
    await _firestore.clearCart(uid); // Also clear the cart upon placing the order
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
