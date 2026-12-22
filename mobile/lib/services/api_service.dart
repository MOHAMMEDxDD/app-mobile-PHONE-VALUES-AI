import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/app_config.dart';
import '../models/phone_input.dart';
import '../models/prediction.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiService {
  final String baseUrl;
  final http.Client _client;
  ApiService(String baseUrl, {http.Client? client})
      : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  Uri _u(String p) => Uri.parse('$baseUrl$p');

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() call) async {
    try {
      final r = await call().timeout(AppConfig.timeout);
      final body = utf8.decode(r.bodyBytes);
      if (r.statusCode >= 200 && r.statusCode < 300) {
        return jsonDecode(body) as Map<String, dynamic>;
      }
      String detail = 'HTTP ${r.statusCode}';
      try {
        final d = jsonDecode(body)['detail'];
        if (d != null) detail = d.toString();
      } catch (_) {}
      throw ApiException(detail, r.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('timeout');
    } catch (e) {
      throw ApiException('network: $e');
    }
  }

  Future<bool> health() async {
    try {
      final j = await _send(() => _client.get(_u('/health')));
      return j['model_loaded'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<FormSchema> schema() async => FormSchema.fromJson(await _send(() => _client.get(_u('/schema'))));
  Future<ModelsInfo> models() async => ModelsInfo.fromJson(await _send(() => _client.get(_u('/models'))));

  Future<Prediction> predict(PhoneInput i) async {
    final j = await _send(() => _client.post(_u('/predict'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(i.toJson())));
    return Prediction.fromJson(j);
  }

  Future<Prediction> evaluate(PhoneInput i, double asking) async {
    final j = await _send(() => _client.post(_u('/evaluate-price'),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(i.withAsking(asking).toJson())));
    return Prediction.fromJson(j);
  }
}
