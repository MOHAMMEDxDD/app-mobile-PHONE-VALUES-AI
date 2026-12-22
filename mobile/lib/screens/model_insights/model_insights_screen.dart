import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/prediction.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/charts/charts.dart';
import '../../widgets/common/common_widgets.dart';

class ModelInsightsScreen extends StatefulWidget {
  const ModelInsightsScreen({super.key});
  @override
  State<ModelInsightsScreen> createState() => _ModelInsightsScreenState();
}

class _ModelInsightsScreenState extends State<ModelInsightsScreen> {
  Future<ModelsInfo>? _f;

  void _load() => _f = context.read<SettingsProvider>().api.models();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _f ??= context.read<SettingsProvider>().api.models();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ModelsInfo>(
      future: _f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return LoadingView(label: context.tr('loading'));
        if (snap.hasError) return ErrorView(message: context.tr('err_backend'), onRetry: () => setState(_load));
        final m = snap.data!;
        Map<String, double> pick(double Function(ModelMetrics) f) => {for (final x in m.models) x.name: f(x)};
        final sel = m.models.firstWhere((x) => x.name == m.selected);
        final maxImp = sel.importance.isEmpty ? 1.0 : (sel.importance.first['importance'] as num).toDouble();
        return ListView(padding: const EdgeInsets.all(20), children: [
          Text(context.tr('insights_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          AppCard(
            color: AppColors.blue.withAlpha(28),
            child: Row(children: [
              const Icon(Icons.emoji_events_rounded, color: AppColors.blue, size: 32),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('best_model'), style: const TextStyle(fontSize: 12)),
                Text(m.selected, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text('train ${m.trainRows} · test ${m.testRows}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ])),
            ]),
          ),
          AppCard(child: Column(children: [
            Table(
              columnWidths: const {0: FlexColumnWidth(2.4)},
              children: [
                TableRow(children: [const SizedBox(), for (final h in ['mae', 'rmse', 'r2']) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(context.tr(h), textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w800)))]),
                for (final x in m.models)
                  TableRow(children: [
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(x.name, style: TextStyle(fontSize: 12, fontWeight: x.name == m.selected ? FontWeight.w800 : FontWeight.w400, color: x.name == m.selected ? AppColors.blue : null))),
                    for (final v in [x.mae, x.rmse, x.r2]) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(v.toStringAsFixed(4), textAlign: TextAlign.end, style: const TextStyle(fontSize: 12))),
                  ]),
              ],
            ),
          ])),
          AppCard(child: MetricBars(title: '${context.tr('mae')} ↓', values: pick((x) => x.mae), highlight: m.selected)),
          AppCard(child: MetricBars(title: '${context.tr('rmse')} ↓', values: pick((x) => x.rmse), highlight: m.selected)),
          AppCard(child: MetricBars(title: '${context.tr('r2')} ↑', values: pick((x) => x.r2), highlight: m.selected)),
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.tr('importance')} — ${m.selected}', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final f in sel.importance)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(width: 110, child: Text(context.tr('f_${f['feature']}'), style: const TextStyle(fontSize: 12))),
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: ((f['importance'] as num) / maxImp).clamp(0.03, 1.0).toDouble(), minHeight: 12, color: AppColors.blue, backgroundColor: Colors.grey.withAlpha(40)))),
                ]),
              ),
            const SizedBox(height: 6),
            Text(context.tr('factors_note'), style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ])),
          Text(context.tr('metrics_note'), style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ]);
      },
    );
  }
}
