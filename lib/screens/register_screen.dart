import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';
import '../widgets/shared_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegState();
}
class _RegState extends State<RegisterScreen> {
  final _n = TextEditingController(), _e = TextEditingController(),
        _p = TextEditingController(), _ph = TextEditingController(),
        _c = TextEditingController();
  bool _obs = true;
  @override void dispose() {
    _n.dispose(); _e.dispose(); _p.dispose(); _ph.dispose(); _c.dispose();
    super.dispose();
  }

  Future<void> _reg() async {
    if (_p.text != _c.text) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    final ok = await context.read<AuthProvider>()
        .register(_n.text.trim(), _e.text.trim(), _p.text, _ph.text.trim());
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const AsfaLogo()),
      body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
        const SizedBox(height: 8),
        const Text('JOIN THE ELITE CIRCLE', style: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w800,
          color: AppColors.tealDark, letterSpacing: 1.5)),
        const SizedBox(height: 6), const TealDivider(), const SizedBox(height: 8),
        const Text('Create your exclusive Asfa Fashion account',
            style: TextStyle(color: AppColors.textMid, fontSize: 13)),
        const SizedBox(height: 22),
        if (auth.error.isNotEmpty) ErrBanner(msg: auth.error),
        TextField(controller: _n, decoration: const InputDecoration(
            labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 14),
        TextField(controller: _e, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined))),
        const SizedBox(height: 14),
        TextField(controller: _ph, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 14),
        TextField(controller: _p, obscureText: _obs,
          decoration: InputDecoration(labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_obs ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _obs = !_obs)))),
        const SizedBox(height: 14),
        TextField(controller: _c, obscureText: true, decoration: const InputDecoration(
            labelText: 'Confirm Password', prefixIcon: Icon(Icons.lock_outline))),
        const SizedBox(height: 26),
        PrimaryBtn(label: 'CREATE ACCOUNT', onTap: _reg, loading: auth.loading),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('Already a member? ', style: TextStyle(color: AppColors.textMid)),
          GestureDetector(onTap: () => Navigator.pop(context),
            child: const Text('Sign In', style: TextStyle(
                color: AppColors.rcDark, fontWeight: FontWeight.w800))),
        ]),
      ])),
    );
  }
}
