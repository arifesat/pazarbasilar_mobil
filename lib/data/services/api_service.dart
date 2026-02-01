import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

/// API service for handling HTTP requests
class ApiService {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _baseUrl = ApiConstants.defaultBaseUrl;

  /// Callback for when token refresh fails (triggers logout)
  void Function()? onAuthenticationFailed;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(_AuthInterceptor(this));
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  /// Get the Dio instance
  Dio get dio => _dio;

  /// Get current base URL
  String get baseUrl => _baseUrl;

  /// Set base URL for API
  Future<void> setBaseUrl(String url) async {
    _baseUrl = url;
    _dio.options.baseUrl = url;
    await _storage.write(key: AppConstants.apiUrlKey, value: url);
  }

  /// Load saved base URL from storage
  Future<void> loadBaseUrl() async {
    final savedUrl = await _storage.read(key: AppConstants.apiUrlKey);
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _baseUrl = savedUrl;
      _dio.options.baseUrl = savedUrl;
    }
  }

  /// Get access token from secure storage
  Future<String?> getAccessToken() async {
    return await _storage.read(key: AppConstants.accessTokenKey);
  }

  /// Get refresh token from secure storage
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConstants.refreshTokenKey);
  }

  /// Save tokens to secure storage
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: AppConstants.accessTokenKey, value: accessToken);
    await _storage.write(
        key: AppConstants.refreshTokenKey, value: refreshToken);
  }

  /// Clear tokens from secure storage
  Future<void> clearTokens() async {
    await _storage.delete(key: AppConstants.accessTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.userDataKey);
  }

  /// Save user data to secure storage
  Future<void> saveUserData(String userData) async {
    await _storage.write(key: AppConstants.userDataKey, value: userData);
  }

  /// Get user data from secure storage
  Future<String?> getUserData() async {
    return await _storage.read(key: AppConstants.userDataKey);
  }

  /// Perform GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Refresh the access token using refresh token
  Future<bool> refreshAccessToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) {
      return false;
    }

    try {
      // Create a new Dio instance to avoid interceptor loop
      final refreshDio = Dio(BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
      ));

      final response = await refreshDio.post(
        ApiConstants.refreshToken,
        data: {'RefreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        final newAccessToken =
            response.data['Token'] ?? response.data['token'];
        final newRefreshToken =
            response.data['RefreshToken'] ?? response.data['refreshToken'];

        if (newAccessToken != null && newRefreshToken != null) {
          await saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

/// Auth interceptor for adding token and handling 401 errors
class _AuthInterceptor extends Interceptor {
  final ApiService _apiService;
  bool _isRefreshing = false;

  _AuthInterceptor(this._apiService);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token for auth endpoints
    if (options.path.contains('/auth/login') ||
        options.path.contains('/auth/refresh')) {
      handler.next(options);
      return;
    }

    // Add token to request
    final token = await _apiService.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      // Try to refresh token
      final success = await _apiService.refreshAccessToken();

      _isRefreshing = false;

      if (success) {
        // Retry the original request with new token
        try {
          final token = await _apiService.getAccessToken();
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $token';

          final response = await _apiService.dio.fetch(options);
          handler.resolve(response);
          return;
        } catch (e) {
          // If retry fails, proceed with error
        }
      } else {
        // Token refresh failed, trigger logout
        _apiService.onAuthenticationFailed?.call();
      }
    }

    handler.next(err);
  }
}

/// API exception for handling errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  factory ApiException.fromDioException(DioException e) {
    String message = 'Bir hata oluştu';
    int? statusCode = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Bağlantı zaman aşımına uğradı';
        break;
      case DioExceptionType.connectionError:
        message = 'Sunucuya bağlanılamadı. Ağ bağlantınızı kontrol edin.';
        break;
      case DioExceptionType.badResponse:
        if (e.response?.data != null) {
          if (e.response!.data is Map) {
            message = e.response!.data['message'] ??
                e.response!.data['Message'] ??
                e.response!.data['error'] ??
                e.response!.data['Error'] ??
                'Sunucu hatası: $statusCode';
          } else {
            message = 'Sunucu hatası: $statusCode';
          }
        } else {
          message = 'Sunucu hatası: $statusCode';
        }
        break;
      case DioExceptionType.cancel:
        message = 'İstek iptal edildi';
        break;
      default:
        message = e.message ?? 'Bilinmeyen bir hata oluştu';
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      data: e.response?.data,
    );
  }

  @override
  String toString() => message;
}
