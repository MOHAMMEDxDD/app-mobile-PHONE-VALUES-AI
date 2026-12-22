import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../navigation/routes.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;
  static const _icons = [Icons.auto_graph_rounded, Icons.compare_arrows_rounded, Icons.insights_rounded];

  Future<void> _finish() async {
    await context.read<SettingsProvider>().finishOnboarding();
    if (mounted) Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == 2;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: _finish, child: Text(context.tr('skip')))),
          Expanded(
            child: PageView.builder(
              controller: _pc, itemCount: 3, onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (_, n) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 150, height: 150,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.blue.withAlpha(30)),
                    child: Icon(_icons[n], size: 76, color: AppColors.blue),
                  ),
                  const SizedBox(height: 36),
                  Text(context.tr('onb${n + 1}_t'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text(context.tr('onb${n + 1}_d'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
                ]),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var k = 0; k < 3; k++)
              AnimatedContainer(duration: const Duration(milliseconds: 250), margin: const EdgeInsets.all(4),
                  width: k == _i ? 26 : 8, height: 8,
                  decoration: BoxDecoration(color: k == _i ? AppColors.blue : Colors.grey.withAlpha(90), borderRadius: BorderRadius.circular(4))),
          ]),
          Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton(
              onPressed: () => last ? _finish() : _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
              child: Text(context.tr(last ? 'start' : 'next')),
            ),
          ),
        ]),
      ),
    );
  }
}
