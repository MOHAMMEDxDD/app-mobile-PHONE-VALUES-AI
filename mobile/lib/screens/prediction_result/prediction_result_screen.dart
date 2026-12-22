import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/prediction.dart';
import '../../navigation/routes.dart';
import '../../providers/history_provider.dart';
import '../../providers/i18n_ext.dart';
import '../../widgets/charts/charts.dart';
import '../../widgets/common/common_widgets.dart';

class PredictionResultScreen extends StatefulWidget {
  final ResultArgs args;
  const PredictionResultScreen({super.key, required this.args});
  @override
  State<PredictionResultScreen> createState() => _PredictionResultScreenState();
}

class _PredictionResultScreenState extends State<PredictionResultScreen> {
  late bool _saved = widget.args.alreadySaved;
  late Prediction p = widget.args.prediction;

  Future<void> _save() async {
    await context.read<HistoryProvider>().save(p);
    if (mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final maxImp = p.factors.isEmpty ? 1.0 : (p.factors.first['importance'] as num).toDouble();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('result_title'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [AppColors.navy, AppColors.blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Column(children: [
            Text('${p.input['brand']} · ${n0(p.input['ram'])}/${n0(p.input['internal_memory'])} GB', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            Text(context.tr('predicted'), style: const TextStyle(color: Colors.white70)),
            FittedBox(fit: BoxFit.scaleDown, child: Text(mad(p.price), style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900))),
            const SizedBox(height: 8),
            Text('${context.tr('range')}: ${mad(p.low)} – ${mad(p.high)}  (${(p.confidence * 100).round()}% ${context.tr('confidence')})',
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Chip(avatar: const Icon(Icons.memory, size: 16), label: Text('${context.tr('model_used')}: ${p.model}')),
          ]),
        ),
        const SizedBox(height: 14),
        if (p.calibStatus != 'verified')
          AppCard(
            color: AppColors.orange.withAlpha(30),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline, color: AppColors.orange),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('indicative_title'), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(context.tr('indicative_body', {'f': n0(p.madPerUnit), 's': p.calibStatus}), style: const TextStyle(fontSize: 13)),
              ])),
            ]),
          ),
        if (p.status != null) _EvalSummary(p),
        SectionTitle(context.tr('factors')),
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final f in p.factors)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                SizedBox(width: 110, child: Text(context.tr('f_${f['feature']}'), style: const TextStyle(fontSize: 13))),
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: ((f['importance'] as num) / maxImp).clamp(0.03, 1.0).toDouble(), minHeight: 12, color: AppColors.blue, backgroundColor: Colors.grey.withAlpha(40)))),
              ]),
            ),
          const SizedBox(height: 8),
          Text(context.tr('factors_note'), style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ])),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _saved ? null : _save, icon: Icon(_saved ? Icons.check : Icons.bookmark_add_outlined), label: Text(context.tr(_saved ? 'saved' : 'save'))),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => Navigator.pushNamed(context, Routes.evaluation, arguments: p), icon: const Icon(Icons.price_check_rounded), label: Text(context.tr('evaluate'))),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Routes.form, (r) => r.settings.name == Routes.home), icon: const Icon(Icons.refresh), label: Text(context.tr('again'))),
        const SizedBox(height: 4),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            title: Text(context.tr('details')),
            children: [
              for (final e in p.input.entries) ListTile(dense: true, title: Text(e.key), trailing: Text('${e.value}')),
              ListTile(dense: true, title: const Text('range_method'), subtitle: Text(p.rangeMethod)),
              ListTile(dense: true, title: const Text('price_index'), trailing: Text(p.index.toStringAsFixed(4))),
            ],
          ),
        ),
      ]),
    );
  }
}

class _EvalSummary extends StatelessWidget {
  final Prediction p;
  const _EvalSummary(this.p);
  @override
  Widget build(BuildContext context) {
    final c = AppTheme.statusColor(p.status!);
    return AppCard(child: Column(children: [
      Row(children: [
        Icon(Icons.circle, color: c, size: 14), const SizedBox(width: 8),
        Text(context.tr('status_${p.status}'), style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 16)),
        const Spacer(),
        Text('${mad(p.asking!)}  (${pct(p.differencePct!)})', style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 8),
      PriceComparisonBar(low: p.low, predicted: p.price, high: p.high, asking: p.asking!, askingColor: c),
    ]));
  }
}
