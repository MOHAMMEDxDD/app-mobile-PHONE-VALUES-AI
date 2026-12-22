import 'package:flutter/material.dart';
import '../../providers/i18n_ext.dart';
import '../../widgets/common/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const keys = ['purpose', 'modules', 'dataset', 'algos', 'eval', 'arch', 'limits'];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('about_title'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: LogoMark(size: 80)),
        const SizedBox(height: 18),
        for (final k in keys)
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('about_${k}_t'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            Text(context.tr('about_$k')),
          ])),
      ]),
    );
  }
}
