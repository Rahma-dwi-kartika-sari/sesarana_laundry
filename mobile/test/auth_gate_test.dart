import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/repositories/customer_repository.dart';
import 'package:mobile/screens/auth_gate.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/screens/login_page.dart';

class _FakeApiClient extends ApiClient {
  @override
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool authenticated = false,
  }) async {
    return {'data': []};
  }
}

void main() {
  testWidgets('restores a saved customer session to the home page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(
          restoreSession: () async => {
            'id': 1,
            'name': 'Pelanggan',
            'phone': '081234567890',
            'role': 'customer',
          },
          customerRepository: CustomerRepository(apiClient: _FakeApiClient()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('shows login when no saved customer session exists', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AuthGate(restoreSession: () async => null)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
