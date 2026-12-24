import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

void main() {
  group('ApiService._decodeResponse via getJson', () {
    test('200 with JSON returns map', () async {
      final mock = MockClient((req) async => http.Response('{"ok":true}', 200));
      final api = ApiService(client: mock);
      final data = await api.getJson('/test/');
      expect(data['ok'], true);
    });

    test('400 with detail throws ApiException with detail message', () async {
      final mock = MockClient((req) async =>
          http.Response('{"detail":"invalid credentials"}', 400));
      final api = ApiService(client: mock);
      expect(
        () => api.getJson('/auth/login/'),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'invalid credentials')),
      );
    });

    test('400 with error field uses error message', () async {
      final mock = MockClient((req) async =>
          http.Response('{"error":"email already registered"}', 400));
      final api = ApiService(client: mock);
      expect(
        () => api.getJson('/auth/send-code/'),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'email already registered')),
      );
    });

    test('204 empty body returns empty map', () async {
      final mock = MockClient((req) async => http.Response('', 204));
      final api = ApiService(client: mock);
      final data = await api.getJson('/x/');
      expect(data, isEmpty);
    });

    test('non-JSON response throws invalid_response', () async {
      final mock = MockClient((req) async => http.Response('<html>oops</html>', 500));
      final api = ApiService(client: mock);
      expect(
        () => api.getJson('/x/'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'invalid_response')),
      );
    });
  });
}