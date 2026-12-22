import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/phone_input.dart';
import '../../models/prediction.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/charts/charts.dart';
import '../../widgets/common/common_widgets.dart';
import '../../widgets/forms/form_fields.dart';

class PriceEvaluationScreen extends StatefulWidget {
  final Prediction prediction;
  const PriceEvaluationScreen({super.key, required this.prediction});
  @override
  State<PriceEvaluationScreen> createState() => _PriceEvaluationScreenState();
}

class _PriceEvaluationScreenState extends State<PriceEvaluationScreen> {
  late final _c = TextEditingController(text: widget.prediction.asking == null ? '' : n0(widget.prediction.asking));
  final _key = GlobalKey<FormState>();
  Prediction? _res;
  bool _busy = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    if (widget.prediction.status != null) _res = widget.prediction;
  }

  Future<void> _go() async {
    if (!_key.currentState!.validate()) return;
    setState(() { _busy = true; _err = null; });
    final s = context.read<SettingsProvider>();
    try {
      final r = await s.api.evaluate(PhoneInput.fromJson(widget.prediction.input), parseNum(_c.text)!);
      setState(() => _res = r);
    } catch (_) {
      setState(() => _err = s.t('err_backend'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _res;
    final reqMsg = context.tr('required'), badMsg = context.tr('invalid');
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('eval_title'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
        AppCard(child: Form(key: _key, child: Column(children: [
          NumberField(controller: _c, label: context.tr('your_price'), hint: '1500', validator: (v) {
            final n = parseNum(v);
            if (v == null || v.trim().isEmpty) return reqMsg;
            return (n == null || n <= 0) ? badMsg : null;
          }),
          const SizedBox(height: 14),
          FilledButton(onPressed: _busy ? null : _go, child: Text(context.tr('compute'))),
        ]))),
        if (_err != null) Text(_err!, style: const TextStyle(color: Colors.red)),
        if (r != null) ...[
          Builder(builder: (context) {
            final c = AppTheme.statusColor(r.status!);
            return AppCard(child: Column(children: [
              Text(context.tr('status_${r.status}'), style: TextStyle(color: c, fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              PriceComparisonBar(low: r.low, predicted: r.price, high: r.high, asking: r.asking!, askingColor: c),
              const SizedBox(height: 10),
              _Row(context.tr('predicted'), mad(r.price)),
              _Row(context.tr('your_price'), mad(r.asking!)),
              _Row(context.tr('diff'), '${r.difference! >= 0 ? '+' : ''}${mad(r.difference!)}'),
              _Row(context.tr('diff_pct'), pct(r.differencePct!)),
            ]));
          }),
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('thresholds'), style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('${context.tr('status_low')}: < ${r.thresholds!['low_below_pct']}%\n'
                '${context.tr('status_fair')}: ${r.thresholds!['low_below_pct']}% … ${r.thresholds!['fair_up_to_pct']}%\n'
                '${context.tr('status_slightly_high')}: ≤ ${r.thresholds!['slightly_high_up_to_pct']}%\n'
                '${context.tr('status_high')}: > ${r.thresholds!['slightly_high_up_to_pct']}%', style: const TextStyle(fontSize: 13)),
          ])),
        ],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String a, b;
  const _Row(this.a, this.b);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Text(a), const Spacer(), Text(b, style: const TextStyle(fontWeight: FontWeight.w800))]),
      );
}
