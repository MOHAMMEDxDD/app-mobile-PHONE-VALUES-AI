import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/prediction.dart';

class LocalDatabaseService {
  static Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'phonevalue.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''CREATE TABLE history(
        id INTEGER PRIMARY KEY AUTOINCREMENT, created_at TEXT NOT NULL, brand TEXT NOT NULL,
        model TEXT NOT NULL, price REAL NOT NULL, payload TEXT NOT NULL)''');
    });
    return _db!;
  }

  HistoryEntry _row(Map<String, Object?> r) => HistoryEntry(
        id: r['id'] as int, createdAt: DateTime.parse(r['created_at'] as String), brand: r['brand'] as String,
        model: r['model'] as String, price: (r['price'] as num).toDouble(),
        payload: jsonDecode(r['payload'] as String) as Map<String, dynamic>);

  Future<int> insert(Prediction p) async {
    final db = await _database;
    return db.insert('history', {
      'created_at': DateTime.now().toIso8601String(), 'brand': p.input['brand'] as String,
      'model': p.model, 'price': p.price, 'payload': jsonEncode(p.raw),
    });
  }

  Future<List<HistoryEntry>> all() async {
    final db = await _database;
    return (await db.query('history', orderBy: 'created_at DESC')).map(_row).toList();
  }

  Future<void> delete(int id) async => (await _database).delete('history', where: 'id = ?', whereArgs: [id]);
  Future<void> clear() async => (await _database).delete('history');
}
