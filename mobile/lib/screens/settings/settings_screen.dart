import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../navigation/routes.dart';
import '../../providers/history_provider.dart';
import '../../providers/i18n_ext.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../history/history_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _url = TextEditingController(text: context.read<SettingsProvider>().baseUrl);
  bool? _ok;
  bool _testing = false;

  Future<void> _test() async {
    final s = context.read<SettingsProvider>();
    setState(() { _testing = true; _ok = null; });
    await s.setBaseUrl(_url.text);
    final ok = await s.api.health();
    if (mounted) setState(() { _ok = ok; _testing = false; });
  }

  @override
  void dispose() { _url.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text(context.tr('settings_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 14),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('language'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'fr', label: Text('Français')), ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
          selected: {s.lang}, onSelectionChanged: (v) => s.setLang(v.first),
        ),
        const SizedBox(height: 16),
        Text(context.tr('theme'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(value: ThemeMode.system, label: Text(context.tr('theme_system'))),
            ButtonSegment(value: ThemeMode.light, label: Text(context.tr('theme_light'))),
            ButtonSegment(value: ThemeMode.dark, label: Text(context.tr('theme_dark'))),
          ],
          selected: {s.themeMode}, onSelectionChanged: (v) => s.setTheme(v.first),
        ),
      ])),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('api_url'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        TextField(controller: _url, keyboardType: TextInputType.url, decoration: const InputDecoration(hintText: 'http://192.168.1.20:8000')),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: FilledButton(onPressed: _testing ? null : _test, child: Text(context.tr('test')))),
          const SizedBox(width: 12),
          if (_ok != null) Icon(_ok! ? Icons.check_circle : Icons.error, color: _ok! ? Colors.green : Colors.red),
          const SizedBox(width: 6),
          if (_ok != null) Text(context.tr(_ok! ? 'connected' : 'disconnected')),
        ]),
      ])),
      AppCard(
        onTap: () => Navigator.pushNamed(context, Routes.about),
        child: Row(children: [const Icon(Icons.info_outline), const SizedBox(width: 12), Expanded(child: Text(context.tr('about'))), const Icon(Icons.chevron_right)]),
      ),
      AppCard(
        onTap: () => const HistoryScreen().confirmClear(context),
        child: Row(children: [const Icon(Icons.delete_sweep_outlined, color: Colors.red), const SizedBox(width: 12), Expanded(child: Text(context.tr('clear')))]),
      ),
      Center(child: Padding(padding: const EdgeInsets.all(12), child: Text('${context.tr('version')} ${AppConfig.version}', style: const TextStyle(color: Colors.grey)))),
    ]);
  }
}
