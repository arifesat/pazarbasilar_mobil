import 'dart:convert';
import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../models/auth_result.dart';
import '../models/user.dart';
import 'api_service.dart';

/// Authentication service
class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  /// Login with username and password
  Future<AuthResult> login(String username, String password) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        data: {
          'Username': username,
          'Password': password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final result = AuthResult.fromJson(response.data);

        if (result.success && result.token != null && result.refreshToken != null) {
          // Save tokens
          await _apiService.saveTokens(
            accessToken: result.token!,
            refreshToken: result.refreshToken!,
          );

          // Save user data
          if (result.user != null) {
            await _apiService.saveUserData(jsonEncode(result.user!.toJson()));
          }
        }

        return result;
      }

      return AuthResult.error('Giriş başarısız');
    } on DioException catch (e) {
      final apiError = ApiException.fromDioException(e);
      return AuthResult.error(apiError.message);
    } catch (e) {
      return AuthResult.error('Bir hata oluştu: $e');
    }
  }

  /// Validate current token.
  ///
  /// Backend signature: POST /auth/validate, [AllowAnonymous],
  /// [FromBody] string token. The token MUST go in the request body — Dio
  /// JSON-encodes a raw String as `"..."`, which matches what
  /// [FromBody] string expects. Previously this method sent no body, so the
  /// model binder rejected the request with 400 and the catch silently
  /// returned false, making every session restore fall through to refresh.
  Future<bool> validateToken() async {
    try {
      final token = await _apiService.getAccessToken();
      if (token == null) return false;

      final response = await _apiService.post(
        ApiConstants.validateToken,
        data: token,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Logout - revoke token
  Future<void> logout() async {
    try {
      await _apiService.post(ApiConstants.revokeToken);
    } catch (e) {
      // Ignore errors on logout
    } finally {
      await _apiService.clearTokens();
    }
  }

  /// Logout from all devices
  Future<void> logoutAll() async {
    try {
      await _apiService.post(ApiConstants.logoutAll);
    } catch (e) {
      // Ignore errors
    } finally {
      await _apiService.clearTokens();
    }
  }

  /// Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await _apiService.post(
        ApiConstants.changePassword,
        data: {
          'CurrentPassword': currentPassword,
          'NewPassword': newPassword,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Try to restore session from saved tokens
  Future<User?> tryRestoreSession() async {
    try {
      final token = await _apiService.getAccessToken();
      if (token == null) return null;

      // Validate token
      final isValid = await validateToken();
      if (!isValid) {
        // Try to refresh
        final refreshed = await _apiService.refreshAccessToken();
        if (!refreshed) {
          await _apiService.clearTokens();
          return null;
        }
      }

      // Load user data
      final userData = await _apiService.getUserData();
      if (userData != null) {
        return User.fromJson(jsonDecode(userData));
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if tokens exist
  Future<bool> hasTokens() async {
    final token = await _apiService.getAccessToken();
    return token != null;
  }
}
