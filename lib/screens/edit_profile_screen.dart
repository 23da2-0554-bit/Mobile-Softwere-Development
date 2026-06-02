import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override State<EditProfileScreen> createState() => _EPState();
}
class _EPState extends State<EditProfileScreen> {
  late TextEditingController _n, _ph, _ad;
  bool _sv = false;
  bool _pickingImage = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user;
    _n  = TextEditingController(text: u?.name ?? '');
    _ph = TextEditingController(text: u?.phone ?? '');
    _ad = TextEditingController(text: u?.address ?? '');
  }
  @override void dispose() { _n.dispose(); _ph.dispose(); _ad.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _sv = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    context.read<AuthProvider>().updateProfile(_n.text.trim(), _ph.text.trim(), _ad.text.trim());
    setState(() => _sv = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated!')));
      Navigator.pop(context);
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Change Profile Photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.tealFaint,
                child: Icon(Icons.camera_alt, color: AppColors.tealNormal)),
              title: const Text('Take Photo'),
              onTap: () { Navigator.pop(context); _pickAndUploadImage(ImageSource.camera); },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.tealFaint,
                child: Icon(Icons.photo_library, color: AppColors.tealNormal)),
              title: const Text('Choose from Gallery'),
              onTap: () { Navigator.pop(context); _pickAndUploadImage(ImageSource.gallery); },
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final user = context.read<AuthProvider>().user;
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (user == null || firebaseUser == null) return;
    
    setState(() => _pickingImage = true);
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source, 
        imageQuality: 50,
        maxWidth: 200,
        maxHeight: 200,
      );
      
      if (image == null) {
        if (mounted) setState(() => _pickingImage = false);
        return;
      }

      String profileUrl;
      try {
        // Attempt Firebase Storage Upload
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('users/profile_images/${firebaseUser.uid}.jpg');
            
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          await storageRef.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
        } else {
          await storageRef.putFile(File(image.path));
        }
        profileUrl = await storageRef.getDownloadURL();
      } catch (storageError) {
        debugPrint('Firebase Storage failed, falling back to Base64: $storageError');
        // Re-pick at lower quality for base64 to stay under Firestore 1MB limit
        final bytes = await image.readAsBytes();
        // If the image is too large (>700KB), it won't fit in Firestore
        if (bytes.length > 700000) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Image too large. Please choose a smaller photo.')),
            );
            setState(() => _pickingImage = false);
          }
          return;
        }
        final base64String = base64Encode(bytes);
        profileUrl = 'data:image/jpeg;base64,$base64String';
      }
      
      if (!mounted) return;
      await context.read<AuthProvider>().updateProfileImage(profileUrl);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated!')),
        );
      }
    } catch (e) {
      debugPrint('Image pick/upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update photo: ${e.toString().length > 60 ? e.toString().substring(0, 60) : e}')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user;
    final init = u?.name.trim().split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '').take(2).join() ?? 'FA';
    return Scaffold(
      appBar: AppBar(title: const Text('EDIT PROFILE')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
        const SizedBox(height: 8),
        Container(width: 92, height: 92,
          decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [AppColors.rcDark, AppColors.rcNormal]),
              image: u?.profileImageUrl != null
                  ? DecorationImage(image: getProfileImageProvider(u!.profileImageUrl!), fit: BoxFit.cover)
                  : null),
          child: u?.profileImageUrl == null ? Center(child: Text(init.toUpperCase(), style: const TextStyle(
              fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white))) : null),
        const SizedBox(height: 6),
        _pickingImage 
            ? const Padding(padding: EdgeInsets.all(12.0), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.rcDark)))
            : TextButton.icon(onPressed: _showImageSourceSheet,
              icon: const Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.rcDark),
              label: const Text('Change Photo', style: TextStyle(color: AppColors.rcDark, fontWeight: FontWeight.w600))),
        const SizedBox(height: 18),
        TextField(controller: _n, decoration: const InputDecoration(
            labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 14),
        TextField(readOnly: true,
          decoration: InputDecoration(
            labelText: 'Email (cannot change)', hintText: u?.email ?? '',
            prefixIcon: const Icon(Icons.email_outlined),
            filled: true, fillColor: const Color(0xFFF5F5F5),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300)))),
        const SizedBox(height: 14),
        TextField(controller: _ph, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 14),
        TextField(controller: _ad, decoration: const InputDecoration(
            labelText: 'Delivery Address', prefixIcon: Icon(Icons.location_on_outlined))),
        const SizedBox(height: 30),
        PrimaryBtn(label: 'SAVE CHANGES', onTap: _save, loading: _sv),
      ])),
    );
  }
}
