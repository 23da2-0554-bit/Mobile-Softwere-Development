// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'models/providers.dart';
import 'utils/app_theme.dart';
import 'screens/screens.dart';

import 'models/models.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Seed the database only if empty
  final firestoreService = FirestoreService();
  if (!await firestoreService.productsExist()) {
    await firestoreService.seedProducts(AppProducts.all); 
    await firestoreService.seedCategories(AppCategories.all);
  }
  
  runApp(const AsfaFashionApp());
}

class AsfaFashionApp extends StatelessWidget {
  const AsfaFashionApp({super.key});

      @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
          ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ],
        child: MaterialApp(
          title: 'Asfa Fashion',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          initialRoute: '/splash',
          routes: {
            '/splash': (_) => const SplashScreen(),
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const HomeScreen(),
            '/categories': (_) => const CategoryScreen(),
            '/products': (_) => const ProductListScreen(),
            '/product-detail': (_) => const ProductDetailScreen(),
            '/cart': (_) => const CartScreen(),
            '/checkout': (_) => const CheckoutScreen(),
            '/orders': (_) => const OrderHistoryScreen(),
            '/wishlist': (_) => const WishlistScreen(),
            '/notifications': (_) => const NotificationsScreen(),
            '/profile': (_) => const ProfileScreen(),
            '/edit-profile': (_) => const EditProfileScreen(),
            '/change-password': (_) => const ChangePasswordScreen(),
            '/forgot-password': (_) => const ForgotPasswordScreen(),
            '/help-support': (_) => const HelpSupportScreen(),
            '/delivery-addresses': (_) => const DeliveryAddressesScreen(),
            '/admin-dashboard': (_) => const AdminDashboardScreen(),
            '/admin-products': (_) => const ProductManagementScreen(),
            '/admin-orders': (_) => const AdminOrderManagementScreen(),
            '/admin-users': (_) => const AdminUserManagementScreen(),
          },
        ),
      );
}
