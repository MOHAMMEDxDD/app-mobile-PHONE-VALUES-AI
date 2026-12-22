class Prediction {
  final double price, low, high, confidence, index;
  final String currency, model, rangeMethod, calibStatus, calibNote;
  final double madPerUnit;
  final List<Map<String, dynamic>> factors;
  final Map<String, dynamic> input;
  // asking-price evaluation (optional)
  final double? asking, difference, differencePct;
  final String? status;
  final Map<String, dynamic>? thresholds;

  Prediction({
    required this.price, required this.low, required this.high, required this.confidence, required this.index,
    required this.currency, required this.model, required this.rangeMethod, required this.calibStatus,
    required this.calibNote, required this.madPerUnit, required this.factors, required this.input,
    this.asking, this.difference, this.differencePct, this.status, this.thresholds,
  });

  Map<String, dynamic> raw = {};

  factory Prediction.fromJson(Map<String, dynamic> j) {
    final c = j['calibration'] as Map<String, dynamic>;
    final p = Prediction(
      price: (j['predicted_price'] as num).toDouble(), low: (j['range_low'] as num).toDouble(),
      high: (j['range_high'] as num).toDouble(), confidence: (j['range_confidence'] as num).toDouble(),
      index: (j['price_index'] as num).toDouble(), currency: j['currency'], model: j['selected_model'],
      rangeMethod: j['range_method'], calibStatus: c['status'], calibNote: c['note'],
      madPerUnit: (c['mad_per_dataset_unit'] as num).toDouble(),
      factors: (j['top_factors'] as List).map((e) => Map<String, dynamic>.from(e)).toList(),
      input: Map<String, dynamic>.from(j['input_echo']),
      asking: (j['asking_price'] as num?)?.toDouble(), difference: (j['difference'] as num?)?.toDouble(),
      differencePct: (j['difference_pct'] as num?)?.toDouble(), status: j['price_status'],
      thresholds: j['thresholds'] == null ? null : Map<String, dynamic>.from(j['thresholds']),
    );
    p.raw = j;
    return p;
  }
}

class ModelMetrics {
  final String name;
  final double mae, rmse, r2, cvMae;
  final List<Map<String, dynamic>> importance;
  ModelMetrics(this.name, this.mae, this.rmse, this.r2, this.cvMae, this.importance);
}

class ModelsInfo {
  final String selected, strategy, note;
  final List<ModelMetrics> models;
  final int trainRows, testRows;
  ModelsInfo(this.selected, this.strategy, this.note, this.models, this.trainRows, this.testRows);

  factory ModelsInfo.fromJson(Map<String, dynamic> j) => ModelsInfo(
        j['selected_model'], j['selection_strategy'] ?? '', j['metrics_note'] ?? '',
        (j['models'] as List).map((m) {
          final x = m['metrics'] as Map<String, dynamic>;
          return ModelMetrics(m['name'], (x['MAE'] as num).toDouble(), (x['RMSE'] as num).toDouble(),
              (x['R2'] as num).toDouble(), (m['cv_mae'] as num).toDouble(),
              (m['permutation_importance'] as List).map((e) => Map<String, dynamic>.from(e)).toList());
        }).toList(),
        (j['metadata']['train_rows'] as num).toInt(), (j['metadata']['test_rows'] as num).toInt(),
      );
}

class FormSchema {
  final List<String> brands, oses;
  final int yearMin, yearMax;
  final List<double> ramValues, storageValues;
  FormSchema(this.brands, this.oses, this.yearMin, this.yearMax, this.ramValues, this.storageValues);

  factory FormSchema.fromJson(Map<String, dynamic> j) {
    List<double> nums(dynamic l) => (l as List).map((e) => (e as num).toDouble()).toList();
    final yr = j['ranges']['release_year'] as List;
    return FormSchema(
      List<String>.from(j['brands']), List<String>.from(j['os']), (yr[0] as num).toInt(), (yr[1] as num).toInt(),
      nums(j['common_values']['ram']), nums(j['common_values']['internal_memory']),
    );
  }
}

class HistoryEntry {
  final int? id;
  final DateTime createdAt;
  final String brand, model;
  final double price;
  final Map<String, dynamic> payload;
  HistoryEntry({this.id, required this.createdAt, required this.brand, required this.model, required this.price, required this.payload});
}
