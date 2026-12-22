import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/prediction.dart';
import '../../navigation/routes.dart';
import '../../providers/history_provider.dart';
import '../../providers/i18n_ext.dart';
import '../../widgets/common/common_widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> confirmClear(BuildContext context) async {
    final h = context.read<HistoryProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('clear')), content: Text(c.tr('clear_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.tr('cancel'))),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(100, 44)), onPressed: () => Navigator.pop(c, true), child: Text(c.tr('confirm'))),
        ],
      ),
    );
    if (ok == true) await h.clear();
  }

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HistoryProvider>();
    final items = h.filtered;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(context.tr('history_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
          if (h.items.isNotEmpty) IconButton(tooltip: context.tr('clear'), onPressed: () => confirmClear(context), icon: const Icon(Icons.delete_sweep_outlined)),
        ]),
        const SizedBox(height: 10),
        TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: context.tr('search')), onChanged: h.setQuery),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(context.tr('all')), selected: h.brandFilter == null, onSelected: (_) => h.setBrand(null))),
            for (final b in h.brands)
              Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(b), selected: h.brandFilter == b, onSelected: (_) => h.setBrand(b))),
          ]),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(context.tr('empty')))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final e = items[i];
                    final p = Prediction.fromJson(e.payload);
                    return AppCard(
                      onTap: () => Navigator.pushNamed(context, Routes.result, arguments: ResultArgs(p, alreadySaved: true)),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${e.brand} · ${n0(p.input['ram'])}/${n0(p.input['internal_memory'])} GB · ${p.input['release_year']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${dateTime(e.createdAt)} · ${e.model}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ])),
                        Text(mad(e.price), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue)),
                        IconButton(tooltip: context.tr('delete'), icon: const Icon(Icons.delete_outline), onPressed: () => h.remove(e.id!)),
                      ]),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
