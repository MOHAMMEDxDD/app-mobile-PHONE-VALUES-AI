import '../models/prediction.dart';
import '../services/local_database_service.dart';

class HistoryRepository {
  final LocalDatabaseService _db;
  HistoryRepository([LocalDatabaseService? db]) : _db = db ?? LocalDatabaseService();
  Future<List<HistoryEntry>> all() => _db.all();
  Future<void> save(Prediction p) => _db.insert(p);
  Future<void> delete(int id) => _db.delete(id);
  Future<void> clear() => _db.clear();
}
