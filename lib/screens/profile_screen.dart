import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    final String displayName = u != null && u.name.isNotEmpty
        ? u.name
        : (u?.email.isNotEmpty == true ? u!.email.split('@')[0] : 'User');
    final String initStr = displayName
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join();
    final String initials = initStr.isNotEmpty ? initStr : 'US';
    final orders = context.watch<OrdersProvider>().orders;
    final wishCount = context.watch<WishlistProvider>().itemIds.length;

    return Scaffold(
      body: Column(children: [
        Container(
            padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                bottom: 24,
                left: 20,
                right: 20),
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.tealDeep, AppColors.tealMid])),
            child: Column(children: [
              Row(children: [
                Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [AppColors.rcDark, AppColors.rcNormal]),
                        border: Border.all(color: AppColors.rcMid, width: 2.5),
                        image: u?.profileImageUrl != null
                            ? DecorationImage(
                                image: getProfileImageProvider(
                                    u!.profileImageUrl!),
                                fit: BoxFit.cover)
                            : null),
                    child: u?.profileImageUrl == null
                        ? Center(
                            child: Text(initials.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white)))
                        : null),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(displayName,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.tealPale)),
                      Text(u?.email ?? '',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textLight)),
                      if (u?.phone.isNotEmpty == true)
                        Text(u!.phone,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textLight))
                    ])),
                IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.tealPale),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/edit-profile')),
              ]),
              const SizedBox(height: 14),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                      color: AppColors.tealBright.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.tealBright.withValues(alpha: 0.25))),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _stat('${orders.length}', 'ORDERS'),
                        Container(
                            width: 1,
                            height: 32,
                            color:
                                AppColors.tealBright.withValues(alpha: 0.25)),
                        _stat('$wishCount', 'WISHLIST'),
                        Container(
                            width: 1,
                            height: 32,
                            color:
                                AppColors.tealBright.withValues(alpha: 0.25)),
                        _stat('ELITE', 'TIER'),
                      ])),
              const SizedBox(height: 10),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
                  decoration: BoxDecoration(
                      color: AppColors.tealBright.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.tealBright.withValues(alpha: 0.25))),
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('✦ ',
                            style: TextStyle(
                                color: AppColors.tealPale, fontSize: 14)),
                        Text('ELITE MEMBER',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.tealPale,
                                letterSpacing: 2))
                      ])),
            ])),
        Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [
          const SizedBox(height: 8),
          _t(context, Icons.shopping_bag_outlined, 'My Orders',
              () => Navigator.pushNamed(context, '/orders')),
          _t(context, Icons.favorite_border, 'Wishlist',
              () => Navigator.pushNamed(context, '/wishlist')),
          if (u?.isAdmin == true) ...[
            const Divider(height: 1),
            _t(context, Icons.admin_panel_settings_outlined, 'Admin Dashboard',
                () => Navigator.pushNamed(context, '/admin-dashboard')),
          ],
          const Divider(height: 1),
          _t(context, Icons.notifications_outlined, 'Notifications',
              () => Navigator.pushNamed(context, '/notifications')),
          _t(context, Icons.location_on_outlined, 'Delivery Addresses',
              () => Navigator.pushNamed(context, '/delivery-addresses')),
          _t(context, Icons.person_outline, 'Edit Profile',
              () => Navigator.pushNamed(context, '/edit-profile')),
          _t(context, Icons.lock_outline, 'Change Password',
              () => Navigator.pushNamed(context, '/change-password')),
          _t(context, Icons.help_outline, 'Help & Support',
              () => Navigator.pushNamed(context, '/help-support')),
          const Divider(height: 1),
          _t(context, Icons.logout, 'Logout', () {
            auth.logout();
            Navigator.pushReplacementNamed(context, '/login');
          }, red: true),
        ])),
      ]),
      bottomNavigationBar: const AppBottomNav(current: 3),
    );
  }

  Widget _stat(String val, String lbl) => Column(children: [
        Text(val,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.tealPale)),
        Text(lbl,
            style: const TextStyle(
                fontSize: 9, color: AppColors.textLight, letterSpacing: 0.5)),
      ]);

  Widget _t(BuildContext ctx, IconData ic, String lbl, VoidCallback fn,
          {bool red = false}) =>
      ListTile(
          leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: red ? const Color(0xFFFFEBEE) : AppColors.tealFaint,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(ic,
                  size: 20, color: red ? Colors.red : AppColors.tealNormal)),
          title: Text(lbl,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: red ? Colors.red : AppColors.textDark)),
          trailing: red
              ? null
              : const Icon(Icons.chevron_right, color: AppColors.ivoryDeep),
          onTap: fn);
}
