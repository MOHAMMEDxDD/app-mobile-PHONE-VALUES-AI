import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:phonevalue_ai/models/phone_input.dart';
import 'package:phonevalue_ai/services/api_service.dart';

String fx(String n) => File('test/fixtures/$n').readAsStringSync();

const input = PhoneInput(brand: 'Samsung', os: 'Android', screenCm: 15.5, rearCam: 13, frontCam: 8,
    storage: 64, ram: 4, battery: 4000, weight: 180, usageMonths: 18, year: 2019);

void main() {
  test('parses a real /evaluate-price response', () async {
    final api = ApiService('http://x:8000/', client: MockClient((r) async {
      expect(r.url.path, '/evaluate-price');
      expect(jsonDecode(r.body)['asking_price'], 1200);
      return http.Response(fx('evaluate_response.json'), 200);
    }));
    final p = await api.evaluate(input, 1200);
    expect(p.model, 'Random Forest Regressor');
    expect(p.status, isNotNull);
    expect(p.low < p.price && p.price < p.high, true);
  });

  test('parses /models with four algorithms', () async {
    final api = ApiService('http://x', client: MockClient((_) async => http.Response(fx('models_response.json'), 200)));
    final m = await api.models();
    expect(m.models.length, 4);
  });

  test('parses /schema', () async {
    final api = ApiService('http://x', client: MockClient((_) async => http.Response(fx('schema_response.json'), 200)));
    final s = await api.schema();
    expect(s.brands, contains('Samsung'));
  });

  test('server 422 -> ApiException with detail', () async {
    final api = ApiService('http://x', client: MockClient((_) async => http.Response('{"detail":"Unknown brand"}', 422)));
    expect(() => api.predict(input), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 422)));
  });

  test('network failure -> ApiException (no fake prediction)', () async {
    final api = ApiService('http://x', client: MockClient((_) async => throw const SocketException('down')));
    expect(() => api.predict(input), throwsA(isA<ApiException>()));
    expect(await api.health(), false);
  });
}
