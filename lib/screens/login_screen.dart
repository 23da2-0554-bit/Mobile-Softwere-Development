import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginState();
}
class _LoginState extends State<LoginScreen> {
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _obs = true;
  @override void dispose() { _e.dispose(); _p.dispose(); super.dispose(); }

  Future<void> _login() async {
    final ok = await context.read<AuthProvider>().login(_e.text.trim(), _p.text);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.ivory, AppColors.ivoryMid])),
        child: SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            const SizedBox(height: 20),
            Container(width: 70, height: 70,
              decoration: const BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(colors: [AppColors.tealDeep, AppColors.tealMid])),
              child: const Center(child: Text('✦',
                  style: TextStyle(fontSize: 28, color: AppColors.tealPale)))),
            const SizedBox(height: 12),
            const Text('ASFA FASHION', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w900,
              color: AppColors.tealDark, letterSpacing: 3)),
            const Text('LUXURY STORE', style: TextStyle(
              fontSize: 10, color: AppColors.textMid, letterSpacing: 4)),
            const SizedBox(height: 10), const TealDivider(), const SizedBox(height: 18),
            const Text('WELCOME BACK', style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800,
              color: AppColors.tealDark, letterSpacing: 2)),
            const SizedBox(height: 4),
            const Text('Sign in to your luxury account',
                style: TextStyle(color: AppColors.textMid, fontSize: 13)),
            const SizedBox(height: 26),
            if (auth.error.isNotEmpty) ErrBanner(msg: auth.error),
            TextField(controller: _e, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined))),
            const SizedBox(height: 14),
            TextField(controller: _p, obscureText: _obs,
              decoration: InputDecoration(labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obs ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obs = !_obs)))),
            Align(alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                child: const Text('Forgot Password?',
                    style: TextStyle(color: AppColors.rcDark, fontWeight: FontWeight.w700)))),
            PrimaryBtn(label: 'SIGN IN  ✦', onTap: _login, loading: auth.loading),
            const SizedBox(height: 12),
            OutlineBtn(label: 'CREATE ACCOUNT',
                onTap: () => Navigator.pushNamed(context, '/register')),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text("Don't have an account? ",
                  style: TextStyle(color: AppColors.textMid)),
              GestureDetector(onTap: () => Navigator.pushNamed(context, '/register'),
                child: const Text('Join Us', style: TextStyle(
                    color: AppColors.rcDark, fontWeight: FontWeight.w800))),
            ]),
          ])))),
    );
  }
}
