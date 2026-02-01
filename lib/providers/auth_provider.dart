import 'package:flutter/foundation.dart';
import '../data/models/user.dart';
import '../data/models/auth_result.dart';
import '../data/services/api_service.dart';
import '../data/services/auth_service.dart';

/// Authentication state provider
class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final AuthService _authService;

  User? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  AuthProvider(this._apiService) {
    _authService = AuthService(_apiService);
    // Set callback for token refresh failure
    _apiService.onAuthenticationFailed = _onAuthenticationFailed;
  }

  /// Current user
  User? get user => _user;

  /// Check if user is authenticated
  bool get isAuthenticated => _user != null;

  /// Check if loading
  bool get isLoading => _isLoading;

  /// Check if initialized
  bool get isInitialized => _isInitialized;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Current user role
  int? get userRole => _user?.role;

  /// Check if current user is admin
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Check if current user is depot staff
  bool get isDepotStaff => _user?.isDepotStaff ?? false;

  /// Check if current user is production staff
  bool get isProductionStaff => _user?.isProductionStaff ?? false;

  /// Login with username and password
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(username, password);

      if (result.success && result.user != null) {
        _user = result.user;
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result.errorMessage ?? 'Giriş başarısız';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Bağlantı hatası: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Try auto login with saved tokens
  Future<bool> tryAutoLogin() async {
    if (_isInitialized) return isAuthenticated;

    _isLoading = true;
    notifyListeners();

    try {
      // Load saved API URL
      await _apiService.loadBaseUrl();

      // Try to restore session
      final user = await _authService.tryRestoreSession();

      if (user != null) {
        _user = user;
      }

      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
    } finally {
      _user = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout from all devices
  Future<void> logoutAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logoutAll();
    } finally {
      _user = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Change password
  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success =
          await _authService.changePassword(currentPassword, newPassword);
      _isLoading = false;
      if (!success) {
        _errorMessage = 'Şifre değiştirilemedi';
      }
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Bir hata oluştu';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update API base URL
  Future<void> setApiUrl(String url) async {
    await _apiService.setBaseUrl(url);
    notifyListeners();
  }

  /// Get current API URL
  String get apiUrl => _apiService.baseUrl;

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Handle authentication failure (token refresh failed)
  void _onAuthenticationFailed() {
    _user = null;
    _errorMessage = 'Oturum süresi doldu. Lütfen tekrar giriş yapın.';
    notifyListeners();
  }
}
