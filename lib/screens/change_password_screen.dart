import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_theme.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _loading = false;
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        _showSnack('No user is currently signed in.', isError: true);
        setState(() => _loading = false);
        return;
      }

      // Re-authenticate the user with their current password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: _currentCtrl.text.trim(),
      );
      await user.reauthenticateWithCredential(credential);

      // Update the password
      await user.updatePassword(_newCtrl.text.trim());

      if (!mounted) return;
      _showSnack('Password changed successfully!', isError: false);

      // Clear the fields
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();

      // Navigate back after a short delay
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'wrong-password':
          msg = 'Your current password is incorrect.';
          break;
        case 'weak-password':
          msg = 'New password is too weak. Use at least 6 characters.';
          break;
        case 'requires-recent-login':
          msg = 'Session expired. Please log out and log in again.';
          break;
        case 'too-many-requests':
          msg = 'Too many attempts. Please try again later.';
          break;
        default:
          msg = e.message ?? 'An error occurred. Please try again.';
      }
      _showSnack(msg, isError: true);
    } catch (e) {
      // Handle the generic error (e.g. wrong-password comes as a generic error in some SDK versions)
      String errMsg = e.toString();
      if (errMsg.contains('wrong-password') || errMsg.contains('INVALID_LOGIN_CREDENTIALS') || errMsg.contains('invalid-credential')) {
        errMsg = 'Your current password is incorrect.';
      } else if (errMsg.contains('weak-password')) {
        errMsg = 'New password is too weak. Use at least 6 characters.';
      } else if (errMsg.contains('requires-recent-login')) {
        errMsg = 'Session expired. Please log out and log in again.';
      } else if (errMsg.contains('too-many-requests')) {
        errMsg = 'Too many attempts. Please try again later.';
      }
      _showSnack(errMsg, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: isError ? Colors.red.shade700 : AppColors.tealMid,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CHANGE PASSWORD')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header illustration
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.tealDeep, AppColors.tealMid],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.tealMid.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.lock_reset_rounded,
                      size: 40, color: AppColors.tealPale),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text('Update Your Password',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Enter your current password and choose a new one',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textMid.withValues(alpha: 0.7)),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),

              // Current Password
              _label('Current Password'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _currentCtrl,
                obscureText: !_showCurrent,
                decoration: InputDecoration(
                  hintText: 'Enter current password',
                  hintStyle: TextStyle(
                      color: AppColors.textMid.withValues(alpha: 0.4), fontSize: 13),
                  prefixIcon:
                      const Icon(Icons.lock_outline, color: AppColors.textMid),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _showCurrent ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.textMid,
                        size: 20),
                    onPressed: () =>
                        setState(() => _showCurrent = !_showCurrent),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter your current password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // New Password
              _label('New Password'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _newCtrl,
                obscureText: !_showNew,
                decoration: InputDecoration(
                  hintText: 'Enter new password (min 6 characters)',
                  hintStyle: TextStyle(
                      color: AppColors.textMid.withValues(alpha: 0.4), fontSize: 13),
                  prefixIcon: const Icon(Icons.lock_reset, color: AppColors.textMid),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _showNew ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.textMid,
                        size: 20),
                    onPressed: () => setState(() => _showNew = !_showNew),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a new password';
                  }
                  if (v.trim().length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  if (v.trim() == _currentCtrl.text.trim()) {
                    return 'New password must be different from current';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Confirm New Password
              _label('Confirm New Password'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _confirmCtrl,
                obscureText: !_showConfirm,
                decoration: InputDecoration(
                  hintText: 'Re-enter new password',
                  hintStyle: TextStyle(
                      color: AppColors.textMid.withValues(alpha: 0.4), fontSize: 13),
                  prefixIcon:
                      const Icon(Icons.check_circle_outline, color: AppColors.textMid),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _showConfirm ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.textMid,
                        size: 20),
                    onPressed: () =>
                        setState(() => _showConfirm = !_showConfirm),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please confirm your new password';
                  }
                  if (v.trim() != _newCtrl.text.trim()) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Password requirements hint
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.tealFaint,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.tealBright.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: AppColors.tealNormal),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Password must be at least 6 characters long. Use a mix of letters, numbers, and symbols for a stronger password.',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppColors.tealDark,
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _changePassword,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.tealMid,
                    disabledBackgroundColor:
                        AppColors.tealMid.withValues(alpha: 0.5),
                  ),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('UPDATE PASSWORD',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                              fontSize: 13,
                              color: AppColors.tealPale)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
          letterSpacing: 0.3));
}
