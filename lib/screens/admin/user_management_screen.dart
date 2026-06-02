import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class AdminUserManagementScreen extends StatelessWidget {
  const AdminUserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('USER MANAGEMENT')),
      body: StreamBuilder<List<UserModel>>(
        stream: firestore.getAllUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('No users found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.tealPale,
                    child: Text(user.name[0].toUpperCase(), style: const TextStyle(color: AppColors.tealDeep)),
                  ),
                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.email, style: const TextStyle(fontSize: 12)),
                      if (user.customerId.isNotEmpty)
                        Text(user.customerId, style: const TextStyle(
                          fontSize: 10, color: AppColors.rcMid, fontWeight: FontWeight.bold, letterSpacing: 1
                        )),
                    ],
                  ),
                  trailing: user.isAdmin 
                    ? const Chip(label: Text('Admin', style: TextStyle(fontSize: 10, color: Colors.white)), backgroundColor: AppColors.rcDark)
                    : const Text('Customer', style: TextStyle(fontSize: 12)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
