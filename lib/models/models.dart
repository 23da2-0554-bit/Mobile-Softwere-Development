// lib/models/models.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id, name, description, category, imageUrl;
  final double price, rating;
  final List<String> sizes, colors;
  final bool isFeatured;
  final int stock, reviews;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.sizes,
    required this.colors,
    this.rating = 4.8,
    this.isFeatured = false,
    this.stock = 10,
    this.reviews = 0,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      rating: (data['rating'] ?? 0).toDouble(),
      isFeatured: data['isFeatured'] ?? false,
      stock: data['stock'] ?? 0,
      reviews: data['reviews'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'price': price,
      'sizes': sizes,
      'colors': colors,
      'rating': rating,
      'isFeatured': isFeatured,
      'stock': stock,
      'reviews': reviews,
    };
  }
}

class CategoryModel {
  final String id, name;
  final String? imageUrl;

  const CategoryModel({required this.id, required this.name, this.imageUrl});

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }
}

class CartItemModel {
  final String productId, name, imageUrl;
  final double price;
  String selectedSize;
  int quantity;

  CartItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.selectedSize,
    this.quantity = 1,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map, String docId) {
    return CartItemModel(
      productId: map['productId'] ?? docId,
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      selectedSize: map['selectedSize'] ?? '',
      quantity: map['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'selectedSize': selectedSize,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final String id, userId, status, deliveryName,
      deliveryAddress, deliveryCity, phone, paymentMethod;
  final List<CartItemModel> items;
  final double total;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.deliveryName,
    required this.deliveryAddress,
    required this.deliveryCity,
    required this.phone,
    required this.items,
    required this.total,
    required this.createdAt,
    this.paymentMethod = 'Card',
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    var itemsList = data['items'] as List? ?? [];
    
    DateTime parseDate(dynamic date) {
      if (date is Timestamp) return date.toDate();
      if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
      return DateTime.now();
    }

    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      status: data['status'] ?? '',
      deliveryName: data['deliveryName'] ?? '',
      deliveryAddress: data['deliveryAddress'] ?? '',
      deliveryCity: data['deliveryCity'] ?? '',
      phone: data['phone'] ?? '',
      paymentMethod: data['paymentMethod'] ?? 'Card',
      total: (data['totalAmount'] ?? data['total'] ?? 0).toDouble(),
      createdAt: parseDate(data['createdAt']),
      items: itemsList.map((i) => CartItemModel.fromMap(Map<String, dynamic>.from(i), i['productId'] ?? '')).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'status': status,
      'deliveryName': deliveryName,
      'deliveryAddress': deliveryAddress,
      'deliveryCity': deliveryCity,
      'phone': phone,
      'paymentMethod': paymentMethod,
      'totalAmount': total, // updated to match user's screenshot
      'createdAt': Timestamp.fromDate(createdAt),
      'items': items.map((i) => i.toMap()).toList(),
    };
  }
}

class NotificationModel {
  final String id, title, body;
  final DateTime createdAt;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }
}

class UserModel {
  String name, email, phone, address, customerId;
  bool isAdmin;
  String? profileImageUrl;

  UserModel({
    required this.name,
    required this.email,
    this.phone = '',
    this.address = '',
    this.customerId = '',
    this.isAdmin = false,
    this.profileImageUrl,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      customerId: data['customerId'] ?? '',
      isAdmin: data['isAdmin'] ?? false,
      profileImageUrl: data['profileImageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'customerId': customerId,
      'isAdmin': isAdmin,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

class AddressModel {
  final String id;
  final String name;
  final String addressLine;
  final String city;
  final String phone;
  final String label; // Home, Work, etc.
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.addressLine,
    required this.city,
    required this.phone,
    required this.label,
    required this.isDefault,
  });

  factory AddressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AddressModel(
      id: doc.id,
      name: data['name'] ?? '',
      addressLine: data['addressLine'] ?? '',
      city: data['city'] ?? '',
      phone: data['phone'] ?? '',
      label: data['label'] ?? 'Home',
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'addressLine': addressLine,
      'city': city,
      'phone': phone,
      'label': label,
      'isDefault': isDefault,
    };
  }
}

// ── 12 Built-in Products with real Unsplash images ─────────
class AppProducts {
  static const List<ProductModel> all = [
    ProductModel(
      id: 'p1',
      name: 'Maroon Silk Maxi Gown',
      description: 'A breathtaking maroon silk-blend maxi gown with rose copper hand-embroidered neckline. Flowing silhouette, premium fabric, crafted for the woman who commands elegance.',
      category: 'Gowns',
      imageUrl: 'https://images.unsplash.com/photo-1612336307429-8a898d10e223?w=800&q=80&auto=format&fit=crop',
      price: 3500,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Maroon', 'Ivory', 'Rose Copper'],
      rating: 4.9, isFeatured: true, stock: 12, reviews: 68,
    ),

    ProductModel(
      id: 'p3',
      name: 'Champagne Silk Abaya',
      description: 'Luxurious champagne abaya with delicate teal embroidery at the hemline and cuffs. The perfect fusion of modest elegance and contemporary luxury.',
      category: 'Abayas',
      imageUrl: 'https://images.unsplash.com/photo-1585487000160-6ebcfceb0d03?w=800&q=80&auto=format&fit=crop',
      price: 5200,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Champagne', 'Ivory', 'Teal'],
      rating: 4.9, isFeatured: true, stock: 14, reviews: 82,
    ),
    ProductModel(
      id: 'p4',
      name: 'Teal Kaftan Gown',
      description: 'Opulent teal kaftan with intricate rose copper thread embroidery throughout. A statement of pure luxury for festive and formal occasions.',
      category: 'Abayas',
      imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=600&q=80&auto=format&fit=crop',
      price: 6800,
      sizes: ['M', 'L', 'XL'],
      colors: ['Teal', 'Rose Copper'],
      rating: 5.0, isFeatured: true, stock: 7, reviews: 36,
    ),
    ProductModel(
      id: 'p5',
      name: 'Deep Teal Evening Gown',
      description: 'Floor-sweeping deep teal evening gown with dramatic open back and rose copper clasp. Handcrafted for the modern woman of distinction.',
      category: 'Gowns',
      imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=800&q=80&auto=format&fit=crop',
      price: 8500,
      sizes: ['XS', 'S', 'M', 'L'],
      colors: ['Deep Teal', 'Ivory'],
      rating: 5.0, isFeatured: true, stock: 5, reviews: 55,
    ),
    ProductModel(
      id: 'p6',
      name: 'Ivory Lace Blouse',
      description: 'Delicate ivory lace blouse with rose copper pearl buttons and scalloped hemline. Versatile luxury that elevates every wardrobe.',
      category: 'Tops',
      imageUrl: 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?w=800&q=80&auto=format&fit=crop',
      price: 1800,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Ivory', 'Pearl', 'Champagne'],
      rating: 4.7, isFeatured: false, stock: 22, reviews: 31,
    ),

    ProductModel(
      id: 'p8',
      name: 'Copper Stiletto Heels',
      description: 'Sleek rose copper stiletto heels with teal velvet ankle strap and cushioned insole. The finishing touch for extraordinary ensembles.',
      category: 'Footwear',
      imageUrl: 'https://images.unsplash.com/photo-1596702994230-a00ef6a26240?w=800&q=80&auto=format&fit=crop',
      price: 4100,
      sizes: ['36', '37', '38', '39', '40', '41'],
      colors: ['Rose Copper', 'Teal'],
      rating: 4.6, isFeatured: false, stock: 16, reviews: 24,
    ),
    ProductModel(
      id: 'p9',
      name: 'Teal & Pearl Earrings',
      description: 'South Sea pearl drop earrings with 18k rose copper gold plated posts and teal gemstone accents. Timeless artisan pieces.',
      category: 'Accessories',
      imageUrl: 'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?w=600&q=80&auto=format&fit=crop',
      price: 1500,
      sizes: ['One Size'],
      colors: ['Teal/Pearl'],
      rating: 4.9, isFeatured: false, stock: 28, reviews: 49,
    ),

    ProductModel(
      id: 'p11',
      name: 'Copper Abaya Dress',
      description: 'A breathtaking rose copper abaya with flowing teal floral embroidery. Subtle luxury in every stitch for the modern connoisseur.',
      category: 'Abayas',
      imageUrl: 'https://images.unsplash.com/photo-1605763240000-7e93b172d754?w=800&q=80&auto=format&fit=crop',
      price: 4800,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Rose Copper', 'Teal'],
      rating: 4.7, isFeatured: false, stock: 10, reviews: 27,
    ),
    ProductModel(
      id: 'p12',
      name: 'Teal Velvet Handbag',
      description: 'Structured deep teal velvet handbag with rose copper chain strap and hardware. Crafted from premium materials for the luxury fashion enthusiast.',
      category: 'Accessories',
      imageUrl: 'https://images.unsplash.com/photo-1583175712615-5773bc529f4f?w=800&q=80&auto=format&fit=crop',
      price: 3200,
      sizes: ['One Size'],
      colors: ['Deep Teal', 'Rose Copper'],
      rating: 4.8, isFeatured: false, stock: 8, reviews: 33,
    ),
    // ── Shararas ────────────────────────────────────────────
    ProductModel(
      id: 'p13',
      name: 'Ivory Pearl Sharara Set',
      description: 'Ethereal ivory sharara set with pearl-embellished kurta and wide-flare pants. Hand-finished with delicate teal threadwork at the hemline — the perfect bridal fusion piece.',
      category: 'Shararas',
      imageUrl: 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=800&q=80&auto=format&fit=crop',
      price: 7800,
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Ivory', 'Pearl White', 'Champagne'],
      rating: 4.9, isFeatured: true, stock: 10, reviews: 54,
    ),
    ProductModel(
      id: 'p14',
      name: 'Teal Embroidered Sharara',
      description: 'Opulent deep teal sharara with rose copper zari embroidery on the kurta and flared palazzo pants. A statement ensemble for festive celebrations and formal events.',
      category: 'Shararas',
      imageUrl: 'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?w=800&q=80&auto=format&fit=crop',
      price: 9500,
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Teal', 'Rose Copper', 'Gold'],
      rating: 5.0, isFeatured: true, stock: 7, reviews: 38,
    ),
    ProductModel(
      id: 'p15',
      name: 'Rose Copper Sharara Suit',
      description: 'Luxurious rose copper silk sharara suit with sheer dupatta and hand-block printed motifs. Effortlessly chic for weddings, Eid, and cultural occasions.',
      category: 'Shararas',
      imageUrl: 'https://images.unsplash.com/photo-1585386959984-a4155224a1ad?w=800&q=80&auto=format&fit=crop',
      price: 6200,
      sizes: ['XS', 'S', 'M', 'L'],
      colors: ['Rose Copper', 'Blush', 'Ivory'],
      rating: 4.8, isFeatured: false, stock: 14, reviews: 41,
    ),
    ProductModel(
      id: 'p16',
      name: 'Midnight Sharara Ensemble',
      description: 'Deep midnight teal sharara ensemble with geometric rose copper embroidery and trailing dupatta. A breathtaking choice for formal dinners and soirées.',
      category: 'Shararas',
      imageUrl: 'https://images.unsplash.com/photo-1562137369-1a1a0bc66744?w=800&q=80&auto=format&fit=crop',
      price: 11200,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Midnight Teal', 'Rose Copper'],
      rating: 4.9, isFeatured: false, stock: 5, reviews: 29,
    ),
  ];

  static List<ProductModel> byCategory(String cat) {
    final list = cat == 'All' ? all : all.where((p) => p.category == cat).toList();
    return list.where((p) => p.imageUrl.isNotEmpty).toList();
  }

  static List<ProductModel> get featured =>
      all.where((p) => p.isFeatured && p.imageUrl.isNotEmpty).toList();
}

class AppCategories {
  static const List<CategoryModel> all = [
    // Each category uses a UNIQUE photo — none shared with any product image
    CategoryModel(id: 'c1', name: 'Gowns',       imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&q=80'),
    CategoryModel(id: 'c2', name: 'Abayas',      imageUrl: 'https://images.unsplash.com/photo-1544441893-675973e31985?w=400&q=80'),
    CategoryModel(id: 'c3', name: 'Shararas',    imageUrl: 'https://images.unsplash.com/photo-1612432936-bf36b420dcec?w=400&q=80'),
    CategoryModel(id: 'c4', name: 'Tops',        imageUrl: 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?w=400&q=80'),
    CategoryModel(id: 'c5', name: 'Accessories', imageUrl: 'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=400&q=80'),
    CategoryModel(id: 'c6', name: 'Footwear',    imageUrl: 'https://images.unsplash.com/photo-1560769629-975ec94e6a86?w=400&q=80'),
  ];
}
