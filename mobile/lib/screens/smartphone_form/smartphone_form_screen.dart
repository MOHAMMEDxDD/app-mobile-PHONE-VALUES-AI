import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/format.dart';
import '../../models/phone_input.dart';
import '../../models/prediction.dart';
import '../../navigation/routes.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/common_widgets.dart';
import '../../widgets/forms/form_fields.dart';

class SmartphoneFormScreen extends StatefulWidget {
  const SmartphoneFormScreen({super.key});
  @override
  State<SmartphoneFormScreen> createState() => _SmartphoneFormScreenState();
}

class _SmartphoneFormScreenState extends State<SmartphoneFormScreen> {
  final _key = GlobalKey<FormState>();
  late Future<FormSchema> _schema;
  final _screen = TextEditingController(), _rear = TextEditingController(), _front = TextEditingController(),
      _battery = TextEditingController(), _weight = TextEditingController(), _months = TextEditingController(),
      _asking = TextEditingController();
  String? _brand, _os = 'Android';
  double? _ram, _storage;
  int? _year;
  bool _4g = true, _5g = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _schema = context.read<SettingsProvider>().api.schema();

  @override
  void dispose() {
    for (final c in [_screen, _rear, _front, _battery, _weight, _months, _asking]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    final api = context.read<SettingsProvider>().api;
    final asking = parseNum(_asking.text);
    final input = PhoneInput(
      brand: _brand!, os: _os!, screenCm: parseNum(_screen.text)! * 2.54, rearCam: parseNum(_rear.text)!,
      frontCam: parseNum(_front.text)!, storage: _storage!, ram: _ram!, battery: parseNum(_battery.text)!,
      weight: parseNum(_weight.text)!, usageMonths: parseNum(_months.text)!, year: _year!, has4g: _4g, has5g: _5g,
    );
    try {
      final Prediction p = asking != null ? await api.evaluate(input, asking) : await api.predict(input);
      if (!mounted) return;
      Navigator.pushNamed(context, Routes.result, arguments: ResultArgs(p));
    } on ApiException catch (e) {
      setState(() => _error = e.statusCode == 422 ? e.message : context.read<SettingsProvider>().t('err_backend'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? Function(String?) _range(double lo, double hi, {bool required = true}) => (v) {
        final t = context.read<SettingsProvider>().t;
        if (v == null || v.trim().isEmpty) return required ? t('required') : null;
        final n = parseNum(v);
        if (n == null) return t('invalid');
        if (n < lo || n > hi) return '${t('out_of_range')} ($lo – $hi)';
        return null;
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('form_title'))),
      body: FutureBuilder<FormSchema>(
        future: _schema,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return LoadingView(label: context.tr('loading'));
          if (snap.hasError) {
            return ErrorView(message: context.tr('err_backend'), onRetry: () => setState(_load));
          }
          final s = snap.data!;
          final ramOpts = s.ramValues.where((v) => v >= 0.25).toList();
          final stoOpts = s.storageValues.where((v) => v >= 0.5).toList();
          return Form(
            key: _key,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
              SectionTitle(context.tr('sec_identity')),
              AppCard(child: Column(children: [
                DropdownField<String>(label: context.tr('brand'), value: _brand, items: s.brands, text: (e) => e, onChanged: (v) => setState(() => _brand = v)),
                const SizedBox(height: 12),
                DropdownField<String>(label: context.tr('os'), value: _os, items: s.oses, text: (e) => e, onChanged: (v) => setState(() => _os = v)),
                const SizedBox(height: 12),
                DropdownField<int>(label: context.tr('year'), value: _year,
                    items: [for (var y = s.yearMax; y >= s.yearMin; y--) y], text: (e) => '$e', onChanged: (v) => setState(() => _year = v)),
              ])),
              SectionTitle(context.tr('sec_specs')),
              AppCard(child: Column(children: [
                DropdownField<double>(label: context.tr('ram'), value: _ram, items: ramOpts, text: n0, onChanged: (v) => setState(() => _ram = v)),
                const SizedBox(height: 12),
                DropdownField<double>(label: context.tr('storage'), value: _storage, items: stoOpts, text: n0, onChanged: (v) => setState(() => _storage = v)),
                const SizedBox(height: 12),
                NumberField(controller: _screen, label: context.tr('screen_in'), hint: '6.1', validator: _range(2, 14)),
                const SizedBox(height: 12),
                NumberField(controller: _weight, label: context.tr('weight'), hint: '180', validator: _range(50, 1500)),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr('has4g')), value: _4g, onChanged: (v) => setState(() => _4g = v)),
                SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr('has5g')), value: _5g, onChanged: (v) => setState(() => _5g = v)),
              ])),
              SectionTitle(context.tr('sec_camera')),
              AppCard(child: Column(children: [
                NumberField(controller: _rear, label: context.tr('rear_cam'), hint: '13', validator: _range(0, 200)),
                const SizedBox(height: 12),
                NumberField(controller: _front, label: context.tr('front_cam'), hint: '8', validator: _range(0, 100)),
                const SizedBox(height: 12),
                NumberField(controller: _battery, label: context.tr('battery'), hint: '4000', validator: _range(500, 20000)),
              ])),
              SectionTitle(context.tr('sec_usage')),
              AppCard(child: NumberField(controller: _months, label: context.tr('usage_months'), hint: '18', validator: _range(0, 120))),
              SectionTitle(context.tr('sec_price')),
              AppCard(child: NumberField(controller: _asking, label: context.tr('asking_optional'), hint: context.tr('asking_hint'), validator: _range(1, 10000000, required: false))),
              if (_error != null)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_error!, style: const TextStyle(color: Colors.red))),
              FilledButton.icon(
                onPressed: _busy ? null : _submit,
                icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
                label: Text(context.tr(_busy ? 'loading' : 'estimate_btn')),
              ),
            ]),
          );
        },
      ),
    );
  }
}
