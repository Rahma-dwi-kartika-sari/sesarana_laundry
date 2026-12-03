import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/repositories/customer_repository.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient(this.responses);

  final Map<String, Map<String, dynamic>> responses;
  final List<String> endpoints = [];
  final List<bool> authenticated = [];

  @override
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool authenticated = false,
  }) async {
    endpoints.add(endpoint);
    this.authenticated.add(authenticated);
    return responses[endpoint]!;
  }
}

void main() {
  test('loads customer orders with authentication', () async {
    final apiClient = _FakeApiClient({
      'orders/me': {
        'data': [
          {'id': 42, 'status': 'Dicuci'},
        ],
      },
    });
    final repository = CustomerRepository(apiClient: apiClient);

    final orders = await repository.getOrders();

    expect(orders.single['id'], 42);
    expect(apiClient.endpoints, ['orders/me']);
    expect(apiClient.authenticated, [true]);
  });

  test('loads active services without authentication', () async {
    final apiClient = _FakeApiClient({
      'services': {
        'data': [
          {'id': 2, 'name': 'Cuci Reguler'},
        ],
      },
    });
    final repository = CustomerRepository(apiClient: apiClient);

    final services = await repository.getServices();

    expect(services.single['name'], 'Cuci Reguler');
    expect(apiClient.endpoints, ['services']);
    expect(apiClient.authenticated, [false]);
  });

  test('rejects malformed collection responses', () async {
    final repository = CustomerRepository(
      apiClient: _FakeApiClient({
        'orders/me': {'data': null},
      }),
    );

    expect(repository.getOrders(), throwsFormatException);
  });
}
