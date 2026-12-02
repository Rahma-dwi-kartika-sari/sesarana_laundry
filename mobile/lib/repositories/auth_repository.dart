
import '../core/api_client.dart';
import '../storage/token_storage.dart';

class AuthRepository {
  final ApiClient apiClient = ApiClient();
  final TokenStorage tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await apiClient.post(
      'login',
      {
        'phone': phone,
        'password': password,
        'device_name': 'Samsung A13',
      },
    );

    final data = response['data'];

    if (data == null || data['token'] == null) {
      throw Exception('Token login tidak ditemukan.');
    }

    await tokenStorage.saveToken(data['token']);

    return Map<String, dynamic>.from(data['user']);
  }

  Future<void> logout() async {
    await apiClient.post(
      'logout',
      {},
      authenticated: true,
    );

    await tokenStorage.deleteToken();
  }
}
