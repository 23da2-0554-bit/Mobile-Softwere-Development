import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/providers.dart';
import '../utils/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashState();
}
class _SplashState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;
  bool _timerDone = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1800));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _scale = Tween(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();

    // Register a listener on AuthProvider to react immediately when initialization finishes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().addListener(_onAuthChange);
      // Trigger an initial check in case AuthProvider was already initialized
      _checkAndNavigate();
    });

    // Minimum splash duration (2.2 seconds) to show elegant branding
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() => _timerDone = true);
      _checkAndNavigate();
    });
  }

  void _onAuthChange() {
    if (mounted) {
      _checkAndNavigate();
    }
  }

  void _checkAndNavigate() {
    if (_navigated || !_timerDone) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isInitialized) return;

    _navigated = true;
    Navigator.pushReplacementNamed(context, auth.isLoggedIn ? '/home' : '/login');
  }

  @override
  void dispose() {
    try {
      context.read<AuthProvider>().removeListener(_onAuthChange);
    } catch (_) {}
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.tealDeep, AppColors.tealDark, AppColors.tealMid])),
      child: FadeTransition(opacity: _fade,
        child: ScaleTransition(scale: _scale,
          child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Triple-ring logo
              Container(width: 118, height: 118,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    border: Border.all(color: AppColors.tealBright.withValues(alpha: 0.22), width: 1)),
                child: Padding(padding: const EdgeInsets.all(6),
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        border: Border.all(color: AppColors.tealBright, width: 1.5)),
                    child: Center(child: Container(
                      width: 76, height: 76,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: AppColors.tealLight),
                      child: const Center(child: Text('✦', style: TextStyle(
                          fontSize: 34, color: AppColors.tealDeep)))))))),
              const SizedBox(height: 28),
              const Text('ASFA', style: TextStyle(
                fontSize: 44, fontWeight: FontWeight.w900,
                color: AppColors.tealPale, letterSpacing: 10)),
              const Text('FASHION STORE', style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w300,
                color: AppColors.tealBright, letterSpacing: 8)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.tealBright.withValues(alpha: 0.35)),
                  borderRadius: BorderRadius.circular(30)),
                child: const Text('TEAL · COUTURE · PRESTIGE',
                    style: TextStyle(fontSize: 10,
                        color: AppColors.textLight, letterSpacing: 4))),
              const SizedBox(height: 58),
              Row(mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => Container(
                  width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(shape: BoxShape.circle,
                      color: i == 1 ? AppColors.tealBright
                          : AppColors.tealBright.withValues(alpha: 0.3))))),
            ])))),
    ),
  );
}
