import '../../features/auth/models/auth_response.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _api = ApiClient();

  static AuthResponse? _currentUser;
  static AuthResponse? get currentUser => _currentUser;

  /// Consume POST /api/auth/login -> LoginDto(string Email, string Password)
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });

    final authResponse = AuthResponse.fromJson(data as Map<String, dynamic>);
    _saveSession(authResponse);
    return authResponse;
  }

  /// Consume POST /api/auth/register -> RegisterDto(string Nombre, string Email, string Password)
  Future<AuthResponse> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    final data = await _api.post('/auth/register', {
      'nombre': nombre.trim(),
      'email': email.trim(),
      'password': password,
    });

    final authResponse = AuthResponse.fromJson(data as Map<String, dynamic>);
    _saveSession(authResponse);
    return authResponse;
  }

  void logout() {
    _currentUser = null;
    ApiClient.clearToken();
  }

  void _saveSession(AuthResponse response) {
    _currentUser = response;
    ApiClient.setToken(response.token);
  }
}
