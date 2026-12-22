import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonevalue_ai/models/prediction.dart';
import 'package:phonevalue_ai/providers/history_provider.dart';
import 'package:phonevalue_ai/repositories/history_repository.dart';
import 'package:phonevalue_ai/services/local_database_service.dart';

class FakeDb extends LocalDatabaseService {
  final rows = <HistoryEntry>[];
  int _id = 0;
  @override
  Future<int> insert(Prediction p) async {
    rows.insert(0, HistoryEntry(id: ++_id, createdAt: DateTime.now(), brand: p.input['brand'], model: p.model, price: p.price, payload: p.raw));
    return _id;
  }
  @override
  Future<List<HistoryEntry>> all() async => List.of(rows);
  @override
  Future<void> delete(int id) async => rows.removeWhere((e) => e.id == id);
  @override
  Future<void> clear() async => rows.clear();
}

void main() {
  final p = Prediction.fromJson(jsonDecode(File('test/fixtures/evaluate_response.json').readAsStringSync()));

  test('save / search / filter / delete / clear', () async {
    final h = HistoryProvider(HistoryRepository(FakeDb()));
    await h.save(p);
    await h.save(p);
    expect(h.items.length, 2);
    h.setQuery('sams');
    expect(h.filtered.length, 2);
    h.setQuery('apple');
    expect(h.filtered.length, 0);
    h.setQuery('');
    h.setBrand('Samsung');
    expect(h.filtered.length, 2);
    await h.remove(h.items.first.id!);
    expect(h.items.length, 1);
    await h.clear();
    expect(h.items, isEmpty);
  });
}
