import 'api_service.dart';
import '../utils/constants.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<dynamic> login(String username, String password) async {
    try {
      return await _apiService.post(
        Constants.loginEndpoint,
        {
          'username': username,
          'password': password,
        },
      );
    } catch (e) {
      throw Exception("Login failed: $e");
    }
  }

  Future<dynamic> signup(String username, String email, String password) async {
    try {
      return await _apiService.post(
        Constants.signupEndpoint,
        {
          'username': username,
          'email': email,
          'password': password,
        },
      );
    } catch (e) {
      throw Exception("Signup failed: $e");
    }
  }

  Future<dynamic> getProfile(String token) async {
    try {
      return await _apiService.get(
        Constants.profileEndpoint,
        token: token,
      );
    } catch (e) {
      throw Exception("Failed to fetch profile: $e");
    }
  }

  Future<dynamic> refreshToken(String refreshToken) async {
    try {
      return await _apiService.post(
        Constants.refreshEndpoint,
        {'refresh_token': refreshToken},
      );
    } catch (e) {
      throw Exception("Token refresh failed: $e");
    }
  }
}