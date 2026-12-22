import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../navigation/routes.dart';
import '../../models/prediction.dart';
import '../../providers/history_provider.dart';
import '../../providers/i18n_ext.dart';
import '../../widgets/common/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onGoTo;
  const HomeScreen({super.key, required this.onGoTo});

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HistoryProvider>();
    final recent = h.items.take(3).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        const LogoMark(size: 44),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.tr('hello'), style: Theme.of(context).textTheme.bodyMedium),
          const Text('PhoneValue AI', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ])),
      ]),
      const SizedBox(height: 20),
      InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.pushNamed(context, Routes.form),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [AppColors.navy, AppColors.blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('estimate_cta'), style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(context.tr('estimate_sub'), style: const TextStyle(color: Colors.white70)),
            ])),
            const CircleAvatar(radius: 26, backgroundColor: Colors.white24, child: Icon(Icons.arrow_forward_rounded, color: Colors.white)),
          ]),
        ),
      ),
      const SizedBox(height: 20),
      Row(children: [
        _Stat(label: context.tr('stat_total'), value: '${h.items.length}'),
        const SizedBox(width: 10),
        _Stat(label: context.tr('stat_avg'), value: h.items.isEmpty ? '—' : mad(h.average)),
        const SizedBox(width: 10),
        _Stat(label: context.tr('stat_last'), value: h.items.isEmpty ? '—' : mad(h.items.first.price)),
      ]),
      SectionTitle(context.tr('features')),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.7, mainAxisSpacing: 10, crossAxisSpacing: 10,
        children: [
          _Feature(Icons.auto_awesome, context.tr('feat1'), () => Navigator.pushNamed(context, Routes.form)),
          _Feature(Icons.price_check_rounded, context.tr('feat2'), () => Navigator.pushNamed(context, Routes.form)),
          _Feature(Icons.psychology_alt_rounded, context.tr('feat3'), () => onGoTo(2)),
          _Feature(Icons.history_rounded, context.tr('feat4'), () => onGoTo(1)),
        ],
      ),
      SectionTitle(context.tr('recent')),
      if (recent.isEmpty) AppCard(child: Text(context.tr('no_history')))
      else for (final e in recent) _HistoryTile(e),
    ]);
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
          ]),
        ),
      );
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Feature(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(icon, color: AppColors.blue, size: 28),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry e;
  const _HistoryTile(this.e);
  @override
  Widget build(BuildContext context) {
    final p = Prediction.fromJson(e.payload);
    return AppCard(
      onTap: () => Navigator.pushNamed(context, Routes.result, arguments: ResultArgs(p, alreadySaved: true)),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0x1A2563EB), child: Icon(Icons.smartphone, color: AppColors.blue)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${e.brand} · ${n0(p.input['ram'])} GB / ${n0(p.input['internal_memory'])} GB', style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(dateTime(e.createdAt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ])),
        Text(mad(e.price), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue)),
      ]),
    );
  }
}
