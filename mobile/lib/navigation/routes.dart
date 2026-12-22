import 'package:flutter/material.dart';
import '../models/prediction.dart';
import '../screens/about/about_screen.dart';
import '../screens/home/main_shell.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/prediction_result/prediction_result_screen.dart';
import '../screens/price_evaluation/price_evaluation_screen.dart';
import '../screens/smartphone_form/smartphone_form_screen.dart';
import '../screens/splash/splash_screen.dart';

class ResultArgs {
  final Prediction prediction;
  final bool alreadySaved;
  ResultArgs(this.prediction, {this.alreadySaved = false});
}

class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const form = '/form';
  static const result = '/result';
  static const evaluation = '/evaluation';
  static const about = '/about';

  static Route<dynamic> generate(RouteSettings s) {
    Widget page;
    switch (s.name) {
      case onboarding: page = const OnboardingScreen(); break;
      case home: page = const MainShell(); break;
      case form: page = const SmartphoneFormScreen(); break;
      case result: page = PredictionResultScreen(args: s.arguments as ResultArgs); break;
      case evaluation: page = PriceEvaluationScreen(prediction: s.arguments as Prediction); break;
      case about: page = const AboutScreen(); break;
      default: page = const SplashScreen();
    }
    return PageRouteBuilder(
      settings: s,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: SlideTransition(
          position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)), child: child)),
      transitionDuration: const Duration(milliseconds: 260),
    );
  }
}
