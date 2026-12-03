import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/repositories/customer_repository.dart';
import 'package:mobile/screens/home_page.dart';

class _CustomerApiClient extends ApiClient {
  int orderRequests = 0;

  @override
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool authenticated = false,
  }) async {
    if (endpoint == 'orders/me') {
      orderRequests++;
      return {
        'data': [
          {
            'id': 42,
            'status': 'Dicuci',
            'weight_kg': 3.5,
            'total_price': 24500,
            'created_at': '2026-12-03T10:00:00Z',
            'estimated_completion_at': '2026-12-06T10:00:00Z',
            'service': {'name': 'Cuci Reguler'},
            'histories': [
              {
                'id': 8,
                'status': 'Dicuci',
                'changed_at': '2026-12-03T11:00:00Z',
                'note': 'Masuk mesin cuci',
              },
            ],
          },
        ],
      };
    }

    if (endpoint == 'services') {
      return {
        'data': [
          {
            'id': 1,
            'name': 'Cuci Reguler',
            'description': 'Cuci dan setrika',
            'price_per_kg': 7000,
            'estimated_duration_hours': 72,
          },
        ],
      };
    }

    throw StateError('Unexpected endpoint: $endpoint');
  }
}

void main() {
  testWidgets('customer home and activity use API data', (tester) async {
    final apiClient = _CustomerApiClient();

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          user: {
            'id': 1,
            'name': 'Pelanggan',
            'phone': '081234567890',
            'role': 'customer',
          },
          customerRepository: CustomerRepository(apiClient: apiClient),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cuci Reguler'), findsWidgets);
    expect(find.text('#42'), findsWidgets);
    expect(find.text('3.5 kg diproses'), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Masuk mesin cuci'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(apiClient.orderRequests, 3);
  });
}
