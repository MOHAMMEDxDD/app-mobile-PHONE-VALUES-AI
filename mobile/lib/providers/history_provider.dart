import 'package:flutter/foundation.dart';
import '../models/prediction.dart';
import '../repositories/history_repository.dart';

class HistoryProvider extends ChangeNotifier {
  final HistoryRepository repo;
  HistoryProvider([HistoryRepository? r]) : repo = r ?? HistoryRepository();
  List<HistoryEntry> items = [];
  String query = '';
  String? brandFilter;

  Future<void> load() async { items = await repo.all(); notifyListeners(); }
  Future<void> save(Prediction p) async { await repo.save(p); await load(); }
  Future<void> remove(int id) async { await repo.delete(id); await load(); }
  Future<void> clear() async { await repo.clear(); await load(); }

  void setQuery(String q) { query = q; notifyListeners(); }
  void setBrand(String? b) { brandFilter = b; notifyListeners(); }

  List<String> get brands => items.map((e) => e.brand).toSet().toList()..sort();
  List<HistoryEntry> get filtered => items.where((e) {
        final q = query.toLowerCase();
        final okQ = q.isEmpty || e.brand.toLowerCase().contains(q) || e.model.toLowerCase().contains(q);
        return okQ && (brandFilter == null || e.brand == brandFilter);
      }).toList();

  double get average => items.isEmpty ? 0 : items.map((e) => e.price).reduce((a, b) => a + b) / items.length;
}
