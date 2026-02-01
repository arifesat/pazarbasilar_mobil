import 'user.dart';

/// Authentication result model
class AuthResult {
  final bool success;
  final String? token;
  final String? refreshToken;
  final User? user;
  final String? errorMessage;

  AuthResult({
    required this.success,
    this.token,
    this.refreshToken,
    this.user,
    this.errorMessage,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      success: json['Success'] ?? json['success'] ?? false,
      token: json['Token'] ?? json['token'],
      refreshToken: json['RefreshToken'] ?? json['refreshToken'],
      user: json['User'] != null || json['user'] != null
          ? User.fromJson(json['User'] ?? json['user'])
          : null,
      errorMessage: json['ErrorMessage'] ?? json['errorMessage'],
    );
  }

  factory AuthResult.error(String message) {
    return AuthResult(
      success: false,
      errorMessage: message,
    );
  }

  @override
  String toString() =>
      'AuthResult(success: $success, user: ${user?.username}, error: $errorMessage)';
}
