import '../core/api_client.dart';

class CustomerRepository {
  CustomerRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await _apiClient.get('orders/me', authenticated: true);

    return _parseCollection(response, 'pesanan');
  }

  Future<List<Map<String, dynamic>>> getServices() async {
    final response = await _apiClient.get('services');

    return _parseCollection(response, 'layanan');
  }

  List<Map<String, dynamic>> _parseCollection(
    Map<String, dynamic> response,
    String label,
  ) {
    final data = response['data'];
    if (data is! List) {
      throw FormatException('Format data $label dari server tidak valid.');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw FormatException('Data $label dari server tidak valid.');
      }

      return Map<String, dynamic>.from(item);
    }).toList();
  }
}
