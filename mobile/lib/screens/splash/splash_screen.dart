import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../navigation/routes.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/common_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      final done = context.read<SettingsProvider>().onboardingDone;
      Navigator.pushReplacementNamed(context, done ? Routes.home : Routes.onboarding);
    });
  }

  @override
  void dispose() { _t?.cancel(); _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [AppColors.navy, Color(0xFF16346B)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeIn),
            child: ScaleTransition(
              scale: Tween(begin: .8, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const LogoMark(size: 110),
                const SizedBox(height: 24),
                const Text('PhoneValue AI', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(context.tr('tagline'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
