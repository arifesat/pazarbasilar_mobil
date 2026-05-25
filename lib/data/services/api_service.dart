import 'dart:async';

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

  /// Refresh the access token using refresh token.
  ///
  /// Uses a *separate* Dio instance with no interceptors so a 401 from
  /// /auth/refresh itself can't re-enter the AuthInterceptor and recurse.
  /// Wrapped in try/finally so the underlying HttpClientAdapter is shut
  /// down even if the request throws — previously the adapter (and its
  /// socket pool) was leaked on every refresh attempt.
  Future<bool> refreshAccessToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) {
      return false;
    }

    final refreshDio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ));
    try {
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
    } finally {
      refreshDio.close(force: true);
    }
  }
}

/// Auth interceptor for adding token and handling 401 errors.
///
/// Concurrency: if N requests fire in parallel and all get 401, the first one
/// owns the refresh; the rest park on `_refreshCompleter` and proceed only
/// after the refresh result is known. Without this all-but-one would be lost
/// because the original code skipped the refresh branch when `_isRefreshing`
/// was already true and just bubbled the 401 up.
class _AuthInterceptor extends Interceptor {
  final ApiService _apiService;

  /// Non-null while a refresh is in flight. Other 401 victims `await` it.
  Completer<bool>? _refreshCompleter;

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
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Auth endpoints' own 401s are NOT refresh-recoverable.
    final path = err.requestOptions.path;
    if (path.contains('/auth/login') ||
        path.contains('/auth/refresh') ||
        path.contains('/auth/validate')) {
      handler.next(err);
      return;
    }

    // Either start the refresh or join the in-flight one.
    bool refreshSucceeded;
    if (_refreshCompleter == null) {
      _refreshCompleter = Completer<bool>();
      try {
        refreshSucceeded = await _apiService.refreshAccessToken();
        _refreshCompleter!.complete(refreshSucceeded);
      } catch (e) {
        _refreshCompleter!.complete(false);
        refreshSucceeded = false;
      } finally {
        _refreshCompleter = null;
      }
    } else {
      // Another request is already refreshing — wait for its result.
      refreshSucceeded = await _refreshCompleter!.future;
    }

    if (!refreshSucceeded) {
      _apiService.onAuthenticationFailed?.call();
      handler.next(err);
      return;
    }

    // Retry the original request with the (now-fresh) token.
    try {
      final token = await _apiService.getAccessToken();
      final options = err.requestOptions;
      options.headers['Authorization'] = 'Bearer $token';

      final response = await _apiService.dio.fetch(options);
      handler.resolve(response);
    } catch (_) {
      handler.next(err);
    }
  }
}

/// API exception aligned with the backend's standard ErrorResponse envelope:
///   { "Status": 400, "Title": "...", "Message": "...",
///     "TraceId": "...", "Errors": { "Field": ["msg1","msg2"] } }
///
/// Older controllers used to return `{ "message": "..." }`; both shapes are
/// parsed so existing endpoints keep working during the rollout.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? title;
  final String? traceId;

  /// Per-field validation errors (FluentValidation / FAZ 7).
  /// Empty when the failure isn't a 400 validation response.
  final Map<String, List<String>> validationErrors;

  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.title,
    this.traceId,
    Map<String, List<String>>? validationErrors,
    this.data,
  }) : validationErrors = validationErrors ?? const {};

  bool get hasValidationErrors => validationErrors.isNotEmpty;

  /// All validation messages joined with newlines — handy for snackbars/dialogs.
  String get validationSummary => validationErrors.entries
      .map((e) => '${e.key}: ${e.value.join(', ')}')
      .join('\n');

  factory ApiException.fromDioException(DioException e) {
    String message = 'Bir hata oluştu';
    final int? statusCode = e.response?.statusCode;
    String? title;
    String? traceId;
    Map<String, List<String>> errors = const {};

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
        // Generic fallback first; overwritten below if the body is a known shape.
        message = 'Sunucu hatası: $statusCode';
        final data = e.response?.data;
        if (data is Map) {
          // Try the new ErrorResponse (Pascal case) first, then the legacy shape.
          message = (data['Message'] ??
                  data['message'] ??
                  data['ErrorMessage'] ??
                  data['errorMessage'] ??
                  data['error'] ??
                  data['Error'] ??
                  message)
              .toString();
          title = data['Title']?.toString() ?? data['title']?.toString();
          traceId = data['TraceId']?.toString() ?? data['traceId']?.toString();

          final rawErrors = data['Errors'] ?? data['errors'];
          if (rawErrors is Map) {
            errors = rawErrors.map((key, value) => MapEntry(
                  key.toString(),
                  (value is List)
                      ? value.map((v) => v.toString()).toList()
                      : [value.toString()],
                ));
          }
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
      title: title,
      traceId: traceId,
      validationErrors: errors,
      data: e.response?.data,
    );
  }

  @override
  String toString() => hasValidationErrors
      ? '$message\n$validationSummary'
      : message;
}
