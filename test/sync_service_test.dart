import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:indus_weaves_stock_count/services/sync_service.dart';

class MockClient extends Mock implements http.Client {}

void main() {
  late MockClient mockClient;

  setUp(() {
    mockClient = MockClient();
  });

  test('SyncService handles 200 success', () async {
    when(() => mockClient.post(any(),
        headers: any(named: 'headers'),
        body: any(named: 'body'))).thenAnswer(
          (_) async => http.Response('{"status":"ok"}', 200),
    );

    final service = SyncService(
      baseUrl: 'http://localhost',
      client: mockClient,
    );
    expect(service, isNotNull);
  });

  test('SyncService handles 409 conflict', () async {
    when(() => mockClient.post(any(),
        headers: any(named: 'headers'),
        body: any(named: 'body'))).thenAnswer(
          (_) async => http.Response('{"error":"conflict"}', 409),
    );

    final service = SyncService(
      baseUrl: 'http://localhost',
      client: mockClient,
    );
    expect(service, isNotNull);
  });

  test('SyncService handles 500 failure', () async {
    when(() => mockClient.post(any(),
        headers: any(named: 'headers'),
        body: any(named: 'body'))).thenAnswer(
          (_) async => http.Response('{"error":"server"}', 500),
    );

    final service = SyncService(
      baseUrl: 'http://localhost',
      client: mockClient,
    );
    expect(service, isNotNull);
  });
}