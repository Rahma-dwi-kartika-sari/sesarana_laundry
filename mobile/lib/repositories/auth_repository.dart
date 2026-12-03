
import '../core/api_client.dart';
import '../storage/token_storage.dart';

class AuthRepository {
  final ApiClient apiClient = ApiClient();
  final TokenStorage tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    String? address,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await apiClient.post('register', {
      'name': name,
      'phone': phone,
      if (address != null && address.trim().isNotEmpty)
        'address': address.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    });

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Data registrasi tidak lengkap.');
    }

    final token = data['token'];
    final user = data['user'];
    if (token is! String || user is! Map<String, dynamic>) {
      throw Exception('Data registrasi tidak lengkap.');
    }

    await tokenStorage.saveToken(token);
    await tokenStorage.saveUser(user);

    return Map<String, dynamic>.from(user);
  }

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
    if (data is! Map<String, dynamic>) {
      throw Exception('Data login tidak lengkap.');
    }

    final token = data['token'];
    final user = data['user'];
    if (token is! String || user is! Map<String, dynamic>) {
      throw Exception('Data login tidak lengkap.');
    }

    await tokenStorage.saveToken(token);
    await tokenStorage.saveUser(user);

    return Map<String, dynamic>.from(user);
  }

  Future<Map<String, dynamic>?> restoreSession() async {
    final token = await tokenStorage.getToken();
    final user = await tokenStorage.getUser();

    if (token == null || token.isEmpty || user == null) {
      await tokenStorage.clearSession();
      return null;
    }

    if (user['role'] != 'customer') {
      await tokenStorage.clearSession();
      return null;
    }

    return user;
  }

  Future<void> logout() async {
    try {
      await apiClient.post(
        'logout',
        {},
        authenticated: true,
      );
    } finally {
      await tokenStorage.clearSession();
    }
  }
}
